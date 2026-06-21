import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/booking_model.dart';
import '../../providers/app_provider.dart';
import '../../services/booking_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shared_widgets.dart';
import '../../utils/helpers.dart';
import 'booking_confirmation_screen.dart';

class MyTicketsScreen extends StatefulWidget {
  const MyTicketsScreen({super.key});

  @override
  State<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends State<MyTicketsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppProvider>().user;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Tickets'),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: _TabToggle(controller: _tabs),
        ),
      ),
      body: user == null
          ? const EmptyState(
              emoji: '🎟️',
              title: 'Not logged in',
              subtitle: 'Sign in to see your tickets.',
            )
          : StreamBuilder<List<BookingModel>>(
              stream: BookingService.userBookingsStream(user.uid),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(
                      child: CircularProgressIndicator(color: AppColors.primary));
                }
                final all = snap.data!;
                final upcoming = all
                    .where((b) =>
                        b.status == BookingStatus.confirmed && b.isUpcoming)
                    .toList();
                final past = all
                    .where((b) =>
                        !b.isUpcoming || b.status == BookingStatus.cancelled)
                    .toList();

                return TabBarView(
                  controller: _tabs,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _TicketList(bookings: upcoming, isPast: false),
                    _TicketList(bookings: past, isPast: true),
                  ],
                );
              },
            ),
    );
  }
}

class _TabToggle extends StatelessWidget {
  final TabController controller;
  const _TabToggle({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: TabBar(
          controller: controller,
          indicator: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: AppShadows.subtle,
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textMuted,
          labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          dividerColor: Colors.transparent,
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'Past'),
          ],
        ),
      ),
    );
  }
}

class _TicketList extends StatelessWidget {
  final List<BookingModel> bookings;
  final bool isPast;
  const _TicketList({required this.bookings, required this.isPast});

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return EmptyState(
        emoji: isPast ? '📋' : '🎟️',
        title: isPast ? 'No past tickets' : 'No upcoming tickets',
        subtitle: isPast
            ? 'Events you\'ve attended will appear here.'
            : 'Book an event to get your first ticket!',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      physics: const BouncingScrollPhysics(),
      itemCount: bookings.length,
      itemBuilder: (_, i) => _BookingCard(booking: bookings[i]),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingModel booking;
  const _BookingCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final isValid = booking.status == BookingStatus.confirmed;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => BookingConfirmationScreen(booking: booking)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: AppShadows.card,
        ),
        child: Opacity(
          opacity: isValid ? 1 : 0.6,
          child: Column(
            children: [
              // Header strip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isValid
                      ? AppColors.primary.withOpacity(0.05)
                      : Colors.grey.shade50,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadius.lg)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isValid
                            ? AppColors.primary.withOpacity(0.1)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.confirmation_number_rounded,
                        color: isValid ? AppColors.primary : Colors.grey,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.eventTitle,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            booking.tierName,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isValid
                            ? (booking.isUpcoming
                                ? AppColors.success.withOpacity(0.1)
                                : Colors.grey.shade100)
                            : AppColors.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        booking.status == BookingStatus.cancelled
                            ? 'Cancelled'
                            : booking.isUpcoming
                                ? 'Upcoming'
                                : 'Past',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: booking.status == BookingStatus.cancelled
                              ? AppColors.error
                              : booking.isUpcoming
                                  ? AppColors.success
                                  : AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Details
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Row(
                  children: [
                    _MiniDetail(
                      icon: Icons.calendar_today_rounded,
                      text: Helpers.formatDateShort(booking.eventDate),
                    ),
                    const SizedBox(width: 16),
                    _MiniDetail(
                      icon: Icons.location_on_rounded,
                      text: booking.city,
                    ),
                    const Spacer(),
                    Text(
                      booking.isFree
                          ? 'Free'
                          : 'Rs ${booking.pricePaid.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),

              // QR hint
              if (isValid && booking.isUpcoming)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.04),
                    borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(AppRadius.lg)),
                    border: Border(
                        top: BorderSide(color: Colors.grey.shade100)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.qr_code_rounded,
                          size: 14, color: AppColors.primary),
                      SizedBox(width: 6),
                      Text(
                        'Tap to view QR ticket',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniDetail extends StatelessWidget {
  final IconData icon;
  final String text;
  const _MiniDetail({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text(text,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}
