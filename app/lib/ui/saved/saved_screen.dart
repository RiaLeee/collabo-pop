import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/bookmark_provider.dart';
import '../theme/app_colors.dart';
import '../common/empty_state.dart';
import '../home/widgets/event_card.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedEventsProvider);
    final c = AppColors.of(context);
    final isAnon = FirebaseAuth.instance.currentUser?.isAnonymous == true;

    return Scaffold(
      appBar: AppBar(
        title: const Text('저장한 이벤트', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          // 비회원 경고
          if (isAnon)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: c.red.withValues(alpha: 0.08),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: c.red, size: 14),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '비회원 상태 — 앱 재설치 시 저장한 이벤트가 모두 사라집니다.',
                      style: TextStyle(fontSize: 11, color: c.red),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: saved.when(
              loading: () => Center(child: CircularProgressIndicator(color: c.accent)),
              error: (e, _) => Center(child: Text('$e')),
              data: (events) {
                if (events.isEmpty) {
                  return const EmptyState(
                    message: '아직 저장한 이벤트가 없어요',
                    buttonText: '이벤트 둘러보기',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: events.length,
                  itemBuilder: (_, i) => EventCard(
                    event: events[i],
                    onTap: () => context.push('/detail/${events[i].id}'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
