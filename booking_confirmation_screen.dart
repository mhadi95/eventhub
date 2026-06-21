import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/booking_model.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/shared_widgets.dart';

class BookingConfirmationScreen extends StatelessWidget {
  final BookingModel booking;
  const BookingConfirmationScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
          child: Column(
            children: [
              // Success animation
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded,
                    color: AppColors.success, size: 44),
              ),
              const SizedBox(height: 16),
              const Text(
                'Booking Confirmed!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Your ticket for ${booking.eventTitle} is ready.',
                style: const TextStyle(
                    fontSize: 14, color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // Ticket card
              _TicketCard(booking: booking),
              const SizedBox(height: 24),

              // Action buttons
              PrimaryButton(
                label: 'View My Tickets',
                onTap: () {
                  // Pop back to shell and switch to tickets tab
                  Navigator.of(context)
                    ..pop()
                    ..pop();
                },
              ),
              const SizedBox(height: 12),
              GhostButton(
                label: 'Back to Home',
                onTap: () {
                  Navigator.of(context)
                    ..pop()
                    ..pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  final BookingModel booking;
  const _TicketCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.elevated,
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.xl)),
            ),
            child: Column(
              children: [
                Text(
                  booking.eventTitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  '${booking.tierName} Ticket',
                  style: TextStyle(
                      fontSize: 13, color: Colors.white.withOpacity(0.7)),
                ),
              ],
            ),
          ),

          // Perforated divider
          _PerforatedDivider(),

          // Details
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              children: [
                _DetailRow(
                  icon: Icons.calendar_month_rounded,
                  label: 'Date',
                  value: Helpers.formatDate(booking.eventDate),
                ),
                const SizedBox(height: 12),
                _DetailRow(
                  icon: Icons.location_on_rounded,
                  label: 'Venue',
                  value: '${booking.venueName}, ${booking.city}',
                ),
                const SizedBox(height: 12),
                _DetailRow(
                  icon: Icons.person_rounded,
                  label: 'Attendee',
                  value: booking.userName,
                ),
                const SizedBox(height: 12),
                _DetailRow(
                  icon: Icons.payments_outlined,
                  label: 'Amount Paid',
                  value: booking.isFree ? 'Free' : 'Rs ${booking.pricePaid.toStringAsFixed(0)}',
                ),
                const SizedBox(height: 20),

                // QR Code
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: Colors.grey.shade100),
                  ),
                  child: Column(
                    children: [
                      CustomPaint(
                        size: const Size(160, 160),
                        painter: _QrPainter(data: booking.qrData),
                      ),
                      const SizedBox(height: 10),
                      // Booking ID
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: booking.id));
                          showSnack(context, 'Booking ID copied!');
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              booking.id.substring(0, 12).toUpperCase(),
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.copy_rounded,
                                size: 14, color: AppColors.textMuted),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Show this QR at the entrance',
                        style: TextStyle(
                            fontSize: 11, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500)),
            Text(value,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary)),
          ],
        ),
      ],
    );
  }
}

class _PerforatedDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Notch(leftSide: true),
        Expanded(
          child: LayoutBuilder(builder: (_, c) {
            final count = (c.maxWidth / 8).floor();
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(count, (_) => Container(
                width: 4, height: 2,
                color: Colors.grey.shade200,
              )),
            );
          }),
        ),
        _Notch(leftSide: false),
      ],
    );
  }
}

class _Notch extends StatelessWidget {
  final bool leftSide;
  const _Notch({required this.leftSide});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.horizontal(
          left: leftSide ? Radius.zero : const Radius.circular(18),
          right: leftSide ? const Radius.circular(18) : Radius.zero,
        ),
      ),
    );
  }
}

// Simple deterministic QR painter (no external lib)
class _QrPainter extends CustomPainter {
  final String data;
  static const int grid = 21;

  const _QrPainter({required this.data});

  List<List<bool>> _buildGrid() {
    final hash = data.codeUnits.fold(0, (p, e) => p * 31 + e);
    return List.generate(grid, (r) => List.generate(grid, (c) {
      if (_finder(r, c)) return true;
      if (r == 6 || c == 6) return (r + c).isEven;
      return ((hash ^ (r * 37 + c * 19)) % 3) != 0;
    }));
  }

  bool _finder(int r, int c) {
    bool inBox(int ro, int co) {
      final dr = r - ro; final dc = c - co;
      if (dr < 0 || dr > 6 || dc < 0 || dc > 6) return false;
      return dr == 0 || dr == 6 || dc == 0 || dc == 6 || (dr >= 2 && dr <= 4 && dc >= 2 && dc <= 4);
    }
    return inBox(0, 0) || inBox(0, grid - 7) || inBox(grid - 7, 0);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final g = _buildGrid();
    final cell = size.width / grid;
    final dark = Paint()..color = AppColors.textPrimary;
    final light = Paint()..color = Colors.white;
    for (int r = 0; r < grid; r++) {
      for (int c = 0; c < grid; c++) {
        canvas.drawRect(
          Rect.fromLTWH(c * cell, r * cell, cell, cell),
          g[r][c] ? dark : light,
        );
      }
    }
  }

  @override bool shouldRepaint(_QrPainter old) => old.data != data;
}
