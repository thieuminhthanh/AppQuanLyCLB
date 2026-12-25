enum UserRole { admin, member }

class ClubMember {
  final String id;
  final String fullName;
  final String className;
  final String position;
  final String dateOfBirth; // dd/MM/yyyy
  final String username;
  final String password; // ddmmyyyy
  final UserRole role;
  final String studentCode;
  final String email;
  final String phone;
  final String? avatarAsset;

  const ClubMember({
    required this.id,
    required this.fullName,
    required this.className,
    required this.position,
    required this.dateOfBirth,
    required this.username,
    required this.password,
    required this.role,
    this.studentCode = '',
    this.email = '',
    this.phone = '',
    this.avatarAsset,
  });

  bool get isAdmin => role == UserRole.admin;

  ClubMember copyWith({
    String? fullName,
    String? className,
    String? position,
    String? dateOfBirth,
    String? studentCode,
    String? email,
    String? phone,
    String? avatarAsset,
  }) {
    return ClubMember(
      id: id,
      fullName: fullName ?? this.fullName,
      className: className ?? this.className,
      position: position ?? this.position,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      username: username,
      password: password,
      role: role,
      studentCode: studentCode ?? this.studentCode,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarAsset: avatarAsset ?? this.avatarAsset,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'className': className,
        'position': position,
        'dateOfBirth': dateOfBirth,
        'username': username,
        'password': password,
        'role': role.name,
        'studentCode': studentCode,
        'email': email,
        'phone': phone,
        'avatarAsset': avatarAsset,
      };

  factory ClubMember.fromJson(Map<String, dynamic> json) => ClubMember(
        id: json['id'] as String,
        fullName: json['fullName'] as String,
        className: json['className'] as String,
        position: json['position'] as String,
        dateOfBirth: json['dateOfBirth'] as String,
        username: json['username'] as String,
        password: json['password'] as String,
        role: json['role'] == 'admin' ? UserRole.admin : UserRole.member,
        studentCode: (json['studentCode'] as String?) ?? '',
        email: (json['email'] as String?) ?? '',
        phone: (json['phone'] as String?) ?? '',
        avatarAsset: json['avatarAsset'] as String?,
      );
}

class ClubEvent {
  final String id;
  final String title;
  final String category;
  final String date; // dd/MM/yyyy
  final String location;
  final String description;
  final String? imageAsset;
  final List<String> galleryAssets;
  final String? facebookUrl;
  final bool isUpcoming;
  final bool requireApproval;
  final int maxParticipants;
  final String participants;

  const ClubEvent({
    required this.id,
    required this.title,
    required this.category,
    required this.date,
    required this.location,
    required this.description,
    this.imageAsset,
    this.galleryAssets = const [],
    this.facebookUrl,
    this.isUpcoming = false,
    this.requireApproval = true,
    this.maxParticipants = 60,
    this.participants = 'Toàn thể thành viên CLB IT HUMG',
  });

  ClubEvent copyWith({
    String? title,
    String? category,
    String? date,
    String? location,
    String? description,
    String? imageAsset,
    List<String>? galleryAssets,
    String? facebookUrl,
    bool? isUpcoming,
    bool? requireApproval,
    int? maxParticipants,
    String? participants,
  }) {
    return ClubEvent(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      date: date ?? this.date,
      location: location ?? this.location,
      description: description ?? this.description,
      imageAsset: imageAsset ?? this.imageAsset,
      galleryAssets: galleryAssets ?? this.galleryAssets,
      facebookUrl: facebookUrl ?? this.facebookUrl,
      isUpcoming: isUpcoming ?? this.isUpcoming,
      requireApproval: requireApproval ?? this.requireApproval,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      participants: participants ?? this.participants,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'date': date,
        'location': location,
        'description': description,
        'imageAsset': imageAsset,
        'galleryAssets': galleryAssets,
        'facebookUrl': facebookUrl,
        'isUpcoming': isUpcoming,
        'requireApproval': requireApproval,
        'maxParticipants': maxParticipants,
        'participants': participants,
      };

  factory ClubEvent.fromJson(Map<String, dynamic> json) => ClubEvent(
        id: json['id'] as String,
        title: json['title'] as String,
        category: (json['category'] as String?) ?? 'Hoạt động CLB',
        date: json['date'] as String,
        location: (json['location'] as String?) ?? 'HUMG',
        description: (json['description'] as String?) ?? '',
        imageAsset: json['imageAsset'] as String?,
        galleryAssets: (json['galleryAssets'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            const [],
        facebookUrl: json['facebookUrl'] as String?,
        isUpcoming: (json['isUpcoming'] as bool?) ?? false,
        requireApproval: (json['requireApproval'] as bool?) ?? true,
        maxParticipants: (json['maxParticipants'] as int?) ?? 60,
        participants: (json['participants'] as String?) ??
            'Toàn thể thành viên CLB IT HUMG',
      );
}

enum RegistrationStatus { pending, approved, rejected }

class EventRegistration {
  final String id;
  final String eventId;
  final String eventTitle;
  final String memberUsername;
  final String memberName;
  final String memberClass;
  final String studentCode;
  final String email;
  final String phone;
  final String note;
  final RegistrationStatus status;
  final bool attended;
  final String createdAt;

  const EventRegistration({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.memberUsername,
    required this.memberName,
    required this.memberClass,
    required this.studentCode,
    required this.email,
    required this.phone,
    this.note = '',
    this.status = RegistrationStatus.pending,
    this.attended = false,
    required this.createdAt,
  });

  EventRegistration copyWith({
    RegistrationStatus? status,
    bool? attended,
  }) {
    return EventRegistration(
      id: id,
      eventId: eventId,
      eventTitle: eventTitle,
      memberUsername: memberUsername,
      memberName: memberName,
      memberClass: memberClass,
      studentCode: studentCode,
      email: email,
      phone: phone,
      note: note,
      status: status ?? this.status,
      attended: attended ?? this.attended,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'eventId': eventId,
        'eventTitle': eventTitle,
        'memberUsername': memberUsername,
        'memberName': memberName,
        'memberClass': memberClass,
        'studentCode': studentCode,
        'email': email,
        'phone': phone,
        'note': note,
        'status': status.name,
        'attended': attended,
        'createdAt': createdAt,
      };

  factory EventRegistration.fromJson(Map<String, dynamic> json) =>
      EventRegistration(
        id: json['id'] as String,
        eventId: json['eventId'] as String,
        eventTitle: json['eventTitle'] as String,
        memberUsername: json['memberUsername'] as String,
        memberName: json['memberName'] as String,
        memberClass: (json['memberClass'] as String?) ?? '',
        studentCode: (json['studentCode'] as String?) ?? '',
        email: (json['email'] as String?) ?? '',
        phone: (json['phone'] as String?) ?? '',
        note: (json['note'] as String?) ?? '',
        status: RegistrationStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => RegistrationStatus.pending,
        ),
        attended: (json['attended'] as bool?) ?? false,
        createdAt: (json['createdAt'] as String?) ?? '',
      );
}

class Announcement {
  final int id;
  final String title;
  final String body;
  final bool isFromApi;
  final String date;
  final String? targetUsername;

  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    this.isFromApi = false,
    this.date = '12/2026',
    this.targetUsername,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'isFromApi': isFromApi,
        'date': date,
        'targetUsername': targetUsername,
      };

  factory Announcement.fromJson(Map<String, dynamic> json) {
    final isApi = (json['isFromApi'] as bool?) ?? (json['userId'] != null);
    final rawTitle = (json['title'] as String? ?? 'Thông báo CLB').trim();
    final rawBody = (json['body'] as String? ?? '').replaceAll('\n', ' ').trim();
    return Announcement(
      id: (json['id'] as int?) ?? 0,
      title: rawTitle.isEmpty
          ? 'Thông báo CLB IT'
          : '${rawTitle[0].toUpperCase()}${rawTitle.substring(1)}',
      body: rawBody,
      isFromApi: isApi,
      date: (json['date'] as String?) ?? '25/12/2026',
      targetUsername: json['targetUsername'] as String?,
    );
  }
}
