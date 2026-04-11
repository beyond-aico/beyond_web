// lib/ai_assistant/assistant_fab.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'assistant_service.dart';
import 'package:provider/provider.dart'; // ✅ إضافة الاستيراد
import '../src/utils/app_constants.dart';

class AssistantFab extends StatefulWidget {
const AssistantFab({super.key}); // الـ Constructor أصبح نظيفاً
  @override
  State<AssistantFab> createState() => _AssistantFabState();
}

class _AssistantFabState extends State<AssistantFab> with SingleTickerProviderStateMixin {
  OverlayEntry? _overlayEntry;
  late final AnimationController _animationController;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
  }

@override
  void dispose() {
    _animationController.dispose();
    _removeOverlay();
    super.dispose();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  bool get _isOverlayVisible => _overlayEntry != null;

  void _toggleOverlay(VoiceAssistant va) {
    if (_isOverlayVisible) {
      _closePanel(va);
    } else {
      _openPanel(va);
    }
  }

  void _openPanel(VoiceAssistant va) {
    if (_isOverlayVisible) return;

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return Positioned(
          bottom: 90.0,
          right: 16.0,
          child: FadeTransition(
            opacity: _animationController,
            child: SlideTransition(
              position: _slideAnimation,
              child: _AssistantPanel(
                va: va,
                onClose: () => _closePanel(va),
              ),
            ),
          ),
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
    _animationController.forward();
    va.stopAll();
  }

  Future<void> _closePanel(VoiceAssistant va) async {
    if (!_isOverlayVisible) return;
    va.stopAll();
    await _animationController.reverse();
    _removeOverlay();
  }

  (Widget icon, Widget labelWidget) _fabVisuals(BuildContext context, VoiceAssistant va) {
    Theme.of(context);
    if (va.isListening) return (const Icon(Icons.hearing), const Text('Listening'));
    if (va.isProcessing) {
      return (
        const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
        const Text('Thinking')
      );
    }
    if (va.isSpeaking) return (const Icon(Icons.volume_up), const Text('Talking'));
    return (const Icon(Icons.mic_none), const Text('Beyond Assistant'));
  }

@override
  Widget build(BuildContext context) {
    // جلب المساعد لمراقبة الحالة وتحديث الزر تلقائياً
    final va = context.watch<VoiceAssistant>();
    final (icon, labelWidget) = _fabVisuals(context, va);

    return FloatingActionButton.extended(
      heroTag: 'assistant_fab',
      onPressed: () => _toggleOverlay(va),
      icon: icon,
      label: labelWidget,
      tooltip: 'Assistant',
      backgroundColor: AppColors.darkGray,
      foregroundColor: AppColors.offWhite,
    );
  }
}

class _AssistantPanel extends StatefulWidget {
  final VoiceAssistant va;
  final VoidCallback onClose;
  const _AssistantPanel({required this.va, required this.onClose});

  @override
  State<_AssistantPanel> createState() => _AssistantPanelState();
}

class _AssistantPanelState extends State<_AssistantPanel> {
  String _liveTranscript = '';
  final ScrollController _scrollController = ScrollController();

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  void _handleMicButton() {
    final va = widget.va;
    final isBusy = va.isListening || va.isSpeaking || va.isProcessing;

    if (isBusy) {
      va.stopAll();
      setState(() => _liveTranscript = '');
    } else {
      setState(() => _liveTranscript = '');
      va.activate();
      va.autoResumeAfterSpeak = false;

      va.startListening(
        (finalResult) {
          if (mounted) setState(() => _liveTranscript = '');
        },
        context,
        onPartialResult: (partial) {
          if (mounted) setState(() => _liveTranscript = partial);
        },
      );
    }
  }

 @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // استخدمنا watch هنا للتأكد من تحديث القائمة عند وصول رسائل جديدة
    final va = context.watch<VoiceAssistant>();
    Timer(const Duration(milliseconds: 100), _scrollToBottom);

    return Material(
      elevation: 8.0,
      color: theme.brightness == Brightness.dark ? const Color(0xFF1F1F1F) : theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        width: 360,
        height: 500,
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text('Beyond Intelligent Assistant', style: theme.textTheme.titleSmall)),
                IconButton(icon: const Icon(Icons.close, size: 20), onPressed: widget.onClose),
              ],
            ),
            const Divider(),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                itemCount: va.chatHistory.length,
                itemBuilder: (context, index) {
                  final msg = va.chatHistory[index];
                  return _ChatMessageBubble(isUser: msg['sender'] == 'user', text: msg['text'] ?? '');
                },
              ),
            ),
            if (va.isListening && _liveTranscript.isNotEmpty)
              _ChatMessageBubble(isUser: true, text: _liveTranscript, isLive: true),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: AppColors.darkGray),
                icon: Icon(va.isListening || va.isSpeaking || va.isProcessing ? Icons.stop : Icons.mic),
                label: Text(va.isListening || va.isSpeaking || va.isProcessing ? 'Stop' : 'Speak'),
                onPressed: _handleMicButton,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatMessageBubble extends StatelessWidget {
  final bool isUser;
  final String text;
  final bool isLive;
  const _ChatMessageBubble({required this.isUser, required this.text, this.isLive = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isUser ? theme.colorScheme.primary.withAlpha(isLive ? 6 : 1) : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(text, style: TextStyle(color: isUser ? Colors.white : Colors.black87)),
      ),
    );
  }
}