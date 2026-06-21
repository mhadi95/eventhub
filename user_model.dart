enum UserRole { attendee, organizer }

class UserModel {
  final String uid;
  final String email;
  final String name;
  final String? photoUrl;
  final UserRole role;
  final String? phone;
  final String? bio;
  final String? organizationName;  // for organizers
  final String? organizationLogo;  // for organizers
  final List<String> savedEventIds;
  final int eventsCreated;
  final int eventsAttended;
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.email,
    required this.name,
    this.photoUrl,
    required this.role,
    this.phone,
    this.bio,
    this.organizationName,
    this.organizationLogo,
    this.savedEventIds = const [],
    this.eventsCreated = 0,
    this.eventsAttended = 0,
    required this.createdAt,
  });

  bool get isOrganizer => role == UserRole.organizer;

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      email: map['email'] as String? ?? '',
      name: map['name'] as String? ?? '',
      photoUrl: map['photoUrl'] as String?,
      role: (map['role'] as String?) == 'organizer'
          ? UserRole.organizer
          : UserRole.attendee,
      phone: map['phone'] as String?,
      bio: map['bio'] as String?,
      organizationName: map['organizationName'] as String?,
      organizationLogo: map['organizationLogo'] as String?,
      savedEventIds: List<String>.from(map['savedEventIds'] ?? []),
      eventsCreated: (map['eventsCreated'] as num?)?.toInt() ?? 0,
      eventsAttended: (map['eventsAttended'] as num?)?.toInt() ?? 0,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as dynamic).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'email': email,
        'name': name,
        'photoUrl': photoUrl,
        'role': role == UserRole.organizer ? 'organizer' : 'attendee',
        'phone': phone,
        'bio': bio,
        'organizationName': organizationName,
        'organizationLogo': organizationLogo,
        'savedEventIds': savedEventIds,
        'eventsCreated': eventsCreated,
        'eventsAttended': eventsAttended,
        'createdAt': createdAt,
      };

  UserModel copyWith({
    String? name,
    String? photoUrl,
    String? phone,
    String? bio,
    String? organizationName,
    String? organizationLogo,
    List<String>? savedEventIds,
    int? eventsCreated,
    int? eventsAttended,
  }) {
    return UserModel(
      uid: uid,
      email: email,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role,
      phone: phone ?? this.phone,
      bio: bio ?? this.bio,
      organizationName: organizationName ?? this.organizationName,
      organizationLogo: organizationLogo ?? this.organizationLogo,
      savedEventIds: savedEventIds ?? this.savedEventIds,
      eventsCreated: eventsCreated ?? this.eventsCreated,
      eventsAttended: eventsAttended ?? this.eventsAttended,
      createdAt: createdAt,
    );
  }
}
