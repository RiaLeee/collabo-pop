const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { defineSecret } = require("firebase-functions/params");
const admin = require("firebase-admin");
const nodemailer = require("nodemailer");

admin.initializeApp();

const gmailAppPassword = defineSecret("GMAIL_APP_PASSWORD");

// ── 인증 코드 발송 ──
exports.sendVerificationCode = onCall(
  { region: "asia-northeast3", secrets: [gmailAppPassword] },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "로그인이 필요합니다.");
    }

    const uid = request.auth.uid;
    const email = request.data.email;

    if (!email) {
      throw new HttpsError("invalid-argument", "이메일이 필요합니다.");
    }

    // 6자리 인증 코드 생성
    const code = Math.floor(100000 + Math.random() * 900000).toString();

    // Firestore에 저장 (10분 유효)
    await admin.firestore().collection("verificationCodes").doc(uid).set({
      code,
      email,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      expiresAt: new Date(Date.now() + 10 * 60 * 1000),
    });

    // 이메일 발송
    const transporter = nodemailer.createTransport({
      service: "gmail",
      auth: {
        user: "wwebsvc@gmail.com",
        pass: gmailAppPassword.value(),
      },
    });

    await transporter.sendMail({
      from: '"CollaboPop" <wwebsvc@gmail.com>',
      to: email,
      subject: "[CollaboPop 인증 코드]",
      html: `
        <div style="font-family: 'Apple SD Gothic Neo', 'Malgun Gothic', sans-serif; max-width: 480px; margin: 0 auto; padding: 40px 24px; background: #0D0D0D; color: #FFFFFF; border-radius: 8px;">
          <h2 style="margin: 0 0 8px; font-size: 22px; font-weight: 700;">CollaboPop</h2>
          <p style="color: #888; font-size: 14px; margin: 0 0 32px;">이메일 인증 코드</p>
          <div style="background: #1A1A1A; border-radius: 8px; padding: 24px; text-align: center; margin-bottom: 24px;">
            <span style="font-size: 36px; font-weight: 700; letter-spacing: 8px; color: #C8FF00;">${code}</span>
          </div>
          <p style="color: #AAA; font-size: 13px; line-height: 1.6; margin: 0;">
            위 인증 코드를 앱에 입력해주세요.<br>
            이 코드는 <strong>10분간</strong> 유효합니다.
          </p>
          <hr style="border: none; border-top: 1px solid #2A2A2A; margin: 24px 0;">
          <p style="color: #666; font-size: 11px; margin: 0;">
            본인이 요청하지 않았다면 이 메일을 무시해주세요.
          </p>
        </div>
      `,
    });

    return { success: true };
  }
);

// ── 인증 코드 확인 ──
exports.verifyCode = onCall(
  { region: "asia-northeast3" },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "로그인이 필요합니다.");
    }

    const uid = request.auth.uid;
    const { code } = request.data;

    if (!code) {
      throw new HttpsError("invalid-argument", "인증 코드가 필요합니다.");
    }

    const doc = await admin
      .firestore()
      .collection("verificationCodes")
      .doc(uid)
      .get();

    if (!doc.exists) {
      throw new HttpsError("not-found", "인증 코드를 먼저 요청해주세요.");
    }

    const stored = doc.data();

    if (stored.expiresAt.toDate() < new Date()) {
      await admin.firestore().collection("verificationCodes").doc(uid).delete();
      throw new HttpsError(
        "deadline-exceeded",
        "인증 코드가 만료되었습니다. 다시 요청해주세요."
      );
    }

    if (stored.code !== code) {
      throw new HttpsError("invalid-argument", "인증 코드가 올바르지 않습니다.");
    }

    // Firebase Auth에서 이메일 인증 완료 처리
    await admin.auth().updateUser(uid, { emailVerified: true });

    // 인증 코드 삭제
    await admin.firestore().collection("verificationCodes").doc(uid).delete();

    return { success: true };
  }
);
