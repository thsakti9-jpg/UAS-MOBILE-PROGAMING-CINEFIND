import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../models/movie.dart';
import '../services/watch_history_service.dart';
import '../widgets/loading_view.dart';

class WatchHistoryPage extends StatelessWidget {
  final List<WatchHistoryEntry> entries;
  final bool isLoading;
  final Future<void> Function(Movie movie) onOpenMovie;
  final Future<void> Function(int movieId) onRemoveMovie;
  final Future<void> Function() onClearHistory;
  final VoidCallback onExplore;

  const WatchHistoryPage({
    super.key,
    required this.entries,
    required this.isLoading,
    required this.onOpenMovie,
    required this.onRemoveMovie,
    required this.onClearHistory,
    required this.onExplore,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 18, 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'YOUR WATCH HISTORY',
                        style: TextStyle(
                          color: Color(0xFFFF777F),
                          fontSize: 10,
                          letterSpacing: 2.0,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 7),
                      Text(
                        'Recently explored.',
                        style: TextStyle(
                          fontSize: 29,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.7,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Movies you have opened in CineFind.',
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                if (!isLoading && entries.isNotEmpty)
                  IconButton(
                    tooltip: 'Clear all history',
                    onPressed: () => _confirmClearAll(context),
                    icon: const Icon(
                      Icons.delete_sweep_outlined,
                      color: Colors.white70,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (isLoading)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: LoadingView(label: 'Loading your watch history...'),
          )
        else if (entries.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(34, 20, 34, 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.history_rounded,
                      size: 66,
                      color: Color(0xFF45454F),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No history yet',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Open a movie from Home or Explore. It will appear here automatically.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white54,
                        height: 1.5,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 19),
                    FilledButton.icon(
                      onPressed: onExplore,
                      style: FilledButton.styleFrom(
                        backgroundColor: cineRed,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      icon: const Icon(Icons.travel_explore_rounded, size: 18),
                      label: const Text(
                        'Explore movies',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _HistoryTile(
                    entry: entries[index],
                    onTap: () => onOpenMovie(entries[index].movie),
                    onRemove: () => onRemoveMovie(entries[index].movie.id),
                  ),
                ),
                childCount: entries.length,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF19191F),
        title: const Text('Clear watch history?'),
        content: const Text(
          'All movies in your watch history will be removed from this device.',
          style: TextStyle(color: Colors.white70, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: cineRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await onClearHistory();
    }
  }
}

class _HistoryTile extends StatelessWidget {
  final WatchHistoryEntry entry;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _HistoryTile({
    required this.entry,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final movie = entry.movie;

    return Container(
      decoration: BoxDecoration(
        color: cineSurface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFF292930)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(11),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: SizedBox(
                  width: 78,
                  height: 112,
                  child: movie.posterUrl.isEmpty
                      ? _posterPlaceholder()
                      : Image.network(
                          movie.posterUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => _posterPlaceholder(),
                        ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        movie.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 9,
                        runSpacing: 5,
                        children: [
                          Text(
                            movie.year,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 13,
                                color: cineGold,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                movie.voteAverage.toStringAsFixed(1),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Text(
                        _formatViewedAt(entry.viewedAt),
                        style: const TextStyle(
                          color: Color(0xFFFFA4A9),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 9),
                      const Text(
                        'TAP TO VIEW DETAILS',
                        style: TextStyle(
                          color: Colors.white38,
                          fontSize: 8,
                          letterSpacing: 1.0,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Remove from history',
              onPressed: onRemove,
              icon: const Icon(
                Icons.close_rounded,
                color: Colors.white54,
                size: 19,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _posterPlaceholder() {
    return Container(
      color: const Color(0xFF24242B),
      alignment: Alignment.center,
      child: const Icon(
        Icons.movie_outlined,
        size: 30,
        color: Colors.white30,
      ),
    );
  }
}

String _formatViewedAt(DateTime dateTime) {
  final viewedAt = dateTime.toLocal();
  final now = DateTime.now();
  final difference = now.difference(viewedAt);

  if (difference.isNegative || difference.inSeconds < 60) {
    return 'Just now';
  }
  if (difference.inMinutes < 60) {
    return '${difference.inMinutes} min ago';
  }
  if (difference.inHours < 24) {
    return '${difference.inHours} hr ago';
  }

  final sameDay = viewedAt.year == now.year &&
      viewedAt.month == now.month &&
      viewedAt.day == now.day;
  if (sameDay) return 'Today • ${_clock(viewedAt)}';

  final yesterday = now.subtract(const Duration(days: 1));
  final isYesterday = viewedAt.year == yesterday.year &&
      viewedAt.month == yesterday.month &&
      viewedAt.day == yesterday.day;
  if (isYesterday) return 'Yesterday • ${_clock(viewedAt)}';

  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final day = viewedAt.day.toString().padLeft(2, '0');
  return '$day ${months[viewedAt.month - 1]} ${viewedAt.year} • ${_clock(viewedAt)}';
}

String _clock(DateTime value) =>
    '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
