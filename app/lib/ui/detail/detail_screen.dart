import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/event.dart';
import '../../providers/event_provider.dart';
import '../../providers/bookmark_provider.dart';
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
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: c.background,
            flexibleSpace: FlexibleSpaceBar(
              background: event.imageUrl != null
                  ? CachedNetworkImage(
                      imageUrl: event.imageUrl!,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: c.card,
                      child: Icon(Icons.image, size: 60, color: c.grey),
                    ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share),
                onPressed: () => SharePlus.instance.share(
                  ShareParams(text: '${event.title}\n${event.sourceUrl ?? ''}'),
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      DdayBadge(dDay: event.dDay),
                      const SizedBox(width: 8),
                      Text(event.brand, style: TextStyle(color: c.grey, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    event.title,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 20),

                  // 기본 정보
                  _infoBox(context, event, df),
                  const SizedBox(height: 20),

                  // 설명
                  const Text('이벤트 설명', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(
                    event.description,
                    style: TextStyle(color: c.greyLight, fontSize: 14, height: 1.6),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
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
                final bookmarked = ref.watch(isBookmarkedProvider(eventId));
                final isSaved = bookmarked.value == true;
                return _bottomBtn(
                  context,
                  isSaved ? Icons.bookmark : Icons.bookmark_border,
                  isSaved ? '저장됨' : '저장',
                  () => toggleBookmark(eventId),
                );
              }),
              const SizedBox(width: 12),
              _bottomBtn(context, Icons.notifications_none, '알림', () {}),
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
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _infoRow(context, '📅 기간', '${df.format(event.startDate)} ~ ${df.format(event.endDate)}'),
          _infoRow(context, '⏳ 남은 일수', event.dDay < 0 ? '종료' : '${event.dDay}일'),
          _locationRow(context, event.location),
          _infoRow(context, '🎁 방문 필수', event.visitRequired ? '예' : '아니오'),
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
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14))),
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
            child: Text('📍 위치', style: TextStyle(color: c.grey, fontSize: 13)),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => _openMap(location),
              child: Text(
                location,
                style: TextStyle(
                  fontSize: 14,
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

  Widget _bottomBtn(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: c.white, size: 22),
          Text(label, style: TextStyle(fontSize: 10, color: c.grey)),
        ],
      ),
    );
  }
}
