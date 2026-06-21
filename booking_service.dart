import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_model.dart';
import '../models/event_model.dart';
import '../models/user_model.dart';

class BookingService {
  static final _db = FirebaseFirestore.instance;
  static final _bookings = _db.collection('bookings');
  static final _events = _db.collection('events');

  // ── Book a ticket ─────────────────────────────────────────────────────────
  static Future<BookingModel> bookTicket({
    required EventModel event,
    required UserModel user,
    required TicketTier tier,
    int quantity = 1,
  }) async {
    // Check seats available
    if (tier.availableSeats < quantity) {
      throw Exception('Not enough seats available');
    }

    // Check if already booked
    final existing = await _bookings
        .where('userId', isEqualTo: user.uid)
        .where('eventId', isEqualTo: event.id)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) {
      throw Exception('You have already registered for this event');
    }

    final ref = _bookings.doc();
    final now = DateTime.now();
    final bookingId = 'EH-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${ref.id.substring(0, 6).toUpperCase()}';

    final booking = BookingModel(
      id: ref.id,
      userId: user.uid,
      userName: user.name,
      userEmail: user.email,
      eventId: event.id,
      eventTitle: event.title,
      eventBannerUrl: event.bannerUrl ?? '',
      organizerId: event.organizerId,
      tierName: tier.name,
      pricePaid: tier.price * quantity,
      quantity: quantity,
      status: BookingStatus.confirmed,
      qrData: '${ref.id}|${user.uid}|${event.id}|$bookingId',
      venueName: event.venueName,
      venueAddress: event.venueAddress,
      city: event.city,
      eventDate: event.startDate,
      bookedAt: now,
    );

    // Run as batch
    final batch = _db.batch();
    batch.set(ref, booking.toMap());

    // Increment tier bookedSeats
    final updatedTiers = event.ticketTiers.map((t) {
      if (t.name == tier.name) return t.copyWith(bookedSeats: t.bookedSeats + quantity);
      return t;
    }).toList();

    batch.update(_events.doc(event.id), {
      'ticketTiers': updatedTiers.map((t) => t.toMap()).toList(),
      'totalAttendees': FieldValue.increment(quantity),
    });

    batch.update(_db.collection('users').doc(user.uid), {
      'eventsAttended': FieldValue.increment(1),
    });

    await batch.commit();
    return booking;
  }

  // ── Cancel booking ────────────────────────────────────────────────────────
  static Future<void> cancelBooking(String bookingId, String eventId, int quantity) async {
    final batch = _db.batch();
    batch.update(_bookings.doc(bookingId), {'status': 'cancelled'});
    batch.update(_events.doc(eventId), {
      'totalAttendees': FieldValue.increment(-quantity),
    });
    await batch.commit();
  }

  // ── User's bookings stream ────────────────────────────────────────────────
  static Stream<List<BookingModel>> userBookingsStream(String userId) {
    return _bookings
        .where('userId', isEqualTo: userId)
        .orderBy('bookedAt', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => BookingModel.fromMap(d.data() as Map<String, dynamic>, d.id))
            .toList());
  }

  // ── Organizer's event bookings stream ─────────────────────────────────────
  static Stream<List<BookingModel>> eventBookingsStream(String eventId) {
    return _bookings
        .where('eventId', isEqualTo: eventId)
        .orderBy('bookedAt', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => BookingModel.fromMap(d.data() as Map<String, dynamic>, d.id))
            .toList());
  }

  // ── Check if user has booked ──────────────────────────────────────────────
  static Future<bool> hasBooked(String userId, String eventId) async {
    final snap = await _bookings
        .where('userId', isEqualTo: userId)
        .where('eventId', isEqualTo: eventId)
        .where('status', isEqualTo: 'confirmed')
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }

  // ── Get organizer's total stats ───────────────────────────────────────────
  static Future<Map<String, int>> organizerStats(String organizerId) async {
    final snap = await _bookings
        .where('organizerId', isEqualTo: organizerId)
        .get();
    final confirmed = snap.docs.where((d) => d['status'] == 'confirmed').length;
    return {
      'total': snap.docs.length,
      'confirmed': confirmed,
      'cancelled': snap.docs.length - confirmed,
    };
  }
}
