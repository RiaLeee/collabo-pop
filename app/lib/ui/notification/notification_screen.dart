import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/event_provider.dart';
import '../../data/models/event.dart';
import '../theme/app_colors.dart';
import '../common/empty_state.dart';

class NotificationScreen extends ConsumerWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(eventsProvider);
    final c = AppColors.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('알림', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: events.when(
        loading: () => Center(child: CircularProgressIndicator(color: c.accent)),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          final notifications = _buildNotifications(list);
          if (notifications.isEmpty) {
            return const EmptyState(message: '아직 알림이 없어요');
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: notifications.length,
            itemBuilder: (_, i) => _NotifTile(
              notif: notifications[i],
              onTap: () => context.push('/detail/${notifications[i].eventId}'),
            ),
          );
        },
      ),
    );
  }

  List<_NotifItem> _buildNotifications(List<Event> events) {
    final items = <_NotifItem>[];
    final now = DateTime.now();

    for (final e in events) {
      if (e.isEnding) {
        items.add(_NotifItem(
          icon: Icons.timer,
          title: '종료 임박',
          body: '${e.title} 이벤트가 ${e.dDay}일 후 종료됩니다',
          eventId: e.id,
          time: now,
        ));
      }
    }

    for (final e in events) {
      if (now.difference(e.createdAt).inDays <= 7) {
        items.add(_NotifItem(
          icon: Icons.new_releases_outlined,
          title: '새로운 이벤트',
          body: '${e.brand} x ${e.title} 콜라보가 시작되었어요!',
          eventId: e.id,
          time: e.createdAt,
        ));
      }
    }

    return items;
  }
}

class _NotifItem {
  final IconData icon;
  final String title;
  final String body;
  final String eventId;
  final DateTime time;

  _NotifItem({
    required this.icon,
    required this.title,
    required this.body,
    required this.eventId,
    required this.time,
  });
}

class _NotifTile extends StatelessWidget {
  final _NotifItem notif;
  final VoidCallback onTap;

  const _NotifTile({required this.notif, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: c.cardLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(notif.icon, color: c.accent, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notif.title,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    notif.body,
                    style: TextStyle(fontSize: 12, color: c.grey),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
