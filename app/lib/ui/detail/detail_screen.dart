import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/event.dart';
import '../../providers/event_provider.dart';
import '../../providers/save_provider.dart';
import '../theme/app_colors.dart';
import '../common/dday_badge.dart';

class DetailScreen extends ConsumerWidget {
  final String eventId;
  const DetailScreen({super.key, required this.eventId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(eventsProvider);
    final c = AppColors.of(context);

    return events.when(
      loading: () => Scaffold(
        body: Center(child: CircularProgressIndicator(color: c.accent)),
      ),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (list) {
        final event = list.where((e) => e.id == eventId).firstOrNull;
        if (event == null) {
          return const Scaffold(body: Center(child: Text('이벤트를 찾을 수 없습니다')));
        }
        return _body(context, ref, event);
      },
    );
  }

  Widget _body(BuildContext context, WidgetRef ref, Event event) {
    final df = DateFormat('yyyy.MM.dd');
    final c = AppColors.of(context);

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => SharePlus.instance.share(
              ShareParams(text: '${event.title}\n${event.sourceUrl ?? ''}'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 80),
        children: [
          Row(
            children: [
              DdayBadge(dDay: event.dDay, isSoldoutType: event.isSoldoutType, isUpcoming: event.isUpcoming),
              const SizedBox(width: 8),
              Text(event.brand, style: TextStyle(color: c.grey, fontSize: 13)),
              const Spacer(),
              if (event.saveCount > 0) ...[
                Icon(Icons.favorite, size: 14, color: c.grey),
                const SizedBox(width: 4),
                Text(
                  '${event.saveCount}',
                  style: TextStyle(fontSize: 13, color: c.grey),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            event.title,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: c.white,
            ),
          ),
          const SizedBox(height: 24),

          // 기본 정보
          _infoBox(context, event, df),
          const SizedBox(height: 24),

          // 설명
          Text(
            '이벤트 설명',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: c.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            event.description,
            style: TextStyle(color: c.greyLight, fontSize: 15, height: 1.6),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: c.background,
            border: Border(top: BorderSide(color: c.divider)),
          ),
          child: Row(
            children: [
              Consumer(builder: (context, ref, _) {
                final saved = ref.watch(isSavedProvider(eventId));
                final isSaved = saved.value == true;
                return _bottomBtn(
                  context,
                  isSaved ? Icons.bookmark : Icons.bookmark_border,
                  isSaved ? '저장됨' : '저장',
                  () async {
                    final result = await toggleSave(eventId);

                    if (context.mounted) {
                      String msg;
                      switch (result) {
                        case SaveResult.ok:
                          msg = isSaved ? '저장이 해제되었습니다.' : '이벤트를 저장했습니다.';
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
                  active: isSaved,
                );
              }),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _openMap(event.location),
                  icon: const Icon(Icons.directions, size: 18),
                  label: const Text('길찾기', style: TextStyle(fontWeight: FontWeight.w700)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c.accent,
                    foregroundColor: c.background,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoBox(BuildContext context, Event event, DateFormat df) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          _infoRow(context, '기간', event.isSoldoutType
              ? '${df.format(event.startDate)} ~'
              : '${df.format(event.startDate)} ~ ${df.format(event.endDate)}'),
          _infoRow(context, '남은 일수', event.isSoldoutType
              ? '품절 시 종료'
              : (event.dDay < 0 ? '종료' : '${event.dDay}일')),
          _locationRow(context, event.location),
          _infoRow(context, '방문 필수', event.visitRequired ? '예' : '아니오'),
        ],
      ),
    );
  }

  Widget _infoRow(BuildContext context, String label, String value) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: TextStyle(color: c.grey, fontSize: 13)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 15))),
        ],
      ),
    );
  }

  Future<void> _openMap(String address) async {
    final encoded = Uri.encodeComponent(address);
    final naverUrl = Uri.parse('nmap://search?query=$encoded');
    final kakaoUrl = Uri.parse('kakaomap://search?q=$encoded');
    final googleUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$encoded');

    if (await canLaunchUrl(naverUrl)) {
      await launchUrl(naverUrl);
    } else if (await canLaunchUrl(kakaoUrl)) {
      await launchUrl(kakaoUrl);
    } else {
      await launchUrl(googleUrl, mode: LaunchMode.externalApplication);
    }
  }

  Widget _locationRow(BuildContext context, String location) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text('위치', style: TextStyle(color: c.grey, fontSize: 13)),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => _openMap(location),
              child: Text(
                location,
                style: TextStyle(
                  fontSize: 15,
                  color: c.accent,
                  decoration: TextDecoration.underline,
                  decorationColor: c.accent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomBtn(BuildContext context, IconData icon, String label, VoidCallback onTap, {bool active = false}) {
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: active ? c.accent : c.white, size: 22),
          Text(label, style: TextStyle(fontSize: 10, color: active ? c.accent : c.grey)),
        ],
      ),
    );
  }
}
