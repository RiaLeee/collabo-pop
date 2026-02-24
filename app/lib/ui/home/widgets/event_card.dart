import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/event.dart';
import '../../../providers/save_provider.dart';
import '../../theme/app_colors.dart';
import '../../common/dday_badge.dart';

class EventCard extends ConsumerWidget {
  final Event event;
  final VoidCallback? onTap;
  final bool grid;

  const EventCard({
    super.key,
    required this.event,
    this.onTap,
    this.grid = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (grid) return _buildGrid(context, ref);
    return _buildList(context, ref);
  }

  Widget _saveBtn(BuildContext context, WidgetRef ref, {required double size}) {
    final c = AppColors.of(context);
    final saved = ref.watch(isSavedProvider(event.id));
    final isSaved = saved.value == true;
    return GestureDetector(
      onTap: () async {
        final result = await toggleSave(event.id);
        if (context.mounted) {
          String msg;
          switch (result) {
            case SaveResult.ok:
              msg = isSaved ? '저장 해제' : '저장했습니다!';
            case SaveResult.loginRequired:
              msg = '회원 전용 기능입니다. 로그인 후 이용해주세요.';
            case SaveResult.limitReached:
              msg = '프리미엄 회원 전용 기능입니다. (무료 회원: 최대 $kMemberSaveLimit개)';
            case SaveResult.failed:
              msg = '저장 실패: ${lastSaveError ?? '알 수 없는 오류'}';
          }
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(msg),
            duration: const Duration(seconds: 2),
          ));
        }
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSaved ? Icons.bookmark : Icons.bookmark_border,
            size: size,
            color: isSaved ? c.accent : c.grey,
          ),
          if (event.saveCount > 0) ...[
            const SizedBox(width: 3),
            Text(
              '${event.saveCount}',
              style: TextStyle(fontSize: size - 2, color: c.grey),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              event.brand,
              style: TextStyle(fontSize: 11, color: c.grey),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(
              event.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: c.white,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              event.location,
              style: TextStyle(fontSize: 11, color: c.grey),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                DdayBadge(dDay: event.dDay, isSoldoutType: event.isSoldoutType, isUpcoming: event.isUpcoming),
                const Spacer(),
                _saveBtn(context, ref, size: 14),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  event.brand,
                  style: TextStyle(fontSize: 13, color: c.grey),
                ),
                const SizedBox(width: 8),
                DdayBadge(dDay: event.dDay, isSoldoutType: event.isSoldoutType, isUpcoming: event.isUpcoming),
                const Spacer(),
                _saveBtn(context, ref, size: 16),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              event.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: c.white,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              event.location,
              style: TextStyle(fontSize: 13, color: c.grey),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
