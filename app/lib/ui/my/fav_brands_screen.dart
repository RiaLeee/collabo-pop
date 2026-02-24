import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/event_provider.dart';
import '../../providers/fav_brand_provider.dart';
import '../theme/app_colors.dart';

class FavBrandsScreen extends ConsumerWidget {
  const FavBrandsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = AppColors.of(context);
    final allEvents = ref.watch(eventsProvider);
    final favBrands = ref.watch(favBrandsProvider);
    final isAnon = FirebaseAuth.instance.currentUser?.isAnonymous == true;

    return Scaffold(
      appBar: AppBar(
        title: const Text('관심 브랜드', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: allEvents.when(
        loading: () => Center(child: CircularProgressIndicator(color: c.accent)),
        error: (e, _) => Center(child: Text('$e')),
        data: (events) {
          // 중복 제거 + 정렬
          final brands = events.map((e) => e.brand).toSet().toList()..sort();
          if (brands.isEmpty) {
            return Center(
              child: Text('등록된 브랜드가 없습니다', style: TextStyle(color: c.grey)),
            );
          }

          final followedSet = favBrands.value?.toSet() ?? {};

          return Column(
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
                          '비회원 상태 — 앱 재설치 시 관심 브랜드가 초기화됩니다.',
                          style: TextStyle(fontSize: 11, color: c.red),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: brands.length,
                  separatorBuilder: (_, __) => Divider(height: 1, color: c.divider),
                  itemBuilder: (_, i) {
                    final brand = brands[i];
                    final isFollowed = followedSet.contains(brand);
                    final eventCount = events.where((e) => e.brand == brand).length;

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 4),
                      title: Text(brand, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                      subtitle: Text(
                        '진행 중 이벤트 $eventCount개',
                        style: TextStyle(fontSize: 12, color: c.grey),
                      ),
                      trailing: GestureDetector(
                        onTap: () => toggleFavBrand(brand),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            isFollowed ? Icons.favorite : Icons.favorite_border,
                            key: ValueKey(isFollowed),
                            color: isFollowed ? c.accent : c.grey,
                            size: 22,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
