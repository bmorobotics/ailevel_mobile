import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/article.dart';
import '../../../shared/services/api_service.dart';
import '../widgets/level_switcher.dart';

final _articleProvider =
    FutureProvider.autoDispose.family<ArticleDetail, ({String id, String level})>(
  (ref, args) => ref.read(apiServiceProvider).getArticle(args.id, args.level),
);

class ArticleDetailScreen extends ConsumerStatefulWidget {
  final String articleId;
  final String initialLevel;

  const ArticleDetailScreen({
    super.key,
    required this.articleId,
    required this.initialLevel,
  });

  @override
  ConsumerState<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends ConsumerState<ArticleDetailScreen> {
  late String _currentLevel;

  @override
  void initState() {
    super.initState();
    _currentLevel = widget.initialLevel;
  }

  @override
  Widget build(BuildContext context) {
    final args = (id: widget.articleId, level: _currentLevel);
    final article = ref.watch(_articleProvider(args));

    return Scaffold(
      body: article.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Could not load article.')),
        data: (data) => CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: data.imageUrl != null ? 220 : 0,
              pinned: true,
              flexibleSpace: data.imageUrl != null
                  ? FlexibleSpaceBar(
                      background: Image.network(data.imageUrl!, fit: BoxFit.cover),
                    )
                  : null,
              actions: [
                IconButton(icon: const Icon(Icons.share), onPressed: () {}),
                IconButton(icon: const Icon(Icons.bookmark_border), onPressed: () {}),
              ],
            ),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Row(
                      children: [
                        Text(
                          data.topic.toUpperCase(),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const Text(' · '),
                        Text(
                          data.sourceName,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      data.content.title,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 16),
                  LevelSwitcher(
                    currentLevel: _currentLevel,
                    availableLevels: data.availableLevels,
                    onLevelChanged: (level) => setState(() => _currentLevel = level),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        data.content.body,
                        key: ValueKey(_currentLevel),
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(height: 1.7),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.quiz_outlined),
                        label: const Text('Take Quiz'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
