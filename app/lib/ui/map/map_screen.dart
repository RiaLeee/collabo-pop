import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    // TODO: flutter_naver_map 또는 google_maps_flutter 연동
    return Scaffold(
      appBar: AppBar(
        title: const Text('지도', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list, color: c.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.map_outlined, size: 64, color: c.grey),
            const SizedBox(height: 12),
            Text('지도 기능 준비 중', style: TextStyle(color: c.grey)),
          ],
        ),
      ),
    );
  }
}
