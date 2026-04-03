import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/constants.dart';
import '../../../shared/models/article.dart';
import '../../../shared/services/api_service.dart';
import '../widgets/article_card.dart';

final _selectedTopicProvider = StateProvider<String?>((ref) => null);

final _feedProvider =
    FutureProvider.autoDispose.family<List<ArticleSummary>, String?>((ref, topic) async {
  return ref.read(apiServiceProvider).getFeed(topic: topic);
});

class HomeFeedScreen extends ConsumerWidget {
  const HomeFeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTopic = ref.watch(_selectedTopicProvider);
    final feed = ref.watch(_feedProvider(selectedTopic));

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Level News'),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () {}),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _TopicChip(
                  label: 'All',
                  selected: selectedTopic == null,
                  onTap: () => ref.read(_selectedTopicProvider.notifier).state = null,
                ),
                ...topicList.map(
                  (t) => _TopicChip(
                    label: topicLabels[t]!,
                    selected: selectedTopic == t,
                    onTap: () => ref.read(_selectedTopicProvider.notifier).state = t,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: feed.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 16),
              const Text('Could not load feed. Try again.'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(_feedProvider(selectedTopic)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (articles) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(_feedProvider(selectedTopic)),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: articles.length,
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ArticleCard(article: articles[i]),
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Feed'),
          NavigationDestination(icon: Icon(Icons.bookmark), label: 'Saved'),
          NavigationDestination(icon: Icon(Icons.quiz), label: 'Quiz'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
        selectedIndex: 0,
      ),
    );
  }
}

class _TopicChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TopicChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
