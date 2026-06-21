import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../services/event_service.dart';
import '../../models/event_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import '../../utils/helpers.dart';
import 'event_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> _categories = [
    'All', 'Music', 'Tech', 'Food', 'Art', 'Sports', 'Business', 'Education', 'Health',
  ];
  int _selectedCat = 0;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async => setState(() {}),
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              // ── App bar ──────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, ${user?.name.split(' ').first ?? 'there'} 👋',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              "What's happening near you?",
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Avatar
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            Helpers.initials(user?.name ?? 'U'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Search bar ───────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: GestureDetector(
                    onTap: () {
                      // Switch to Explore tab — handled in shell
                      DefaultTabController.of(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 13),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search_rounded,
                              color: AppColors.textMuted, size: 20),
                          const SizedBox(width: 10),
                          Text(
                            'Search events, venues, organizers...',
                            style: TextStyle(
                                color: Colors.grey[400], fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ── Category chips ───────────────────────────────────────────
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 48,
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
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: sel ? AppColors.primary : Colors.white,
                            borderRadius:
                                BorderRadius.circular(AppRadius.full),
                            border: Border.all(
                              color: sel
                                  ? AppColors.primary
                                  : Colors.grey.shade200,
                            ),
                          ),
                          child: Text(
                            _categories[i],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: sel
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // ── Featured events ──────────────────────────────────────────
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: '✨ Featured',
                  actionLabel: 'See all',
                  onAction: () {},
                ),
              ),
              SliverToBoxAdapter(child: _FeaturedCarousel(provider: provider)),

              // ── Upcoming events ──────────────────────────────────────────
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Upcoming Events',
                  actionLabel: 'See all',
                  onAction: () {},
                ),
              ),
              _UpcomingList(
                provider: provider,
                category: _selectedCat == 0
                    ? null
                    : _categories[_selectedCat],
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Featured Carousel ──────────────────────────────────────────────────────────
class _FeaturedCarousel extends StatelessWidget {
  final AppProvider provider;
  const _FeaturedCarousel({required this.provider});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 240,
      child: StreamBuilder<List<EventModel>>(
        stream: EventService.featuredEventsStream(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              itemCount: 3,
              itemBuilder: (_, __) =>
                  const ShimmerCard(height: 220, width: 260),
            );
          }
          final events = snap.data!;
          if (events.isEmpty) {
            return const Center(
                child: Text('No featured events',
                    style: TextStyle(color: AppColors.textMuted)));
          }
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 0, 6, 8),
            physics: const BouncingScrollPhysics(),
            itemCount: events.length,
            itemBuilder: (_, i) {
              final e = events[i];
              return FeaturedEventCard(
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
      ),
    );
  }
}

// ── Upcoming List ──────────────────────────────────────────────────────────────
class _UpcomingList extends StatelessWidget {
  final AppProvider provider;
  final String? category;
  const _UpcomingList({required this.provider, this.category});

  @override
  Widget build(BuildContext context) {
    final stream = (category == null || category == 'All')
        ? EventService.upcomingEventsStream()
        : EventService.eventsByCategory(category!);

    return StreamBuilder<List<EventModel>>(
      stream: stream,
      builder: (context, snap) {
        if (!snap.hasData) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: List.generate(3, (_) => const ShimmerCard(height: 260)),
              ),
            ),
          );
        }
        final events = snap.data!;
        if (events.isEmpty) {
          return SliverToBoxAdapter(
            child: EmptyState(
              emoji: '🔍',
              title: 'No events found',
              subtitle: 'No upcoming events in this category yet.',
            ),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) {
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
              childCount: events.length,
            ),
          ),
        );
      },
    );
  }
}
