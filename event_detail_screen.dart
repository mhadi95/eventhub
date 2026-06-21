import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/event_model.dart';
import '../../models/booking_model.dart';
import '../../providers/app_provider.dart';
import '../../services/event_service.dart';
import '../../services/booking_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import '../../utils/helpers.dart';
import 'booking_confirmation_screen.dart';

class EventDetailScreen extends StatefulWidget {
  final String eventId;
  const EventDetailScreen({super.key, required this.eventId});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  bool _hasBooked = false;
  bool _checkingBooking = true;

  @override
  void initState() {
    super.initState();
    _checkBooking();
  }

  Future<void> _checkBooking() async {
    final user = context.read<AppProvider>().user;
    if (user == null) { setState(() => _checkingBooking = false); return; }
    final booked = await BookingService.hasBooked(user.uid, widget.eventId);
    if (mounted) setState(() { _hasBooked = booked; _checkingBooking = false; });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<EventModel>(
      stream: EventService.eventStream(widget.eventId),
      builder: (context, snap) {
        if (!snap.hasData) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
          );
        }
        final event = snap.data!;
        return _EventDetailBody(
          event: event,
          hasBooked: _hasBooked,
          checkingBooking: _checkingBooking,
          onBookingComplete: () => setState(() => _hasBooked = true),
        );
      },
    );
  }
}

class _EventDetailBody extends StatelessWidget {
  final EventModel event;
  final bool hasBooked;
  final bool checkingBooking;
  final VoidCallback onBookingComplete;

  const _EventDetailBody({
    required this.event,
    required this.hasBooked,
    required this.checkingBooking,
    required this.onBookingComplete,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── SliverAppBar with banner ────────────────────────────────
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: AppColors.textPrimary,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.92),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          size: 16, color: AppColors.textPrimary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.92),
                      child: IconButton(
                        icon: Icon(
                          provider.isSaved(event.id)
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 18,
                          color: provider.isSaved(event.id)
                              ? AppColors.primary
                              : AppColors.textPrimary,
                        ),
                        onPressed: () => provider.toggleSaved(event.id),
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: _buildBanner(event),
                ),
              ),

              // ── Body content ────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category + status row
                      Row(
                        children: [
                          CategoryBadge(category: event.category),
                          const SizedBox(width: 8),
                          if (event.isFeatured)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.accent.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(AppRadius.full),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.star_rounded,
                                      size: 12, color: AppColors.accent),
                                  SizedBox(width: 4),
                                  Text('Featured',
                                      style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.accent)),
                                ],
                              ),
                            ),
                          if (event.isSoldOut) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.error.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(AppRadius.full),
                              ),
                              child: const Text('Sold Out',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.error)),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Title
                      Text(
                        event.title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text('by ',
                              style: TextStyle(
                                  fontSize: 13, color: Colors.grey[500])),
                          Text(
                            event.organizerName,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Info cards
                      _InfoRow(
                        icon: Icons.calendar_month_rounded,
                        label: 'Date & Time',
                        value: Helpers.formatDateRange(event.startDate, event.endDate),
                      ),
                      const SizedBox(height: 10),
                      _InfoRow(
                        icon: Icons.location_on_rounded,
                        label: 'Venue',
                        value: '${event.venueName}\n${event.venueAddress}',
                      ),
                      const SizedBox(height: 10),
                      _InfoRow(
                        icon: Icons.people_rounded,
                        label: 'Attending',
                        value: '${event.totalAttendees} people registered',
                      ),
                      const SizedBox(height: 24),

                      // About section
                      const Text(
                        'About this event',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _ExpandableText(text: event.description),
                      const SizedBox(height: 24),

                      // Tags
                      if (event.tags.isNotEmpty) ...[
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: event.tags.map((t) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(AppRadius.full),
                            ),
                            child: Text('#$t',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500)),
                          )).toList(),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // Ticket tiers
                      const Text(
                        'Ticket Options',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...event.ticketTiers.map((tier) => _TierCard(tier: tier)),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ── Sticky bottom bar ──────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _BottomBar(
              event: event,
              hasBooked: hasBooked,
              checkingBooking: checkingBooking,
              onBookingComplete: onBookingComplete,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner(EventModel event) {
    final color = AppColors.categoryColor(event.category);
    if (event.bannerUrl != null && event.bannerUrl!.isNotEmpty) {
      return Image.network(event.bannerUrl!, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _placeholderBanner(event, color));
    }
    return _placeholderBanner(event, color);
  }

  Widget _placeholderBanner(EventModel event, Color color) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(Helpers.categoryEmoji(event.category),
            style: const TextStyle(fontSize: 80)),
      ),
    );
  }
}

// ── Info row ──────────────────────────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppShadows.subtle,
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Expandable text ───────────────────────────────────────────────────────────
class _ExpandableText extends StatefulWidget {
  final String text;
  const _ExpandableText({required this.text});

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: Text(
            widget.text,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.65,
            ),
            maxLines: _expanded ? null : 4,
            overflow: _expanded ? null : TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Text(
            _expanded ? 'Show less' : 'Read more',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Ticket tier card ──────────────────────────────────────────────────────────
class _TierCard extends StatelessWidget {
  final TicketTier tier;
  const _TierCard({required this.tier});

  @override
  Widget build(BuildContext context) {
    final available = tier.availableSeats;
    final pct = tier.totalSeats > 0
        ? tier.bookedSeats / tier.totalSeats
        : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: tier.isSoldOut ? AppColors.error.withOpacity(0.2) : Colors.grey.shade100,
        ),
        boxShadow: AppShadows.subtle,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tier.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                tier.isFree ? 'Free' : 'Rs ${tier.price.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: tier.isFree ? AppColors.success : AppColors.primary,
                ),
              ),
            ],
          ),
          if (tier.description != null) ...[
            const SizedBox(height: 4),
            Text(tier.description!,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
          ],
          const SizedBox(height: 10),
          // Seats bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct.clamp(0.0, 1.0),
              backgroundColor: Colors.grey.shade100,
              color: tier.isSoldOut
                  ? AppColors.error
                  : pct > 0.8
                      ? AppColors.warning
                      : AppColors.primary,
              minHeight: 5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            tier.isSoldOut
                ? 'Sold out'
                : '$available seats remaining',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: tier.isSoldOut ? AppColors.error : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Bottom bar ────────────────────────────────────────────────────────────────
class _BottomBar extends StatefulWidget {
  final EventModel event;
  final bool hasBooked;
  final bool checkingBooking;
  final VoidCallback onBookingComplete;

  const _BottomBar({
    required this.event,
    required this.hasBooked,
    required this.checkingBooking,
    required this.onBookingComplete,
  });

  @override
  State<_BottomBar> createState() => _BottomBarState();
}

class _BottomBarState extends State<_BottomBar> {
  bool _booking = false;
  int _selectedTierIndex = 0;

  Future<void> _book() async {
    final provider = context.read<AppProvider>();
    final user = provider.user;
    if (user == null) return;

    final tier = widget.event.ticketTiers[_selectedTierIndex];
    setState(() => _booking = true);
    try {
      final booking = await BookingService.bookTicket(
        event: widget.event,
        user: user,
        tier: tier,
      );
      widget.onBookingComplete();
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BookingConfirmationScreen(booking: booking),
          ),
        );
      }
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _booking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.checkingBooking) return const SizedBox.shrink();

    final tiers = widget.event.ticketTiers;

    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 14, 20, MediaQuery.of(context).padding.bottom + 14),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: widget.hasBooked
          ? Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.08),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.success.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'You\'re registered for this event!',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            )
          : widget.event.isSoldOut
              ? Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.block_rounded, color: AppColors.error, size: 20),
                      SizedBox(width: 8),
                      Text('Sold Out',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.error)),
                    ],
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Tier picker if multiple
                    if (tiers.length > 1) ...[
                      SizedBox(
                        height: 36,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: tiers.length,
                          itemBuilder: (_, i) {
                            final sel = _selectedTierIndex == i;
                            return GestureDetector(
                              onTap: tiers[i].isSoldOut
                                  ? null
                                  : () => setState(() => _selectedTierIndex = i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: sel ? AppColors.primary : AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(AppRadius.full),
                                  border: Border.all(
                                    color: sel ? AppColors.primary : Colors.transparent,
                                  ),
                                ),
                                child: Text(
                                  '${tiers[i].name} • ${tiers[i].isFree ? "Free" : "Rs ${tiers[i].price.toStringAsFixed(0)}"}',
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
                      const SizedBox(height: 12),
                    ],
                    PrimaryButton(
                      label: tiers.isEmpty
                          ? 'Register Free'
                          : tiers[_selectedTierIndex].isFree
                              ? 'Register — Free'
                              : 'Get Tickets — Rs ${tiers[_selectedTierIndex].price.toStringAsFixed(0)}',
                      onTap: _book,
                      isLoading: _booking,
                    ),
                  ],
                ),
    );
  }
}
