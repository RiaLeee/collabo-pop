import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../theme/app_colors.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  final _pwConfirmCtrl = TextEditingController();
  bool _isSignUp = false;
  bool _loading = false;
  String? _error;

  // 인증 대기 상태
  bool _waitingVerification = false;
  String? _pendingEmail;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _pwCtrl.dispose();
    _pwConfirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    final pw = _pwCtrl.text.trim();

    if (email.isEmpty || pw.isEmpty) {
      setState(() => _error = '이메일과 비밀번호를 입력해주세요.');
      return;
    }

    if (_isSignUp) {
      if (pw.length < 6) {
        setState(() => _error = '비밀번호는 6자 이상이어야 합니다.');
        return;
      }
      if (pw != _pwConfirmCtrl.text.trim()) {
        setState(() => _error = '비밀번호가 일치하지 않습니다.');
        return;
      }
    }

    setState(() { _loading = true; _error = null; });

    try {
      final auth = ref.read(authServiceProvider);
      if (_isSignUp) {
        await auth.signUpWithEmail(email, pw);
        // 인증 메일 발송됨 → 인증 대기 화면
        if (mounted) {
          setState(() {
            _waitingVerification = true;
            _pendingEmail = email;
            _loading = false;
          });
        }
      } else {
        final cred = await auth.signInWithEmail(email, pw);
        if (cred.user != null && !cred.user!.emailVerified) {
          // 미인증 유저 → 인증 메일 재발송
          await cred.user!.sendEmailVerification();
          if (mounted) {
            setState(() {
              _waitingVerification = true;
              _pendingEmail = email;
              _loading = false;
            });
          }
          return;
        }
        if (mounted) Navigator.of(context).pop();
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = _firebaseErrorMessage(e.code));
    } catch (_) {
      setState(() => _error = '오류가 발생했습니다.');
    } finally {
      if (mounted && !_waitingVerification) setState(() => _loading = false);
    }
  }

  Future<void> _checkVerified() async {
    setState(() { _loading = true; _error = null; });
    try {
      final verified = await ref.read(authServiceProvider).checkEmailVerified();
      if (verified) {
        if (mounted) Navigator.of(context).pop();
      } else {
        setState(() => _error = '아직 인증이 완료되지 않았습니다. 메일을 확인해주세요.');
      }
    } catch (_) {
      setState(() => _error = '확인에 실패했습니다.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resendVerification() async {
    try {
      await ref.read(authServiceProvider).resendVerification();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('인증 메일을 다시 보냈습니다.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('메일 발송에 실패했습니다. 잠시 후 다시 시도해주세요.')),
        );
      }
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      setState(() => _error = '이메일을 입력한 후 눌러주세요.');
      return;
    }
    try {
      await ref.read(authServiceProvider).resetPassword(email);
      if (mounted) {
        setState(() => _error = null);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('비밀번호 재설정 메일을 보냈습니다.')),
        );
      }
    } catch (_) {
      setState(() => _error = '메일 전송에 실패했습니다.');
    }
  }

  String _firebaseErrorMessage(String code) => switch (code) {
    'email-already-in-use' => '이미 가입된 이메일입니다.',
    'invalid-email' => '올바른 이메일 형식이 아닙니다.',
    'wrong-password' || 'invalid-credential' => '이메일 또는 비밀번호가 올바르지 않습니다.',
    'user-not-found' => '등록되지 않은 이메일입니다.',
    'weak-password' => '비밀번호가 너무 약합니다.',
    'too-many-requests' => '잠시 후 다시 시도해주세요.',
    _ => '오류가 발생했습니다. ($code)',
  };

  InputDecoration _inputDeco(AppColors c, String hint) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: c.grey, fontSize: 15),
    filled: true,
    fillColor: c.card,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: BorderSide.none,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  );

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    final scaffold = Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !_waitingVerification,
        title: Text(
          _waitingVerification ? '이메일 인증' : (_isSignUp ? '회원가입' : '로그인'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: _waitingVerification
          ? _buildVerificationView(c)
          : _buildFormView(c),
    );

    if (_waitingVerification) {
      return PopScope(canPop: false, child: scaffold);
    }
    return scaffold;
  }

  Widget _buildVerificationView(AppColors c) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.mark_email_read_outlined, size: 64, color: c.accent),
          const SizedBox(height: 20),
          const Text(
            '인증 메일을 보냈습니다',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Text(
            '$_pendingEmail 으로\n인증 링크를 보냈습니다.\n메일을 확인하고 링크를 눌러주세요.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: c.grey, height: 1.6),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '메일이 보이지 않으면 스팸함을 확인해주세요.',
              style: TextStyle(fontSize: 13, color: c.red),
            ),
          ),

          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: TextStyle(fontSize: 12, color: c.red)),
          ],

          const SizedBox(height: 32),

          // 인증 완료 확인
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _loading ? null : _checkVerified,
              style: ElevatedButton.styleFrom(
                backgroundColor: c.accent,
                foregroundColor: c.background,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              child: _loading
                  ? SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: c.background),
                    )
                  : const Text('인증 완료', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
          ),
          const SizedBox(height: 16),

          // 재발송
          GestureDetector(
            onTap: _resendVerification,
            child: Text(
              '메일이 안 왔나요? 다시 보내기',
              style: TextStyle(fontSize: 13, color: c.grey),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormView(AppColors c) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 24),
        Icon(Icons.account_circle, size: 64, color: c.accent),
        const SizedBox(height: 16),
        Text(
          _isSignUp ? '계정을 만들어 주세요' : '다시 오셨군요!',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          '저장한 이벤트와 관심 브랜드가\n기기 변경 시에도 유지됩니다.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: c.grey, height: 1.5),
        ),
        const SizedBox(height: 32),

        TextField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: _inputDeco(c, '이메일'),
        ),
        const SizedBox(height: 12),

        TextField(
          controller: _pwCtrl,
          obscureText: true,
          decoration: _inputDeco(c, _isSignUp ? '비밀번호 (6자 이상)' : '비밀번호'),
        ),

        if (_isSignUp) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _pwConfirmCtrl,
            obscureText: true,
            decoration: _inputDeco(c, '비밀번호 확인'),
          ),
        ],

        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!, style: TextStyle(fontSize: 12, color: c.red)),
        ],

        const SizedBox(height: 24),

        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _loading ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: c.accent,
              foregroundColor: c.background,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            child: _loading
                ? SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: c.background),
                  )
                : Text(
                    _isSignUp ? '가입하기' : '로그인',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
          ),
        ),
        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _isSignUp ? '이미 계정이 있으신가요?' : '계정이 없으신가요?',
              style: TextStyle(fontSize: 13, color: c.grey),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: () => setState(() {
                _isSignUp = !_isSignUp;
                _error = null;
              }),
              child: Text(
                _isSignUp ? '로그인' : '회원가입',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.accent),
              ),
            ),
          ],
        ),

        if (!_isSignUp) ...[
          const SizedBox(height: 14),
          GestureDetector(
            onTap: _resetPassword,
            child: Text(
              '비밀번호를 잊으셨나요?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: c.grey, decoration: TextDecoration.underline),
            ),
          ),
        ],
      ],
    );
  }
}
