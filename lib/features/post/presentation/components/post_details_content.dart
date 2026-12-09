import 'package:flutter/material.dart';
import 'package:flutter_clean_template/features/post/domain/entity/entities.dart';
import 'package:flutter_clean_template/l10n/l10n.dart';

class PostDetailsContent extends StatelessWidget {
  const PostDetailsContent({required this.post, super.key});

  final PostEntity post;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          context.l10n.postAuthor(post.userId),
          style: textTheme.labelMedium,
        ),
        const SizedBox(height: 8),
        Text(post.title, style: textTheme.headlineSmall),
        const SizedBox(height: 16),
        Text(post.body, style: textTheme.bodyLarge),
      ],
    );
  }
}
