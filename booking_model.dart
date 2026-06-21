import 'package:cloud_firestore/cloud_firestore.dart';

enum BookingStatus { confirmed, cancelled, used }

class BookingModel {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final String eventId;
  final String eventTitle;
  final String eventBannerUrl;
  final String organizerId;
  final String tierName;
  final double pricePaid;
  final int quantity;
  final BookingStatus status;
  final String qrData;
  final String venueName;
  final String venueAddress;
  final String city;
  final DateTime eventDate;
  final DateTime bookedAt;

  const BookingModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.eventId,
    required this.eventTitle,
    this.eventBannerUrl = '',
    required this.organizerId,
    required this.tierName,
    required this.pricePaid,
    this.quantity = 1,
    this.status = BookingStatus.confirmed,
    required this.qrData,
    required this.venueName,
    required this.venueAddress,
    required this.city,
    required this.eventDate,
    required this.bookedAt,
  });

  bool get isUpcoming => eventDate.isAfter(DateTime.now());
  bool get isFree => pricePaid == 0;

  factory BookingModel.fromMap(Map<String, dynamic> map, String id) {
    BookingStatus status = BookingStatus.confirmed;
    switch (map['status'] as String?) {
      case 'cancelled': status = BookingStatus.cancelled; break;
      case 'used': status = BookingStatus.used; break;
    }

    return BookingModel(
      id: id,
      userId: map['userId'] as String? ?? '',
      userName: map['userName'] as String? ?? '',
      userEmail: map['userEmail'] as String? ?? '',
      eventId: map['eventId'] as String? ?? '',
      eventTitle: map['eventTitle'] as String? ?? '',
      eventBannerUrl: map['eventBannerUrl'] as String? ?? '',
      organizerId: map['organizerId'] as String? ?? '',
      tierName: map['tierName'] as String? ?? '',
      pricePaid: (map['pricePaid'] as num?)?.toDouble() ?? 0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      status: status,
      qrData: map['qrData'] as String? ?? '',
      venueName: map['venueName'] as String? ?? '',
      venueAddress: map['venueAddress'] as String? ?? '',
      city: map['city'] as String? ?? '',
      eventDate: (map['eventDate'] as Timestamp).toDate(),
      bookedAt: (map['bookedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'userName': userName,
        'userEmail': userEmail,
        'eventId': eventId,
        'eventTitle': eventTitle,
        'eventBannerUrl': eventBannerUrl,
        'organizerId': organizerId,
        'tierName': tierName,
        'pricePaid': pricePaid,
        'quantity': quantity,
        'status': status.name,
        'qrData': qrData,
        'venueName': venueName,
        'venueAddress': venueAddress,
        'city': city,
        'eventDate': Timestamp.fromDate(eventDate),
        'bookedAt': Timestamp.fromDate(bookedAt),
      };
}
