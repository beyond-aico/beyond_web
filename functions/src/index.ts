// functions/src/index.ts
import * as functions from "firebase-functions/v2/https";
import nodemailer from "nodemailer";
import { defineString } from "firebase-functions/params";

// ===== ENV =====
const GMAIL_USER = defineString("GMAIL_USER");
const RAW_PASS = process.env.GMAIL_PASS || "";
const GMAIL_PASS = RAW_PASS.replace(/\s+/g, "");
const ALLOW_ORIGIN = (process.env.ALLOW_ORIGIN || "*")
  .split(",")
  .map((s) => s.trim())
  .filter(Boolean);

// ===== Utils =====
function allowCors(req: any, res: any) {
  const origin = (req.headers.origin as string) || "";
  const allowed =
    ALLOW_ORIGIN.includes("*") || (origin && ALLOW_ORIGIN.includes(origin));
  res.setHeader("Vary", "Origin");
  res.setHeader("Access-Control-Allow-Methods", "POST, OPTIONS");
  res.setHeader("Access-Control-Allow-Headers", "Content-Type");
  res.setHeader("Access-Control-Allow-Origin", allowed ? origin : (ALLOW_ORIGIN[0] || "*"));
}

function getJsonBody(req: any): Record<string, any> {
  if (req.body && typeof req.body === "object") return req.body as any;
  try {
    const raw = (req as any).rawBody?.toString("utf8");
    if (raw) return JSON.parse(raw);
  } catch {}
  return {};
}

function isEmail(x: string) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(x);
}

function esc(s: any) {
  return String(s ?? "-")
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;");
}

// ===== Function =====
export const sendContactEmail = functions.onRequest(async (req, res) => {
  allowCors(req, res);

  if (req.method === "OPTIONS") {
    res.status(204).send("");
    return;
  }
  if (req.method !== "POST") {
    res.status(405).json({ success: false, message: "Method Not Allowed" });
    return;
  }

  try {
    const body = getJsonBody(req);
    const submittedAt = new Date().toISOString();
    const ua = (req.headers["user-agent"] as string) || "-";
    const fwd = (req.headers["x-forwarded-for"] as string) || "";
    const ip = fwd.split(",")[0]?.trim() || (req as any).ip || "-";

    const name = (body.name ?? "-").toString().trim() || "-";
    const email = (body.email ?? "-").toString().trim() || "-";
    const company = (body.company ?? "-").toString().trim() || "-";
    const topic = (body.topic ?? "general").toString().trim() || "general";
    const subjectInput = (body.subject ?? "").toString().trim();
    const message = (body.message ?? "-").toString().trim() || "-";
    const url = (body.url ?? "-").toString().trim() || "-";

    if (message === "-") {
      res.status(400).json({ success: false, message: "Message is required" });
      return;
    }

    const subject = `[Beyond AI][${topic}] ${subjectInput || "New Contact"}`;
    const replyTo = isEmail(email) ? `${name || "Website User"} <${email}>` : undefined;

    const transporter = nodemailer.createTransport({
      host: "smtp.gmail.com",
      port: 465,
      secure: true,
      auth: { user: GMAIL_USER.value(), pass: GMAIL_PASS },
    });

    // Plain text (للبحث السريع في Gmail)
    const text =
`From: ${name} (${email})
Company: ${company}
Topic: ${topic}

Message:
${message}

Page URL: ${url}
Submitted At: ${submittedAt}
IP: ${ip}
User-Agent: ${ua}`;

    // HTML منسّق
    const html = `
  <div style="font-family:Arial,Helvetica,sans-serif;font-size:14px;color:#111">
    <h2 style="margin:0 0 12px 0">New Website Contact</h2>
    <table style="border-collapse:collapse;width:100%;max-width:680px">
      <tbody>
        <tr><td style="padding:8px;border:1px solid #eee"><b>Name</b></td><td style="padding:8px;border:1px solid #eee">${esc(name)}</td></tr>
        <tr><td style="padding:8px;border:1px solid #eee"><b>Email</b></td><td style="padding:8px;border:1px solid #eee">${esc(email)}</td></tr>
        <tr><td style="padding:8px;border:1px solid #eee"><b>Company</b></td><td style="padding:8px;border:1px solid #eee">${esc(company)}</td></tr>
        <tr><td style="padding:8px;border:1px solid #eee"><b>Topic</b></td><td style="padding:8px;border:1px solid #eee">${esc(topic)}</td></tr>
        <tr><td style="padding:8px;border:1px solid #eee"><b>Subject</b></td><td style="padding:8px;border:1px solid #eee">${esc(subjectInput || "(auto from topic)")}</td></tr>
        <tr><td style="padding:8px;border:1px solid #eee"><b>Message</b></td><td style="padding:8px;border:1px solid #eee;white-space:pre-wrap">${esc(message)}</td></tr>
        <tr><td style="padding:8px;border:1px solid #eee"><b>Page URL</b></td><td style="padding:8px;border:1px solid #eee"><a href="${esc(url)}">${esc(url)}</a></td></tr>
        <tr><td style="padding:8px;border:1px solid #eee"><b>Submitted At</b></td><td style="padding:8px;border:1px solid #eee">${esc(submittedAt)}</td></tr>
        <tr><td style="padding:8px;border:1px solid #eee"><b>IP</b></td><td style="padding:8px;border:1px solid #eee">${esc(ip)}</td></tr>
        <tr><td style="padding:8px;border:1px solid #eee"><b>User-Agent</b></td><td style="padding:8px;border:1px solid #eee">${esc(ua)}</td></tr>
      </tbody>
    </table>
  </div>`.trim();

    await transporter.sendMail({
      from: `"Beyond AI" <${GMAIL_USER.value()}>`,
      to: GMAIL_USER.value(),
      subject,
      text,
      html,
      replyTo,                      // ← تقدر ترد مباشرة على المستخدم
      headers: { "X-Priority": "3" }
    });

    res.status(200).json({ success: true, message: "Email sent" });
  } catch (err: any) {
    console.error("sendContactEmail error:", err?.message || err);
    res.status(200).json({ success: false, message: "Failed to send email" });
  }
});
