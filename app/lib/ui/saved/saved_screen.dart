import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/save_provider.dart';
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
                  itemBuilder: (_, i) {
                    final event = events[i];
                    return Column(
                      children: [
                        EventCard(
                          event: event,
                          onTap: () => context.push('/detail/${event.id}'),
                        ),
                        // 알림 토글
                        Transform.translate(
                          offset: const Offset(0, -6),
                          child: Consumer(builder: (context, ref, _) {
                            final notify = ref.watch(isNotifyProvider(event.id));
                            final isOn = notify.value == true;
                            return GestureDetector(
                              onTap: () async {
                                final ok = await toggleNotify(event.id, event.endDate);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).clearSnackBars();
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                    content: Text(ok
                                        ? (isOn ? '알림이 해제되었습니다.' : '종료 하루 전 알림을 보내드릴게요!')
                                        : '알림 설정에 실패했습니다.'),
                                    duration: const Duration(seconds: 1),
                                  ));
                                }
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: c.card,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      isOn ? Icons.notifications_active : Icons.notifications_none,
                                      size: 18,
                                      color: isOn ? c.accent : c.grey,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '종료 알림',
                                      style: TextStyle(fontSize: 13, color: c.white),
                                    ),
                                    const Spacer(),
                                    Text(
                                      isOn ? 'ON' : 'OFF',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: isOn ? c.accent : c.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
