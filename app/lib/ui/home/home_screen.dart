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
  String? _selectedBrand;
  final _filters = ['전체', '종료임박', '진행중', '최신등록', '진행 예정', '종료', '브랜드별'];

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(eventsProvider);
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
          final filtered = _applyFilter(allEvents);

          return ListView(
            children: [
              const SizedBox(height: 8),
              FilterChips(
                labels: _filters,
                selected: _filterIndex,
                onSelected: (i) => setState(() => _filterIndex = i),
              ),

              const SizedBox(height: 12),

              if (_filterIndex == 0) const _TipBanner(),

              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(40),
                  child: Center(child: Text('이벤트가 없어요', style: TextStyle(color: c.grey))),
                )
              else if (_filterIndex == 6)
                ..._buildBrandView(filtered, c)
              else if (_filterIndex == 0)
                _eventGrid(filtered)
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: filtered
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

  Widget _eventGrid(List<Event> events) {
    return LayoutBuilder(builder: (context, constraints) {
      final spacing = 10.0;
      final cardWidth = (constraints.maxWidth - 32 - spacing) / 2;
      final rows = <Widget>[];
      for (var i = 0; i < events.length; i += 2) {
        final row = <Widget>[
          SizedBox(
            width: cardWidth,
            child: EventCard(
              event: events[i],
              grid: true,
              onTap: () => context.push('/detail/${events[i].id}'),
            ),
          ),
        ];
        if (i + 1 < events.length) {
          row.add(SizedBox(width: spacing));
          row.add(SizedBox(
            width: cardWidth,
            child: EventCard(
              event: events[i + 1],
              grid: true,
              onTap: () => context.push('/detail/${events[i + 1].id}'),
            ),
          ));
        }
        rows.add(Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: row,
          ),
        ));
      }
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(children: rows),
      );
    });
  }

  String _mainBrand(String brand) {
    // "스타벅스, BAPE (베이비 마일로)" → "스타벅스"
    final comma = brand.indexOf(',');
    return (comma > 0 ? brand.substring(0, comma) : brand).trim();
  }

  List<Widget> _buildBrandView(List<Event> events, AppColors c) {
    final brands = <String>{};
    for (final e in events) {
      brands.add(_mainBrand(e.brand));
    }
    final brandList = brands.toList()..sort();

    final widgets = <Widget>[
      // 브랜드 선택 칩
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: brandList.map((brand) {
            final selected = _selectedBrand == brand;
            return GestureDetector(
              onTap: () => setState(() {
                _selectedBrand = selected ? null : brand;
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? c.background : c.card,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: selected ? c.accent : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  brand,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? c.accent : c.white,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    ];

    // 선택된 브랜드 이벤트 or 전체 그룹핑
    if (_selectedBrand != null) {
      final filtered = events.where((e) => _mainBrand(e.brand) == _selectedBrand).toList();
      widgets.add(Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: filtered
              .map((e) => EventCard(
                    event: e,
                    onTap: () => context.push('/detail/${e.id}'),
                  ))
              .toList(),
        ),
      ));
    } else {
      for (final brand in brandList) {
        final group = events.where((e) => _mainBrand(e.brand) == brand).toList();
        widgets.add(SectionHeader(title: brand));
        widgets.add(Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: group
                .map((e) => EventCard(
                      event: e,
                      onTap: () => context.push('/detail/${e.id}'),
                    ))
                .toList(),
          ),
        ));
      }
    }
    return widgets;
  }

  List<Event> _applyFilter(List<Event> all) {
    switch (_filterIndex) {
      case 1: return all.where((e) => e.isEnding).toList()..sort((a, b) => a.dDay.compareTo(b.dDay));
      case 2: return all.where((e) => !e.isEnded && !e.isUpcoming).toList();
      case 3: return all.where((e) => DateTime.now().difference(e.createdAt).inDays <= 3).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case 4: return all.where((e) => e.isUpcoming).toList()..sort((a, b) => a.startDate.compareTo(b.startDate));
      case 5: return all.where((e) => e.isEnded).toList()..sort((a, b) => b.endDate.compareTo(a.endDate));
      case 6: return List.from(all)..sort((a, b) => a.brand.compareTo(b.brand));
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
            children: List.generate(6, (_) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: SkeletonLoader(width: 70, height: 32, radius: 4),
            )),
          ),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SkeletonLoader(height: 20, width: 120),
        ),
        const SizedBox(height: 12),
        ...List.generate(6, (_) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: SkeletonLoader(height: 80, radius: 4),
        )),
      ],
    );
  }
}

class _TipBanner extends StatefulWidget {
  const _TipBanner();

  @override
  State<_TipBanner> createState() => _TipBannerState();
}

class _TipBannerState extends State<_TipBanner>
    with SingleTickerProviderStateMixin {
  static const _tips = [
    ('💡', '이벤트를 저장하고 마이페이지에서 모아보세요!'),
    ('⏰', '마감 임박! 종료임박 탭에서 놓치지 마세요!'),
    ('🔍', '내 최애 브랜드만 쏙! 브랜드별 탭을 확인해보세요!'),
    ('🆕', '새 이벤트가 왔어요! 최신등록 탭을 눌러보세요?!'),
  ];

  late final AnimationController _anim;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..value = 1.0;
    _startLoop();
  }

  void _startLoop() async {
    while (mounted) {
      await Future.delayed(const Duration(seconds: 4));
      if (!mounted) return;
      await _anim.reverse();
      if (!mounted) return;
      setState(() => _index = (_index + 1) % _tips.length);
      _anim.forward();
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final tip = _tips[_index];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: FadeTransition(
        opacity: _anim,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: c.accent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: c.accent.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Text(tip.$1, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  tip.$2,
                  style: TextStyle(fontSize: 14, color: c.white, fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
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
