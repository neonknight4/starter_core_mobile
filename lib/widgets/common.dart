import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';
import 'role_colors.dart';

class SectionHeader extends StatelessWidget {
  final String label;
  final EdgeInsets padding;
  const SectionHeader(this.label, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(20, 20, 20, 10),
  });

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);
    return Padding(
      padding: padding,
      child: Text(
        label.toUpperCase(),
        style: AppType.monoLabel.copyWith(color: c.textTertiary),
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color? dot;
  final String? trend;
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.dot,
    this.trend,
  });

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: c.bg1,
        border: Border.all(color: c.borderSubtle),
        borderRadius: AppRadius.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [
            if (dot != null) ...[
              Container(
                width: 5, height: 5,
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
            ],
            Flexible(
              child: Text(
                label.toUpperCase(),
                style: AppType.monoTiny.copyWith(color: c.textTertiary),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ]),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.w500,
              color: c.textPrimary, letterSpacing: -0.4,
            ),
          ),
          if (trend != null) ...[
            const SizedBox(height: 6),
            Text(trend!, style: AppType.monoTiny.copyWith(color: c.textTertiary)),
          ],
        ],
      ),
    );
  }
}

class ListRow extends StatelessWidget {
  final String headline;
  final String? supporting;
  final Widget? leading;
  final Widget? trailing;
  final bool last;
  final VoidCallback? onTap;

  const ListRow({
    super.key,
    required this.headline,
    this.supporting,
    this.leading,
    this.trailing,
    this.last = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: AppSpacing.listRowPadding,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: last ? Colors.transparent : c.borderSubtle),
          ),
        ),
        child: Row(children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  headline,
                  style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w500, color: c.textPrimary,
                  ),
                ),
                if (supporting != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    supporting!,
                    style: TextStyle(fontSize: 12, color: c.textTertiary),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null)
            trailing!
          else
            Icon(Icons.chevron_right, size: 18, color: c.textQuaternary),
        ]),
      ),
    );
  }
}

class InitialsAvatar extends StatelessWidget {
  final String name;
  final double size;
  const InitialsAvatar({super.key, required this.name, this.size = 38});

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);
    final initials = name.split(' ')
        .map((p) => p.isNotEmpty ? p[0] : '')
        .take(2)
        .join()
        .toUpperCase();
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: c.bg3,
        border: Border.all(color: c.borderSubtle),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            fontSize: size * 0.32,
            fontWeight: FontWeight.w600,
            color: c.textSecondary,
          ),
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  const StatusBadge({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 6, height: 6,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(label, style: TextStyle(fontSize: 11, color: c.textTertiary)),
    ]);
  }
}

class SurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final BorderRadius? radius;
  final bool dashed;

  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = AppSpacing.cardPadding,
    this.radius,
    this.dashed = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: c.bg1,
        border: Border.all(color: dashed ? c.borderDefault : c.borderSubtle),
        borderRadius: radius ?? AppRadius.card,
      ),
      child: child,
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: c.bg3,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(icon, size: 18, color: c.textTertiary),
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 13, fontWeight: FontWeight.w500, color: c.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: c.textTertiary),
        ),
      ]),
    );
  }
}
