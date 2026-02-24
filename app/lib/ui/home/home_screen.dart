import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/event_provider.dart';
import '../../data/models/event.dart';
import '../theme/app_colors.dart';
import 'widgets/event_card.dart';
import 'widgets/section_header.dart';
import 'widgets/filter_chips.dart';
import '../common/skeleton_loader.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _filterIndex = 0;
  final _filters = ['전체', '진행중', '종료임박', '브랜드별'];

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(eventsProvider);
    final ending = ref.watch(endingEventsProvider);
    final c = AppColors.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const _CollaboPopLogo(),
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: c.white),
            onPressed: () => context.push('/search'),
          ),
          IconButton(
            icon: Icon(Icons.notifications_outlined, color: c.white),
            onPressed: () => context.push('/notifications'),
          ),
        ],
      ),
      body: events.when(
        loading: () => _buildSkeleton(c),
        error: (e, _) => Center(child: Text('오류: $e')),
        data: (allEvents) {
          // 필터 적용
          final filtered = _applyFilter(allEvents);
          final showSections = _filterIndex == 0;

          return ListView(
            children: [
              const SizedBox(height: 8),
              FilterChips(
                labels: _filters,
                selected: _filterIndex,
                onSelected: (i) => setState(() => _filterIndex = i),
              ),

              if (showSections) ...[
                // 진행 중
                const SectionHeader(title: '🔥 진행 중'),
                Builder(builder: (_) {
                  final active = allEvents.where((e) => !e.isEnded).toList();
                  return SizedBox(
                    height: 210,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: active.length.clamp(0, 10),
                      itemBuilder: (_, i) => EventCard(
                        event: active[i],
                        horizontal: true,
                        onTap: () => context.push('/detail/${active[i].id}'),
                      ),
                    ),
                  );
                }),

                // 종료 임박
                ending.when(
                  data: (list) {
                    if (list.isEmpty) return const SizedBox.shrink();
                    return Column(
                      children: [
                        const SectionHeader(title: '⏳ 종료 임박'),
                        SizedBox(
                          height: 210,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: list.length,
                            itemBuilder: (_, i) => EventCard(
                              event: list[i],
                              horizontal: true,
                              onTap: () => context.push('/detail/${list[i].id}'),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),

                // 최신 등록
                const SectionHeader(title: '🆕 최신 등록'),
              ],

              // 이벤트 목록
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(40),
                  child: Center(child: Text('이벤트가 없어요', style: TextStyle(color: c.grey))),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: filtered
                        .take(showSections ? 10 : filtered.length)
                        .map((e) => EventCard(
                              event: e,
                              onTap: () => context.push('/detail/${e.id}'),
                            ))
                        .toList(),
                  ),
                ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  List<Event> _applyFilter(List<Event> all) {
    switch (_filterIndex) {
      case 1: return all.where((e) => !e.isEnded).toList();
      case 2: return all.where((e) => e.isEnding).toList();
      case 3: return List.from(all)..sort((a, b) => a.brand.compareTo(b.brand));
      default: return all;
    }
  }

  Widget _buildSkeleton(dynamic c) {
    return ListView(
      children: [
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: List.generate(4, (_) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: SkeletonLoader(width: 70, height: 32, radius: 20),
            )),
          ),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SkeletonLoader(height: 20, width: 120),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 210,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: List.generate(3, (_) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: SkeletonLoader(width: 200, height: 210, radius: 12),
            )),
          ),
        ),
        const SizedBox(height: 20),
        ...List.generate(3, (_) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: SkeletonLoader(height: 90, radius: 12),
        )),
      ],
    );
  }
}

class _CollaboPopLogo extends StatelessWidget {
  const _CollaboPopLogo();

  @override
  Widget build(BuildContext context) {
    const text = 'CollaboPop';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = AppColors.logoColors(isDark);

    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 20,
          fontFamily: 'Pretendard',
        ),
        children: [
          for (int i = 0; i < text.length; i++)
            TextSpan(
              text: text[i],
              style: TextStyle(color: colors[i % colors.length]),
            ),
        ],
      ),
    );
  }
}
