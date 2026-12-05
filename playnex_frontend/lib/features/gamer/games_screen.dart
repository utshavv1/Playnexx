
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

/// Gamer-facing catalogue.
/// Backend data comes from GET /api/games.
class GamesPage extends ConsumerStatefulWidget {
  const GamesPage({super.key});

  @override
  ConsumerState<GamesPage> createState() =>
      _GamesPageState();
}

class _GamesPageState extends ConsumerState<GamesPage> {
  final TextEditingController _search =
  TextEditingController();

  String _platform = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _filtered(
      List<Map<String, dynamic>> games,
      ) {
    final query = _search.text.trim().toLowerCase();

    return games.where((g) {
      final title =
      (g['title'] ?? '').toString().toLowerCase();

      final genre =
      (g['genre'] ?? '').toString().toLowerCase();

      final type = (g['platform'] ?? '').toString();

      return (_platform == 'All' || type == _platform) &&
          (title.contains(query) || genre.contains(query));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final asyncGames = ref.watch(gamesProvider);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 12),
            child: Text(
              'Games',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),

          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search games',
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                  onPressed: () {
                    _search.clear();
                    setState(() {});
                  },
                  icon: const Icon(Icons.close),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // PLATFORM FILTERS
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
            child: Row(
              children: [
                for (final (label, type) in [
                  ('All', 'All'),
                  ('PC Games', 'PC'),
                  ('PS5 Games', 'PS5'),
                  ('VR Games', 'VR'),
                ]) ...[
                  ChoiceChip(
                    label: Text(label),
                    selected: _platform == type,
                    onSelected: (_) {
                      setState(() => _platform = type);
                    },
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),

          const SizedBox(height: 12),

          // GAMES FROM BACKEND
          Expanded(
            child: asyncGames.when(
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),

              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.wifi_off_rounded,
                        size: 46,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Could not load games: $error',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 14),
                      FilledButton(
                        onPressed: () =>
                            ref.invalidate(gamesProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),

              data: (games) {
                final selected = _filtered(games);

                if (selected.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () =>
                        ref.refresh(gamesProvider.future),
                    child: ListView(
                      physics:
                      const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 90),
                        Icon(
                          Icons.sports_esports_rounded,
                          size: 64,
                        ),
                        SizedBox(height: 12),
                        Center(
                          child: Text('No games found'),
                        ),
                        SizedBox(height: 8),
                        Center(
                          child: Text(
                            'Try another search or filter.',
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return LayoutBuilder(
                  builder: (context, constraints) {
                    return RefreshIndicator(
                      onRefresh: () =>
                          ref.refresh(gamesProvider.future),
                      child: GridView.builder(
                        physics:
                        const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          16, 4, 16, 100,
                        ),
                        itemCount: selected.length,
                        gridDelegate:
                        SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount:
                          constraints.maxWidth > 600
                              ? 3
                              : 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 252,
                        ),
                        itemBuilder: (_, i) =>
                            _GameCard(game: selected[i]),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// GAME CARD
// ==========================================

class _GameCard extends StatelessWidget {
  final Map<String, dynamic> game;

  const _GameCard({required this.game});

  @override
  Widget build(BuildContext context) {
    final title = '${game['title'] ?? ''}';
    final genre = '${game['genre'] ?? ''}';
    final platform = '${game['platform'] ?? ''}';
    final description = '${game['description'] ?? ''}';
    final coverUrl = '${game['coverUrl'] ?? ''}';

    final colors = platform == 'PC'
        ? [
      const Color(0xFF4338CA),
      const Color(0xFF0891B2),
    ]
        : [
      const Color(0xFF7C3AED),
      const Color(0xFF2563EB),
    ];

    final fallback = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
      ),
      child: Icon(
        platform == 'PC'
            ? Icons.computer_rounded
            : platform == 'VR'
            ? Icons.vrpano_rounded
            : Icons.sports_esports_rounded,
        size: 62,
        color: Colors.white,
      ),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (sheetContext) => SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.viewInsetsOf(
                  sheetContext,
                ).bottom +
                    24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text('Platform: $platform'),
                    Text('Genre: $genre'),

                    if (description.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(description),
                    ],

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () =>
                            Navigator.pop(sheetContext),
                        child: const Text('Close'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 140,
              width: double.infinity,
              child: coverUrl.isEmpty
                  ? fallback
                  : Image.network(
                coverUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                fallback,
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      genre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),

                    const Spacer(),

                    Text(
                      platform,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context)
                            .colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
