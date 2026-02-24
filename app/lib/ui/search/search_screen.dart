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

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _search(String q) {
    ref.read(searchQueryProvider.notifier).set(q);
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(searchResultsProvider);
    final c = AppColors.of(context);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _ctrl,
          autofocus: true,
          style: TextStyle(color: c.white),
          decoration: InputDecoration(
            hintText: '브랜드, 이벤트명 검색',
            hintStyle: TextStyle(color: c.grey),
            border: InputBorder.none,
          ),
          onSubmitted: _search,
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: Text('취소', style: TextStyle(color: c.grey)),
          ),
        ],
      ),
      body: results.when(
        loading: () => Center(child: CircularProgressIndicator(color: c.accent)),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          if (_ctrl.text.isEmpty) {
            return Center(
              child: Text('검색어를 입력하세요', style: TextStyle(color: c.grey)),
            );
          }
          if (list.isEmpty) {
            return const EmptyState(message: '검색 결과가 없어요');
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (_, i) => EventCard(
              event: list[i],
              onTap: () => context.push('/detail/${list[i].id}'),
            ),
          );
        },
      ),
    );
  }
}
