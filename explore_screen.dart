import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../services/event_service.dart';
import '../../models/event_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import 'event_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchCtrl = TextEditingController();
  List<EventModel>? _results;
  bool _searching = false;
  String _query = '';

  final List<String> _cities = ['All Cities', 'Islamabad', 'Lahore', 'Karachi', 'Peshawar', 'Quetta'];
  int _selectedCity = 0;

  final List<String> _categories = [
    'All', 'Music', 'Tech', 'Food', 'Art', 'Sports', 'Business', 'Education', 'Health',
  ];
  int _selectedCat = 0;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _search(String q) async {
    if (q.trim().isEmpty) {
      setState(() { _results = null; _query = ''; });
      return;
    }
    setState(() { _searching = true; _query = q; });
    final res = await EventService.searchEvents(q);
    setState(() { _results = res; _searching = false; });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header + Search
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Explore Events',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchCtrl,
                    onChanged: _search,
                    style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search events, venues, cities...',
                      prefixIcon: const Icon(Icons.search_rounded,
                          color: AppColors.textMuted, size: 20),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded,
                                  color: AppColors.textMuted, size: 18),
                              onPressed: () {
                                _searchCtrl.clear();
                                _search('');
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                  ),
                ],
              ),
            ),

            // Filters row
            if (_results == null) ...[
              // City filter
              SizedBox(
                height: 44,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 2),
                  itemCount: _cities.length,
                  itemBuilder: (_, i) {
                    final sel = _selectedCity == i;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCity = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: sel ? AppColors.textPrimary : Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          border: Border.all(
                            color: sel ? AppColors.textPrimary : Colors.grey.shade200,
                          ),
                        ),
                        child: Text(
                          _cities[i],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: sel ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Category filter
              SizedBox(
                height: 44,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                  itemCount: _categories.length,
                  itemBuilder: (_, i) {
                    final sel = _selectedCat == i;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCat = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: sel ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          border: Border.all(
                            color: sel ? AppColors.primary : Colors.grey.shade200,
                          ),
                        ),
                        child: Text(
                          _categories[i],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: sel ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],

            // Body
            Expanded(
              child: _results != null
                  ? _SearchResults(
                      results: _results!,
                      isLoading: _searching,
                      query: _query,
                      provider: provider,
                    )
                  : _BrowseList(
                      provider: provider,
                      city: _selectedCity == 0 ? null : _cities[_selectedCity],
                      category: _selectedCat == 0 ? null : _categories[_selectedCat],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  final List<EventModel> results;
  final bool isLoading;
  final String query;
  final AppProvider provider;

  const _SearchResults({
    required this.results,
    required this.isLoading,
    required this.query,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (results.isEmpty) {
      return EmptyState(
        emoji: '😕',
        title: 'No results for "$query"',
        subtitle: 'Try a different keyword, city, or category.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      physics: const BouncingScrollPhysics(),
      itemCount: results.length,
      itemBuilder: (_, i) {
        final e = results[i];
        return EventCard(
          event: e,
          isSaved: provider.isSaved(e.id),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: e.id)),
          ),
          onSave: () => provider.toggleSaved(e.id),
        );
      },
    );
  }
}

class _BrowseList extends StatelessWidget {
  final AppProvider provider;
  final String? city;
  final String? category;

  const _BrowseList({required this.provider, this.city, this.category});

  @override
  Widget build(BuildContext context) {
    Stream<List<EventModel>> stream;
    if (category != null) {
      stream = EventService.eventsByCategory(category!);
    } else {
      stream = EventService.allEventsStream(city: city);
    }

    return StreamBuilder<List<EventModel>>(
      stream: stream,
      builder: (context, snap) {
        if (!snap.hasData) {
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
            itemCount: 4,
            itemBuilder: (_, __) => const ShimmerCard(height: 260),
          );
        }
        final events = snap.data!;
        if (events.isEmpty) {
          return EmptyState(
            emoji: '🔍',
            title: 'No events found',
            subtitle: city != null
                ? 'No events in $city yet.'
                : 'No events in this category yet.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          physics: const BouncingScrollPhysics(),
          itemCount: events.length,
          itemBuilder: (_, i) {
            final e = events[i];
            return EventCard(
              event: e,
              isSaved: provider.isSaved(e.id),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => EventDetailScreen(eventId: e.id)),
              ),
              onSave: () => provider.toggleSaved(e.id),
            );
          },
        );
      },
    );
  }
}
