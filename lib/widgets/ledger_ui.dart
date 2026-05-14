import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

class LedgerPageScaffold extends StatelessWidget {
  const LedgerPageScaffold({
    required this.title,
    required this.subtitle,
    required this.children,
    super.key,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      children: [
        const Positioned.fill(child: _AmbientBackdrop()),
        SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.headlineMedium),
                        const SizedBox(height: 8),
                        Text(subtitle, style: theme.textTheme.bodyLarge),
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 16),
                    trailing!,
                  ],
                ],
              ),
              const SizedBox(height: 22),
              ...children,
            ],
          ),
        ),
      ],
    );
  }
}

class LedgerSection extends StatelessWidget {
  const LedgerSection({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(20),
    this.margin = const EdgeInsets.only(bottom: 16),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.lineSoft),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.08),
            blurRadius: 26,
            offset: const Offset(0, 10),
          ),
          const BoxShadow(
            color: Color(0x14FFFFFF),
            blurRadius: 1,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: child,
    );

    if (onTap == null) {
      return content;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: content,
    );
  }
}

class LedgerSectionHeading extends StatelessWidget {
  const LedgerSectionHeading({
    required this.title,
    super.key,
    this.actionLabel,
  });

  final String title;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
        if (actionLabel != null)
          Text(actionLabel!, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class LedgerMetricTile extends StatelessWidget {
  const LedgerMetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.tint,
    required this.iconColor,
    super.key,
    this.caption,
    this.width = 0,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color tint;
  final Color iconColor;
  final String? caption;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tile = Container(
      width: width == 0 ? null : width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.canvasWarm,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.lineSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value, style: theme.textTheme.headlineSmall),
                    if (caption != null) ...[
                      const SizedBox(height: 4),
                      Text(caption!, style: theme.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
              LedgerIconBubble(
                icon: icon,
                backgroundColor: tint,
                iconColor: iconColor,
              ),
            ],
          ),
        ],
      ),
    );

    return tile;
  }
}

class LedgerActionTile extends StatelessWidget {
  const LedgerActionTile({
    required this.label,
    required this.caption,
    required this.icon,
    super.key,
    this.onTap,
  });

  final String label;
  final String caption;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        constraints: const BoxConstraints(minHeight: 88),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.canvasWarm,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.lineSoft),
        ),
        child: Row(
          children: [
            LedgerIconBubble(
              icon: icon,
              backgroundColor: AppColors.bronzeSoft,
              iconColor: AppColors.bronze,
              size: 36,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LedgerIconBubble extends StatelessWidget {
  const LedgerIconBubble({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    super.key,
    this.size = 40,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(size / 2),
      ),
      child: Icon(icon, color: iconColor, size: size * 0.5),
    );
  }
}

class LedgerPill extends StatelessWidget {
  const LedgerPill({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    super.key,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: foregroundColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class LedgerInfoRow extends StatelessWidget {
  const LedgerInfoRow({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.bodySmall),
        const SizedBox(height: 6),
        Text(value, style: theme.textTheme.titleMedium),
      ],
    );
  }
}

class _AmbientBackdrop extends StatelessWidget {
  const _AmbientBackdrop();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.canvasWarm, AppColors.canvas],
        ),
      ),
      child: Stack(
        children: const [
          Positioned(
            top: -30,
            right: -10,
            child: _GlowOrb(size: 180, color: Color(0x33F7C78B)),
          ),
          Positioned(
            top: 220,
            left: -70,
            child: _GlowOrb(size: 170, color: Color(0x14F5D6AB)),
          ),
          Positioned(
            bottom: 140,
            right: -80,
            child: _GlowOrb(size: 190, color: Color(0x10F3C98B)),
          ),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: color, blurRadius: size * 0.5, spreadRadius: 10),
          ],
        ),
      ),
    );
  }
}
