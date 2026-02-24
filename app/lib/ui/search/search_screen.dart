import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/event_provider.dart';
import '../theme/app_colors.dart';
import '../home/widgets/event_card.dart';
import '../common/empty_state.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _ctrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(eventsProvider);
    final c = AppColors.of(context);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _ctrl,
          autofocus: true,
          style: TextStyle(color: c.white),
          decoration: InputDecoration(
            hintText: '브랜드, 이벤트명, 위치 검색',
            hintStyle: TextStyle(color: c.grey),
            border: InputBorder.none,
          ),
          onChanged: (v) => setState(() => _query = v.toLowerCase()),
        ),
        actions: [
          if (_query.isNotEmpty)
            IconButton(
              icon: Icon(Icons.close, color: c.grey, size: 20),
              onPressed: () {
                _ctrl.clear();
                setState(() => _query = '');
              },
            ),
          TextButton(
            onPressed: () => context.pop(),
            child: Text('취소', style: TextStyle(color: c.grey)),
          ),
        ],
      ),
      body: events.when(
        loading: () => Center(child: CircularProgressIndicator(color: c.accent)),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          if (_query.isEmpty) {
            return Center(
              child: Text('검색어를 입력하세요', style: TextStyle(color: c.grey)),
            );
          }
          final results = list.where((e) =>
              e.title.toLowerCase().contains(_query) ||
              e.brand.toLowerCase().contains(_query) ||
              e.location.toLowerCase().contains(_query)).toList();
          if (results.isEmpty) {
            return const EmptyState(message: '검색 결과가 없어요');
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: results.length,
            itemBuilder: (_, i) => EventCard(
              event: results[i],
              onTap: () => context.push('/detail/${results[i].id}'),
            ),
          );
        },
      ),
    );
  }
}
