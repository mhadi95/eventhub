import 'package:cloud_firestore/cloud_firestore.dart';

enum EventStatus { draft, published, cancelled, completed }

class TicketTier {
  final String name;
  final double price;
  final int totalSeats;
  final int bookedSeats;
  final String? description;

  const TicketTier({
    required this.name,
    required this.price,
    required this.totalSeats,
    this.bookedSeats = 0,
    this.description,
  });

  int get availableSeats => totalSeats - bookedSeats;
  bool get isFree => price == 0;
  bool get isSoldOut => availableSeats <= 0;

  factory TicketTier.fromMap(Map<String, dynamic> map) => TicketTier(
        name: map['name'] as String? ?? '',
        price: (map['price'] as num?)?.toDouble() ?? 0,
        totalSeats: (map['totalSeats'] as num?)?.toInt() ?? 0,
        bookedSeats: (map['bookedSeats'] as num?)?.toInt() ?? 0,
        description: map['description'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'price': price,
        'totalSeats': totalSeats,
        'bookedSeats': bookedSeats,
        'description': description,
      };

  TicketTier copyWith({int? bookedSeats}) => TicketTier(
        name: name,
        price: price,
        totalSeats: totalSeats,
        bookedSeats: bookedSeats ?? this.bookedSeats,
        description: description,
      );
}

class EventModel {
  final String id;
  final String title;
  final String description;
  final String organizerId;
  final String organizerName;
  final String? organizerLogoUrl;
  final String category;
  final DateTime startDate;
  final DateTime endDate;
  final String venueName;
  final String venueAddress;
  final String city;
  final double? latitude;
  final double? longitude;
  final String? bannerUrl;
  final List<String> imageUrls;
  final List<TicketTier> ticketTiers;
  final int totalAttendees;
  final int savedCount;
  final EventStatus status;
  final List<String> tags;
  final DateTime createdAt;
  final bool isFeatured;

  const EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.organizerId,
    required this.organizerName,
    this.organizerLogoUrl,
    required this.category,
    required this.startDate,
    required this.endDate,
    required this.venueName,
    required this.venueAddress,
    required this.city,
    this.latitude,
    this.longitude,
    this.bannerUrl,
    this.imageUrls = const [],
    this.ticketTiers = const [],
    this.totalAttendees = 0,
    this.savedCount = 0,
    this.status = EventStatus.published,
    this.tags = const [],
    required this.createdAt,
    this.isFeatured = false,
  });

  bool get isFree => ticketTiers.every((t) => t.isFree);
  bool get isSoldOut => ticketTiers.isNotEmpty && ticketTiers.every((t) => t.isSoldOut);
  bool get isUpcoming => startDate.isAfter(DateTime.now());
  bool get isPast => endDate.isBefore(DateTime.now());

  double get minPrice {
    if (ticketTiers.isEmpty) return 0;
    final prices = ticketTiers.map((t) => t.price);
    return prices.reduce((a, b) => a < b ? a : b);
  }

  double get maxPrice {
    if (ticketTiers.isEmpty) return 0;
    final prices = ticketTiers.map((t) => t.price);
    return prices.reduce((a, b) => a > b ? a : b);
  }

  String get priceLabel {
    if (isFree) return 'Free';
    if (minPrice == maxPrice) return 'Rs ${minPrice.toStringAsFixed(0)}';
    return 'Rs ${minPrice.toStringAsFixed(0)} – ${maxPrice.toStringAsFixed(0)}';
  }

  factory EventModel.fromMap(Map<String, dynamic> map, String id) {
    List<TicketTier> tiers = [];
    if (map['ticketTiers'] != null) {
      tiers = (map['ticketTiers'] as List)
          .map((t) => TicketTier.fromMap(t as Map<String, dynamic>))
          .toList();
    }

    EventStatus status = EventStatus.published;
    switch (map['status'] as String?) {
      case 'draft': status = EventStatus.draft; break;
      case 'cancelled': status = EventStatus.cancelled; break;
      case 'completed': status = EventStatus.completed; break;
    }

    return EventModel(
      id: id,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      organizerId: map['organizerId'] as String? ?? '',
      organizerName: map['organizerName'] as String? ?? '',
      organizerLogoUrl: map['organizerLogoUrl'] as String?,
      category: map['category'] as String? ?? 'Other',
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: (map['endDate'] as Timestamp).toDate(),
      venueName: map['venueName'] as String? ?? '',
      venueAddress: map['venueAddress'] as String? ?? '',
      city: map['city'] as String? ?? '',
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      bannerUrl: map['bannerUrl'] as String?,
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      ticketTiers: tiers,
      totalAttendees: (map['totalAttendees'] as num?)?.toInt() ?? 0,
      savedCount: (map['savedCount'] as num?)?.toInt() ?? 0,
      status: status,
      tags: List<String>.from(map['tags'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isFeatured: map['isFeatured'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'organizerId': organizerId,
        'organizerName': organizerName,
        'organizerLogoUrl': organizerLogoUrl,
        'category': category,
        'startDate': Timestamp.fromDate(startDate),
        'endDate': Timestamp.fromDate(endDate),
        'venueName': venueName,
        'venueAddress': venueAddress,
        'city': city,
        'latitude': latitude,
        'longitude': longitude,
        'bannerUrl': bannerUrl,
        'imageUrls': imageUrls,
        'ticketTiers': ticketTiers.map((t) => t.toMap()).toList(),
        'totalAttendees': totalAttendees,
        'savedCount': savedCount,
        'status': status.name,
        'tags': tags,
        'createdAt': Timestamp.fromDate(createdAt),
        'isFeatured': isFeatured,
      };
}
