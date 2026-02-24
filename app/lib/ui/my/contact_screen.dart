import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/auth_provider.dart';
import '../theme/app_colors.dart';

class ContactScreen extends ConsumerStatefulWidget {
  const ContactScreen({super.key});

  @override
  ConsumerState<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends ConsumerState<ContactScreen> {
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  bool get _isGuest {
    final user = ref.read(authProvider).value;
    return user == null || user.isAnonymous;
  }

  String? get _userEmail {
    final user = ref.read(authProvider).value;
    return user?.email;
  }

  String? get _userId {
    return ref.read(authProvider).value?.uid;
  }

  Future<void> _send() async {
    final title = _titleCtrl.text.trim();
    final body = _bodyCtrl.text.trim();

    if (title.isEmpty || body.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('제목과 내용을 모두 입력해주세요.')),
      );
      return;
    }

    setState(() => _sending = true);

    try {
      // 회원이면 Firestore에 저장
      if (!_isGuest) {
        await FirebaseFirestore.instance.collection('inquiries').add({
          'uid': _userId,
          'email': _userEmail,
          'title': title,
          'body': body,
          'replied': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      // 이메일 앱 열기
      final replyInfo = _isGuest ? '\n\n[비회원 문의 - 답변 불가]' : '\n\n[회원: $_userEmail]';
      final emailBody = '$body$replyInfo';

      final uri = Uri(
        scheme: 'mailto',
        path: 'wwebsvc@gmail.com',
        queryParameters: {
          'subject': '[CollaboPop 문의] $title',
          'body': emailBody,
        },
      );

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isGuest ? '이메일 앱이 열렸습니다.' : '문의가 등록되었습니다.'),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('문의 전송에 실패했습니다.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('문의하기', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 회원/비회원 안내
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _isGuest
                  ? Colors.orange.withValues(alpha: 0.1)
                  : c.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  _isGuest ? Icons.info_outline : Icons.check_circle_outline,
                  color: _isGuest ? Colors.orange : c.accent,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _isGuest
                        ? '비회원은 문의만 가능하며 답변을 받으실 수 없습니다.'
                        : '답변은 $_userEmail 으로 발송됩니다.',
                    style: TextStyle(
                      fontSize: 13,
                      color: _isGuest ? Colors.orange : c.accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 제목
          const Text('제목', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: _titleCtrl,
            decoration: InputDecoration(
              hintText: '문의 제목을 입력하세요',
              hintStyle: TextStyle(color: c.grey, fontSize: 14),
              filled: true,
              fillColor: c.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 내용
          const Text('내용', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: _bodyCtrl,
            maxLines: 8,
            decoration: InputDecoration(
              hintText: '문의 내용을 입력하세요',
              hintStyle: TextStyle(color: c.grey, fontSize: 14),
              filled: true,
              fillColor: c.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // 전송 버튼
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _sending ? null : _send,
              style: ElevatedButton.styleFrom(
                backgroundColor: c.accent,
                foregroundColor: c.background,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: _sending
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: c.background),
                    )
                  : const Text('전송', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }
}
