import 'package:flutter/material.dart';
import 'package:flutter_clean_template/features/post/domain/entity/entities.dart';
import 'package:flutter_clean_template/l10n/l10n.dart';

class PostTile extends StatelessWidget {
  const PostTile({required this.post, required this.onTap, super.key});

  final PostEntity post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.postAuthor(post.userId),
                style: textTheme.labelSmall,
              ),
              const SizedBox(height: 4),
              Text(
                post.title,
                style: textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(post.body, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}
