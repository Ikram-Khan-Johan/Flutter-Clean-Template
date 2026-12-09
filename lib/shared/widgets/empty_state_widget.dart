import 'package:flutter/material.dart';
import 'package:flutter_clean_template/l10n/l10n.dart';

/// The one widget for every empty and error state: icon, title,
/// description and, when [onRetry] is given, an action button.
///
/// Pass `fillViewport: false` inside a bounded slot (a `Column`, a
/// `SliverToBoxAdapter`); the default fills and scrolls the whole area so it
/// also works under a `RefreshIndicator`.
class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({
    required this.title,
    required this.description,
    this.icon = Icons.inbox_outlined,
    this.onRetry,
    this.actionLabel,
    this.fillViewport = true,
    super.key,
  });

  final String title;
  final String description;
  final IconData icon;
  final VoidCallback? onRetry;

  /// Defaults to "Retry".
  final String? actionLabel;
  final bool fillViewport;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: theme.colorScheme.outline),
          const SizedBox(height: 16),
          Text(
            title,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: Text(actionLabel ?? context.l10n.retry),
            ),
          ],
        ],
      ),
    );

    if (!fillViewport) return Center(child: content);

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(child: content),
        ),
      ),
    );
  }
}
