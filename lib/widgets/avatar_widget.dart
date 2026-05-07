import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../config.dart';

class UserAvatar extends StatelessWidget {
  final int userId;
  final bool hasAvatar;
  final String initials;
  final double size;
  final double borderRadius;
  final Color? bgColor;
  final Color? textColor;

  const UserAvatar({
    super.key,
    required this.userId,
    required this.hasAvatar,
    required this.initials,
    required this.size,
    this.borderRadius = 10,
    this.bgColor,
    this.textColor,
  });

  static String _url(int userId) => '${Config.baseUrl}/avatar/$userId';

  static Future<void> invalidate(int userId) =>
      CachedNetworkImage.evictFromCache(_url(userId));

  @override
  Widget build(BuildContext context) {
    if (hasAvatar) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: CachedNetworkImage(
          imageUrl: _url(userId),
          width: size,
          height: size,
          fit: BoxFit.cover,
          placeholder: (_, __) => _fallback(context),
          errorWidget: (_, __, ___) => _fallback(context),
        ),
      );
    }
    return _fallback(context);
  }

  Widget _fallback(BuildContext context) {
    final bg   = bgColor   ?? Theme.of(context).colorScheme.surfaceContainerHighest;
    final text = textColor ?? Theme.of(context).colorScheme.onSurface;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child: Text(
          initials.toUpperCase(),
          style: TextStyle(
            fontSize: size * 0.32,
            fontWeight: FontWeight.w600,
            color: text,
          ),
        ),
      ),
    );
  }
}
