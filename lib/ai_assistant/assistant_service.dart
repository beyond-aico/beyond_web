// lib/ai_assistant/assistant_service.dart

import 'package:beyond_ai/ai_assistant/system_prompt.dart';
import 'package:beyond_ai/ai_assistant/tts.dart';
import 'package:beyond_ai/secrets.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:dart_openai/dart_openai.dart';
import 'package:flutter/material.dart';
import 'package:beyond_ai/ai_assistant/voice_triggers.dart' as vt;

// ✅ Firestore logger (من غير dart:html)
import 'package:beyond_ai/ai_assistant/conversation_logger.dart';

// ===== Chat tuning (global defaults) =====
const double kTemp = 0.25;
const double kTopP = 0.90;
const int    kMaxTokens = 220;
const double kFreqPenalty = 0.30;
const double kPresencePenalty = 0.10;
const List<String> kStops = ["---", "## ", "\n\n## "];

class VoiceAssistant extends ChangeNotifier {
  late stt.SpeechToText _speech;

  // جعل هذه الحقول قابلة للتغيير (بدون final) لدعم تحديث الجلسة بعد الـ Auth
  String userId;
  String sessionId;
  final String? localeCode;
  final String? userAgent;              
  late ConversationLogger _logger;

  bool _isListening = false;
  bool _isSpeaking = false;
  bool _isProcessing = false;
  bool _isStopped = false;
  bool _hasGreeted = false;
  bool _isAssistantActive = false;

  bool autoResumeAfterSpeak = false;

  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;
  bool get isProcessing => _isProcessing;

 final bool _wakeWordMode = true;
  bool _awaitingCommand = false;
  DateTime? _awaitingDeadline;
  final Duration _commandWindow = const Duration(seconds: 6);

  // إعدادات جلسة الاستماع
  final Duration _pauseSilence = const Duration(seconds: 6);
  final Duration _maxListen = const Duration(seconds: 90);
  final int _minAcceptChars = 6;

  final ElevenLabsTTS _tts = ElevenLabsTTS(
    apiKey: Secrets.elevenLabsApiKey,
    voiceId: Secrets.elevenLabsVoiceId,
    modelId: Secrets.elevenLabsModelId,
  );

  VoiceAssistant({
    required this.userId,
    required this.sessionId,
    required this.localeCode,
    this.userAgent, 
  }) {
    _speech = stt.SpeechToText();
    OpenAI.apiKey = Secrets.openAiApiKey;

    _initLogger(); // دالة داخلية للتهيئة
  }

  void _initLogger() {
    _logger = ConversationLogger(userId: userId, sessionId: sessionId);
    _logger.startSession(
      locale: localeCode,
      userAgent: userAgent,
      extra: {'source': 'web_site', 'model': 'gpt-4o-mini'},
    );
  }

void updateCredentials({required String newUid, required String newSession}) {
  // ✅ حماية: لا تقم بتشغيل اللوجر إذا كانت القيمة افتراضية
  if (newUid == 'initializing...' || newUid.isEmpty) return;
  
  userId = newUid;
  sessionId = newSession;
  _initLogger(); 
  notifyListeners();
}

  // ===== Utilities =====
String _routeLabel(String route, BuildContext context) {
      switch (route) {
      case '/': return 'الرئيسية';
      case '/about': return 'من نحن';
      case '/services': return 'الخدمات';
      case '/projects': return 'المشاريع';
      case '/careers': return 'الوظائف';
      case '/developers': return 'للمطورين';
      case '/contact': return 'التواصل';
      case '/legal': return 'القانونية';
      default: return route;
    }
  }

  String _dedupeUtterance(String s) {
    var t = s;
    t = t.replaceAll(RegExp(r'([ء-ي])\1{1,}'), r'$1'); 
    t = t.replaceAll(RegExp(r'\b(\S+)(\s+\1\b)+', caseSensitive: false), r'$1'); 
    t = t.replaceAll(RegExp(r'\b(\S+\s+\S+)(\s+\1)+', caseSensitive: false), r'$1'); 
    t = t.replaceAll(RegExp(r'\s{2,}'), ' ').trim();
    return t;
  }

  // ===== Public API =====
  final List<Map<String, String>> chatHistory = [];
  void Function(String route)? onRouteDetected;

  void stopAll() {
    try {
      if (_isListening) _speech.stop();
      if (_isSpeaking) _tts.stop();
    } catch (_) {}
    _isListening = false;
    _isSpeaking = false;
    _isProcessing = false;
    _isStopped = true;
    _isAssistantActive = false;
    _awaitingCommand = false;
    _awaitingDeadline = null;
    notifyListeners();
  }

  void activate() {
    _isStopped = false;
    _isAssistantActive = true;
  }

  Future<void> speak(String response, BuildContext context,
      {Function()? onComplete}) async {
    if (_isSpeaking) return;

    if (_isListening) {
      try { await _speech.stop(); } catch (_) {}
      _isListening = false;
    }

    _isSpeaking = true;
    notifyListeners();

await _tts.speak(response, onComplete: () async {
      _isSpeaking = false;
      notifyListeners();

      // ✅ حل مشكلة BuildContext Synchronously
      if (autoResumeAfterSpeak && !_isStopped && _isAssistantActive && context.mounted) {
        startListening((_) {}, context, onPartialResult: (_) {});
      }
      onComplete?.call();
    });
  }

Future<void> startListening(
    Function(String) onFinalResult,
    BuildContext context, {
    Function(String)? onPartialResult,
  }) async {
    if (_speech.isListening) return;
    _isStopped = false;
    _isAssistantActive = true;

    try {
      final ready = await _speech.initialize(
        onError: (val) => debugPrint('STT Error: $val'),
        onStatus: (status) {
          if (status == 'notListening') {
            _isListening = false;
            notifyListeners();
          }
        },
      );

      if (!ready && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Microphone access denied.')),
        );
        return;
      }

      _isListening = true;
      notifyListeners();

      String lastRecognized = '';
      bool handledFinal = false;

      _speech.listen(
        onResult: (result) async {
          lastRecognized = _dedupeUtterance(result.recognizedWords);
          onPartialResult?.call(lastRecognized);

          // ✅ تفعيل منطق الـ Wake Word (حل مشكلة Unused Fields)
          if (_wakeWordMode && lastRecognized.trim().isNotEmpty && !_awaitingCommand) {
            final hit = vt.detectWakeWord(lastRecognized);
            if (hit.matched) {
              _awaitingCommand = true;
              _awaitingDeadline = DateTime.now().add(_commandWindow);
              _tts.speak("نعم؟", onComplete: () {});
            }
          }

          if (result.finalResult) {
            if (handledFinal) return;
            handledFinal = true;

            _isListening = false;
            notifyListeners();

            String finalText = lastRecognized.trim();
            
            // تسجيل الحركة ومنع التكرار
            if (finalText.length >= _minAcceptChars) {
              
              // معالجة حالة انتظار الأمر بعد "يا بيوند"
              if (_awaitingCommand) {
                final stillValid = _awaitingDeadline == null || DateTime.now().isBefore(_awaitingDeadline!);
                _awaitingCommand = false;
                _awaitingDeadline = null;
                
                if (stillValid && finalText.isNotEmpty && context.mounted) {
                  onFinalResult(finalText);
                  _processRequest(finalText, context);
                }
              } else if (context.mounted) {
                onFinalResult(finalText);
                _processRequest(finalText, context);
              }
            } else if (!_isStopped && context.mounted) {
               startListening(onFinalResult, context, onPartialResult: onPartialResult);
            }
          }
        },
        pauseFor: _pauseSilence,
        listenFor: _maxListen,
        localeId: "ar-EG",
      );
    } catch (e) {
      _isListening = false;
      notifyListeners();
    }
  }
  
  Future<void> _processRequest(String userQuery, BuildContext context) async {
    _isProcessing = true;
    notifyListeners();

    final wake = vt.detectWakeWord(userQuery);
    final cleaned = wake.matched && wake.cleanedUtterance.isNotEmpty ? wake.cleanedUtterance : userQuery;
    final displayUser = _dedupeUtterance(cleaned);

    final route = vt.detectRouteIntent(displayUser).route;

    if (route != null) {
      chatHistory.add({"sender": "user", "text": displayUser});
      await _logger.logMessage(role: 'user', text: displayUser, meta: {'type': 'route', 'route': route});
if (!context.mounted) return;
      final label = _routeLabel(route, context);
      final friendly = "اتفضل، دي صفحة $label. لو محتاج معلومات إضافية قولي وأنا أساعدك.";

      chatHistory.add({"sender": "assistant", "text": friendly});
      await _logger.logMessage(role: 'assistant', text: friendly, meta: {'type': 'route_reply', 'route': route});
if (!context.mounted) return;
      notifyListeners();
      onRouteDetected?.call(route);
      await speak(friendly, context);
      _isProcessing = false;
      notifyListeners();
      return;
    }

    chatHistory.add({"sender": "user", "text": displayUser});
    await _logger.logMessage(role: 'user', text: displayUser, meta: {'type': 'chat'});
if (!context.mounted) return;
    final response = await getResponseFromOpenAI(displayUser, context);

    _isProcessing = false;
    chatHistory.add({"sender": "assistant", "text": response});
    await _logger.logMessage(role: 'assistant', text: response, meta: {'type': 'chat_reply'});

    notifyListeners();
    if (context.mounted && !_isStopped) await speak(response, context);
  }

  Future<String> getResponseFromOpenAI(String userInput, BuildContext context) async {
    try {
      final systemMessage = systemPromptTemplate("");
      final messages = [
        OpenAIChatCompletionChoiceMessageModel(
          role: OpenAIChatMessageRole.system,
          content: [OpenAIChatCompletionChoiceMessageContentItemModel.text(systemMessage)],
        ),
        ...chatHistory.map((msg) {
          return OpenAIChatCompletionChoiceMessageModel(
            role: msg['sender'] == 'user' ? OpenAIChatMessageRole.user : OpenAIChatMessageRole.assistant,
            content: [OpenAIChatCompletionChoiceMessageContentItemModel.text(msg['text']!)],
          );
        }),
      ];

      final chatCompletion = await OpenAI.instance.chat.create(
        model: "gpt-4o-mini",
        messages: messages,
        maxTokens: kMaxTokens,
        temperature: kTemp,
        topP: kTopP,
        presencePenalty: kPresencePenalty,
        frequencyPenalty: kFreqPenalty,
        stop: kStops,
      );

      String response = chatCompletion.choices.first.message.content?.first.text ?? "مفهمتش، ممكن تعيد تاني؟";
      if (!_hasGreeted && response != "مفهمتش، ممكن تعيد تاني؟") {
        _hasGreeted = true;
        response = "أهلاً بيك!\n\n$response";
      }
      return response;
    } catch (e) {
      return "عذرًا، حصل خطأ وإحنا بنجيب الرد.";
    }
  }

  @override
  void dispose() {
    try {
      _speech.cancel();
      _tts.dispose();
      _logger.endSession();
    } catch (_) {}
    super.dispose();
  }
}