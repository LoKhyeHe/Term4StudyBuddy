import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_text_styles.dart';
import '../../providers/news_provider.dart';
import '../../providers/pomodoro_provider.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/common/empty_state.dart';

class NewsScreen extends ConsumerWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(pomodoroTimerProvider);

    if (timer.phase != PomodoroPhase.rest) {
      return EmptyState(
        icon: Icons.newspaper_outlined,
        title: 'News unlocks during breaks',
        subtitle:
            'Start a rest phase in Pomodoro to read a random CNA article.',
        action: OutlinedButton.icon(
          onPressed: () => context.go('/timer'),
          icon: const Icon(Icons.timer_outlined),
          label: const Text('Go to Timer'),
        ),
      );
    }

    final articleAsync = ref.watch(cnaRandomTodayArticleProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CNA Article Viewer',
                          style: AppTextStyles.headingMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Random article published today',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Pick another article',
                    onPressed: () => ref.refresh(cnaRandomTodayArticleProvider),
                    icon: const Icon(Icons.shuffle_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              articleAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (error, _) => AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Could not load CNA right now',
                        style: AppTextStyles.headingSmall,
                      ),
                      const SizedBox(height: 8),
                      Text('$error', style: AppTextStyles.bodySmall),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () =>
                            ref.refresh(cnaRandomTodayArticleProvider),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
                data: (article) {
                  if (article == null) {
                    return AppCard(
                      child: EmptyState(
                        icon: Icons.hourglass_empty_rounded,
                        title: 'No CNA articles found for today',
                        subtitle:
                            'Try again in a bit, or shuffle to check once more.',
                        action: FilledButton.icon(
                          onPressed: () =>
                              ref.refresh(cnaRandomTodayArticleProvider),
                          icon: const Icon(Icons.shuffle_rounded),
                          label: const Text('Try Again'),
                        ),
                      ),
                    );
                  }

                  return AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (article.imageUrl != null &&
                            article.imageUrl!.isNotEmpty) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              article.imageUrl!,
                              fit: BoxFit.cover,
                              height: 280,
                              width: double.infinity,
                              errorBuilder: (context, error, stackTrace) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        Text(article.title, style: AppTextStyles.headingMedium),
                        const SizedBox(height: 8),
                        Text(
                          DateFormat(
                            'EEE, d MMM yyyy • h:mm a',
                          ).format(article.publishedAt),
                          style: AppTextStyles.caption,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          article.description.isEmpty
                              ? 'No summary available for this article.'
                              : article.description,
                          style: AppTextStyles.bodyLarge,
                        ),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: () => _openArticle(article.link),
                          icon: const Icon(Icons.open_in_new_rounded),
                          label: const Text('Open Full CNA Article'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openArticle(String link) async {
    final uri = Uri.parse(link);
    await launchUrl(uri, mode: LaunchMode.platformDefault);
  }
}
