import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/event.dart';
import '../data/repositories/event_repository.dart';

final eventRepoProvider = Provider((_) => EventRepository());

final eventsProvider = StreamProvider<List<Event>>((ref) {
  return ref.watch(eventRepoProvider).watchPublished();
});

final endingEventsProvider = StreamProvider<List<Event>>((ref) {
  return ref.watch(eventRepoProvider).watchEnding();
});

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void set(String q) => state = q;
}

final searchResultsProvider = FutureProvider<List<Event>>((ref) {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) return Future.value([]);
  return ref.watch(eventRepoProvider).search(query);
});
