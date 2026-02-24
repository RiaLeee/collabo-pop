import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../theme/app_colors.dart';

/// 로그인 / 회원가입 바텀시트 (공용)
class AuthSheet extends StatefulWidget {
  final WidgetRef ref;
  const AuthSheet({super.key, required this.ref});

  @override
  State<AuthSheet> createState() => _AuthSheetState();
}

class _AuthSheetState extends State<AuthSheet> {
  final _emailCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  final _pwConfirmCtrl = TextEditingController();
  bool _isSignUp = false;
  bool _loading = false;
  String? _error;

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
      final auth = widget.ref.read(authServiceProvider);
      if (_isSignUp) {
        await auth.signUpWithEmail(email, pw);
      } else {
        await auth.signInWithEmail(email, pw);
      }
      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      setState(() => _error = _firebaseErrorMessage(e.code));
    } catch (_) {
      setState(() => _error = '오류가 발생했습니다.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      setState(() => _error = '이메일을 입력한 후 눌러주세요.');
      return;
    }
    try {
      await widget.ref.read(authServiceProvider).resetPassword(email);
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

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 24, 20, MediaQuery.of(context).viewInsets.bottom + 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.account_circle, size: 48, color: c.accent),
          const SizedBox(height: 14),
          Text(
            _isSignUp ? '회원가입' : '로그인',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            '저장한 이벤트와 관심 브랜드가\n기기 변경 시에도 유지됩니다.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: c.grey, height: 1.5),
          ),
          const SizedBox(height: 20),

          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              hintText: '이메일',
              hintStyle: TextStyle(color: c.grey, fontSize: 14),
              filled: true,
              fillColor: c.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
          ),
          const SizedBox(height: 10),

          TextField(
            controller: _pwCtrl,
            obscureText: true,
            decoration: InputDecoration(
              hintText: _isSignUp ? '비밀번호 (6자 이상)' : '비밀번호',
              hintStyle: TextStyle(color: c.grey, fontSize: 14),
              filled: true,
              fillColor: c.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
          ),

          if (_isSignUp) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _pwConfirmCtrl,
              obscureText: true,
              decoration: InputDecoration(
                hintText: '비밀번호 확인',
                hintStyle: TextStyle(color: c.grey, fontSize: 14),
                filled: true,
                fillColor: c.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(4),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              ),
            ),
          ],

          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: TextStyle(fontSize: 12, color: c.red)),
          ],

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: c.accent,
                foregroundColor: c.background,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              child: _loading
                  ? SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: c.background),
                    )
                  : Text(
                      _isSignUp ? '가입하기' : '로그인',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
            ),
          ),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _isSignUp ? '이미 계정이 있으신가요?' : '계정이 없으신가요?',
                style: TextStyle(fontSize: 12, color: c.grey),
              ),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: () => setState(() {
                  _isSignUp = !_isSignUp;
                  _error = null;
                }),
                child: Text(
                  _isSignUp ? '로그인' : '회원가입',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.accent),
                ),
              ),
            ],
          ),
          if (!_isSignUp) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _resetPassword,
              child: Text(
                '비밀번호를 잊으셨나요?',
                style: TextStyle(fontSize: 12, color: c.grey, decoration: TextDecoration.underline),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 바텀시트 열기 헬퍼
void showAuthSheet(BuildContext context, WidgetRef ref) {
  final c = AppColors.of(context);
  showModalBottomSheet(
    context: context,
    backgroundColor: c.background,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
    ),
    builder: (_) => AuthSheet(ref: ref),
  );
}
