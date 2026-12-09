import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/quest.dart';

class GameButton extends StatelessWidget {
  const GameButton({
    super.key,
    required this.label,
    this.onPressed,
    this.busy = false,
    this.icon = Icons.arrow_forward_rounded,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final IconData icon;
  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: busy ? null : onPressed,
    icon: busy
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(icon),
    label: Text(label),
  );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    this.eyebrow,
    required this.title,
    this.subtitle,
  });
  final String title;
  final String? eyebrow;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (eyebrow != null) ...[
        Text(
          eyebrow!,
          style: const TextStyle(
            color: GameColors.lime,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
      ],
      Text(
        title,
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: 8),
        Text(
          subtitle!,
          style: const TextStyle(color: Color(0xFFB6C9BC), height: 1.5),
        ),
      ],
    ],
  );
}

class QuestImage extends StatelessWidget {
  const QuestImage({super.key, required this.url, this.height = 180});
  final String url;
  final double height;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : const ColoredBox(
              color: GameColors.panel,
              child: Center(child: CircularProgressIndicator()),
            ),
      errorBuilder: (context, error, stack) => const ColoredBox(
        color: GameColors.panel,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.hide_image_outlined, size: 36),
              SizedBox(height: 8),
              Text('Fotografía no disponible'),
            ],
          ),
        ),
      ),
    ),
  );
}

class QuestStatusBadge extends StatelessWidget {
  const QuestStatusBadge({super.key, required this.status});
  final QuestStatus status;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: status == QuestStatus.completed
          ? GameColors.lime
          : GameColors.panel,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          status == QuestStatus.completed
              ? Icons.check_circle_outline
              : status == QuestStatus.active
              ? Icons.flag_outlined
              : Icons.explore_outlined,
          size: 14,
          color: status == QuestStatus.completed
              ? GameColors.dark
              : GameColors.cream,
        ),
        const SizedBox(width: 5),
        Text(
          statusLabel(status),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w900,
            color: status == QuestStatus.completed
                ? GameColors.dark
                : GameColors.cream,
          ),
        ),
      ],
    ),
  );
}

class MessagePanel extends StatelessWidget {
  const MessagePanel({
    super.key,
    required this.title,
    required this.message,
    this.onRetry,
    this.icon = Icons.explore_outlined,
  });
  final String title, message;
  final VoidCallback? onRetry;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 40, color: GameColors.lime),
        const SizedBox(height: 14),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        Text(message, textAlign: TextAlign.center),
        if (onRetry != null) ...[
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ],
    ),
  );
}

class ErrorNotice extends StatelessWidget {
  const ErrorNotice(this.message, {super.key});
  final String? message;
  @override
  Widget build(BuildContext context) => message == null
      ? const SizedBox.shrink()
      : Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF452D25),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline, color: GameColors.orange),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message!,
                  style: const TextStyle(color: GameColors.cream),
                ),
              ),
            ],
          ),
        );
}
