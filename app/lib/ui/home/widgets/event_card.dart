import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../data/models/event.dart';
import '../../theme/app_colors.dart';
import '../../common/dday_badge.dart';

class EventCard extends StatelessWidget {
  final Event event;
  final VoidCallback? onTap;
  final bool horizontal;

  const EventCard({
    super.key,
    required this.event,
    this.onTap,
    this.horizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    if (horizontal) return _buildHorizontal(context);
    return _buildVertical(context);
  }

  Widget _buildHorizontal(BuildContext context) {
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _image(context, height: 120, width: 200),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          event.brand,
                          style: TextStyle(fontSize: 12, color: c.grey),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (event.saveCount > 0) ...[
                        Icon(Icons.favorite, size: 12, color: c.grey),
                        const SizedBox(width: 2),
                        Text(
                          '${event.saveCount}',
                          style: TextStyle(fontSize: 11, color: c.grey),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  DdayBadge(dDay: event.dDay),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVertical(BuildContext context) {
    final c = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            _image(context, height: 90, width: 90),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.brand,
                      style: TextStyle(fontSize: 12, color: c.grey),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        DdayBadge(dDay: event.dDay),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            event.location,
                            style: TextStyle(fontSize: 11, color: c.grey),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (event.saveCount > 0) ...[
                          const SizedBox(width: 6),
                          Icon(Icons.favorite, size: 12, color: c.grey),
                          const SizedBox(width: 2),
                          Text(
                            '${event.saveCount}',
                            style: TextStyle(fontSize: 11, color: c.grey),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _image(BuildContext context, {required double height, required double width}) {
    final c = AppColors.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: event.imageUrl != null
          ? CachedNetworkImage(
              imageUrl: event.imageUrl!,
              height: height,
              width: width,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                height: height,
                width: width,
                color: c.cardLight,
              ),
              errorWidget: (_, __, ___) => _placeholder(context, height, width),
            )
          : _placeholder(context, height, width),
    );
  }

  Widget _placeholder(BuildContext context, double h, double w) {
    final c = AppColors.of(context);
    return Container(
      height: h,
      width: w,
      color: c.cardLight,
      child: Icon(Icons.image, color: c.grey, size: 28),
    );
  }
}
