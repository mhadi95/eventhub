import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/event_model.dart';

class EventService {
  static final _db = FirebaseFirestore.instance;
  static final _storage = FirebaseStorage.instance;
  static final _events = _db.collection('events');

  // ── Upload image ──────────────────────────────────────────────────────────
  static Future<String> uploadImage(File file, String path) async {
    final ref = _storage.ref().child(path);
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  // ── Create event ──────────────────────────────────────────────────────────
  static Future<String> createEvent(EventModel event) async {
    final ref = _events.doc();
    final withId = EventModel(
      id: ref.id,
      title: event.title,
      description: event.description,
      organizerId: event.organizerId,
      organizerName: event.organizerName,
      organizerLogoUrl: event.organizerLogoUrl,
      category: event.category,
      startDate: event.startDate,
      endDate: event.endDate,
      venueName: event.venueName,
      venueAddress: event.venueAddress,
      city: event.city,
      latitude: event.latitude,
      longitude: event.longitude,
      bannerUrl: event.bannerUrl,
      imageUrls: event.imageUrls,
      ticketTiers: event.ticketTiers,
      status: event.status,
      tags: event.tags,
      createdAt: DateTime.now(),
    );
    await ref.set(withId.toMap());

    // Increment organizer's eventsCreated count
    await _db.collection('users').doc(event.organizerId).update({
      'eventsCreated': FieldValue.increment(1),
    });

    return ref.id;
  }

  // ── Update event ──────────────────────────────────────────────────────────
  static Future<void> updateEvent(String id, Map<String, dynamic> data) async {
    await _events.doc(id).update(data);
  }

  // ── Delete event ──────────────────────────────────────────────────────────
  static Future<void> deleteEvent(String id) async {
    await _events.doc(id).delete();
  }

  // ── Get single event ──────────────────────────────────────────────────────
  static Future<EventModel> getEvent(String id) async {
    final doc = await _events.doc(id).get();
    return EventModel.fromMap(doc.data()!, id);
  }

  // ── Stream single event ───────────────────────────────────────────────────
  static Stream<EventModel> eventStream(String id) {
    return _events.doc(id).snapshots().map((doc) =>
        EventModel.fromMap(doc.data()!, id));
  }

  // ── All published events stream ───────────────────────────────────────────
  static Stream<List<EventModel>> allEventsStream({String? city}) {
    Query query = _events
        .where('status', isEqualTo: 'published')
        .orderBy('startDate');
    if (city != null && city.isNotEmpty) {
      query = query.where('city', isEqualTo: city);
    }
    return query.snapshots().map((s) =>
        s.docs.map((d) => EventModel.fromMap(d.data() as Map<String, dynamic>, d.id)).toList());
  }

  // ── Featured events ───────────────────────────────────────────────────────
  static Stream<List<EventModel>> featuredEventsStream() {
    return _events
        .where('status', isEqualTo: 'published')
        .where('isFeatured', isEqualTo: true)
        .orderBy('startDate')
        .limit(6)
        .snapshots()
        .map((s) => s.docs
            .map((d) => EventModel.fromMap(d.data() as Map<String, dynamic>, d.id))
            .toList());
  }

  // ── Upcoming events ───────────────────────────────────────────────────────
  static Stream<List<EventModel>> upcomingEventsStream({int limit = 20}) {
    return _events
        .where('status', isEqualTo: 'published')
        .where('startDate', isGreaterThan: Timestamp.fromDate(DateTime.now()))
        .orderBy('startDate')
        .limit(limit)
        .snapshots()
        .map((s) => s.docs
            .map((d) => EventModel.fromMap(d.data() as Map<String, dynamic>, d.id))
            .toList());
  }

  // ── Events by category ────────────────────────────────────────────────────
  static Stream<List<EventModel>> eventsByCategory(String category) {
    return _events
        .where('status', isEqualTo: 'published')
        .where('category', isEqualTo: category)
        .orderBy('startDate')
        .snapshots()
        .map((s) => s.docs
            .map((d) => EventModel.fromMap(d.data() as Map<String, dynamic>, d.id))
            .toList());
  }

  // ── Organizer's events ────────────────────────────────────────────────────
  static Stream<List<EventModel>> organizerEventsStream(String organizerId) {
    return _events
        .where('organizerId', isEqualTo: organizerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => EventModel.fromMap(d.data() as Map<String, dynamic>, d.id))
            .toList());
  }

  // ── Search events ─────────────────────────────────────────────────────────
  static Future<List<EventModel>> searchEvents(String query) async {
    final q = query.toLowerCase().trim();
    final snap = await _events
        .where('status', isEqualTo: 'published')
        .orderBy('startDate')
        .get();

    return snap.docs
        .map((d) => EventModel.fromMap(d.data() as Map<String, dynamic>, d.id))
        .where((e) =>
            e.title.toLowerCase().contains(q) ||
            e.category.toLowerCase().contains(q) ||
            e.city.toLowerCase().contains(q) ||
            e.venueName.toLowerCase().contains(q) ||
            e.organizerName.toLowerCase().contains(q) ||
            e.tags.any((t) => t.toLowerCase().contains(q)))
        .toList();
  }

  // ── Seed demo events ──────────────────────────────────────────────────────
  static Future<void> seedIfEmpty() async {
    final snap = await _events.limit(1).get();
    if (snap.docs.isNotEmpty) return;

    final batch = _db.batch();
    final now = DateTime.now();

    for (final seed in _seedEvents(now)) {
      final ref = _events.doc();
      final data = {
        ...seed,
        'id': ref.id,
        'createdAt': Timestamp.fromDate(now),
      };
      batch.set(ref, data);
    }
    await batch.commit();
  }

  static List<Map<String, dynamic>> _seedEvents(DateTime now) => [
        {
          'title': 'SoundWave Music Festival 2026',
          'description':
              "Pakistan's premier annual music festival returns with a stellar lineup of 60+ artists across 5 stages. Expect indie rock, electronic beats, Sufi fusion, and classical performances under the stars. Food streets, art installations, and exclusive backstage experiences await.\n\nFeaturing headline acts from across South Asia, the Middle East, and beyond — this is not just a concert, it's a cultural movement.",
          'organizerId': 'demo-organizer-1',
          'organizerName': 'EventsHub Pakistan',
          'category': 'Music',
          'startDate': Timestamp.fromDate(now.add(const Duration(days: 15))),
          'endDate': Timestamp.fromDate(now.add(const Duration(days: 15, hours: 8))),
          'venueName': 'Lake View Park Amphitheatre',
          'venueAddress': 'Lake View Park, Margalla Road, Islamabad',
          'city': 'Islamabad',
          'bannerUrl': null,
          'imageUrls': [],
          'ticketTiers': [
            {'name': 'General', 'price': 1500.0, 'totalSeats': 2000, 'bookedSeats': 847},
            {'name': 'VIP', 'price': 4500.0, 'totalSeats': 300, 'bookedSeats': 201},
            {'name': 'Backstage', 'price': 12000.0, 'totalSeats': 50, 'bookedSeats': 23},
          ],
          'totalAttendees': 1071,
          'savedCount': 342,
          'status': 'published',
          'tags': ['music', 'festival', 'live', 'indie', 'sufi'],
          'isFeatured': true,
        },
        {
          'title': 'Dev Summit Pakistan 2026',
          'description':
              'A full-day conference for developers, engineers, and tech leaders. Keynote talks, deep-dive workshops, and open networking sessions with Pakistan\'s brightest minds and international speakers from leading tech companies.\n\nTracks: Mobile Development · AI/ML · Cloud & DevOps · Open Source · Product & Design.',
          'organizerId': 'demo-organizer-2',
          'organizerName': 'TechPK',
          'category': 'Tech',
          'startDate': Timestamp.fromDate(now.add(const Duration(days: 22))),
          'endDate': Timestamp.fromDate(now.add(const Duration(days: 22, hours: 10))),
          'venueName': 'NUST Convention Centre',
          'venueAddress': 'H-12, NUST Campus, Islamabad',
          'city': 'Islamabad',
          'bannerUrl': null,
          'imageUrls': [],
          'ticketTiers': [
            {'name': 'Student', 'price': 0.0, 'totalSeats': 400, 'bookedSeats': 312},
            {'name': 'Professional', 'price': 2500.0, 'totalSeats': 600, 'bookedSeats': 287},
            {'name': 'Workshop Bundle', 'price': 5000.0, 'totalSeats': 100, 'bookedSeats': 67},
          ],
          'totalAttendees': 666,
          'savedCount': 198,
          'status': 'published',
          'tags': ['tech', 'dev', 'conference', 'programming', 'ai'],
          'isFeatured': true,
        },
        {
          'title': 'Karachi Food Festival 2026',
          'description':
              'Three days of culinary heaven featuring 200+ food stalls from across Pakistan and beyond. Street food classics, gourmet chefs, cooking masterclasses, and the great "Biryani Battle" competition.\n\nFree entry, pay per dish. Family-friendly with dedicated kids\' activities.',
          'organizerId': 'demo-organizer-3',
          'organizerName': 'Karachi Events Co',
          'category': 'Food',
          'startDate': Timestamp.fromDate(now.add(const Duration(days: 8))),
          'endDate': Timestamp.fromDate(now.add(const Duration(days: 10, hours: 10))),
          'venueName': 'Beach Luxury Hotel Grounds',
          'venueAddress': 'M.T. Khan Road, Karachi',
          'city': 'Karachi',
          'bannerUrl': null,
          'imageUrls': [],
          'ticketTiers': [
            {'name': 'Entry Pass', 'price': 0.0, 'totalSeats': 5000, 'bookedSeats': 2341},
          ],
          'totalAttendees': 2341,
          'savedCount': 876,
          'status': 'published',
          'tags': ['food', 'festival', 'biryani', 'street-food', 'karachi'],
          'isFeatured': true,
        },
        {
          'title': 'Pakistan Startup Summit',
          'description':
              'Connect with 50+ investors, 100+ startups, and visionary founders at Pakistan\'s premier startup event. Pitching competitions with Rs 10 million in prizes, investor panels, and market access workshops.',
          'organizerId': 'demo-organizer-2',
          'organizerName': 'TechPK',
          'category': 'Business',
          'startDate': Timestamp.fromDate(now.add(const Duration(days: 30))),
          'endDate': Timestamp.fromDate(now.add(const Duration(days: 30, hours: 9))),
          'venueName': 'Lahore Expo Centre',
          'venueAddress': 'Lahore Expo Centre, Johar Town, Lahore',
          'city': 'Lahore',
          'bannerUrl': null,
          'imageUrls': [],
          'ticketTiers': [
            {'name': 'Attendee', 'price': 3000.0, 'totalSeats': 800, 'bookedSeats': 423},
            {'name': 'Startup Exhibitor', 'price': 15000.0, 'totalSeats': 100, 'bookedSeats': 67},
          ],
          'totalAttendees': 490,
          'savedCount': 234,
          'status': 'published',
          'tags': ['startup', 'investment', 'entrepreneurship', 'business', 'lahore'],
          'isFeatured': false,
        },
        {
          'title': 'Art Week Islamabad 2026',
          'description':
              'A week-long celebration of Pakistani contemporary art. Exhibitions, live painting sessions, sculpture workshops, and interactive installations across 12 galleries.',
          'organizerId': 'demo-organizer-1',
          'organizerName': 'EventsHub Pakistan',
          'category': 'Art',
          'startDate': Timestamp.fromDate(now.add(const Duration(days: 5))),
          'endDate': Timestamp.fromDate(now.add(const Duration(days: 12))),
          'venueName': 'Pakistan National Council of the Arts',
          'venueAddress': 'Shakarparian, F-5, Islamabad',
          'city': 'Islamabad',
          'bannerUrl': null,
          'imageUrls': [],
          'ticketTiers': [
            {'name': 'Day Pass', 'price': 500.0, 'totalSeats': 1000, 'bookedSeats': 445},
            {'name': 'Week Pass', 'price': 2000.0, 'totalSeats': 300, 'bookedSeats': 87},
          ],
          'totalAttendees': 532,
          'savedCount': 156,
          'status': 'published',
          'tags': ['art', 'exhibition', 'painting', 'islamabad', 'culture'],
          'isFeatured': true,
        },
        {
          'title': 'LUMS Hackathon: Build for Impact',
          'description':
              '48-hour hackathon for teams of 2-5. Build solutions for education, healthcare, or agriculture in Pakistan. Prizes totalling Rs 5 million, mentors from top tech companies on-site.',
          'organizerId': 'demo-organizer-4',
          'organizerName': 'LUMS CSE Dept',
          'category': 'Education',
          'startDate': Timestamp.fromDate(now.add(const Duration(days: 18))),
          'endDate': Timestamp.fromDate(now.add(const Duration(days: 20))),
          'venueName': 'LUMS Main Campus',
          'venueAddress': 'DHA, Lahore Cantt, Lahore',
          'city': 'Lahore',
          'bannerUrl': null,
          'imageUrls': [],
          'ticketTiers': [
            {'name': 'Team Registration', 'price': 1000.0, 'totalSeats': 80, 'bookedSeats': 54},
          ],
          'totalAttendees': 54,
          'savedCount': 89,
          'status': 'published',
          'tags': ['hackathon', 'education', 'coding', 'lums', 'lahore'],
          'isFeatured': false,
        },
      ];
}
