import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../core/constants/seed_data.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

class ClubProvider extends ChangeNotifier {
  ClubProvider(this._api, this._storage, this._notifications);

  final ApiService _api;
  final StorageService _storage;
  final NotificationService _notifications;

  List<ClubEvent> _events = List.of(SeedData.events);
  List<EventRegistration> _registrations =
      List.of(SeedData.initialRegistrations);
  List<String> _favoriteEventIds = [];
  List<Announcement> _localAnnouncements =
      List.of(SeedData.fallbackAnnouncements);
  List<Announcement> _apiAnnouncements = [];

  bool _isLoadingAnnouncements = false;
  String? _apiError;
  bool _hasLoadedApi = false;

  List<ClubEvent> get events => List.unmodifiable(_events);
  List<ClubEvent> get upcomingEvents =>
      _events.where((e) => e.isUpcoming).toList();
  List<EventRegistration> get registrations =>
      List.unmodifiable(_registrations);
  List<String> get favoriteEventIds => List.unmodifiable(_favoriteEventIds);
  List<Announcement> get announcements =>
      List.unmodifiable([..._localAnnouncements, ..._apiAnnouncements]);
  bool get isLoadingAnnouncements => _isLoadingAnnouncements;
  String? get apiError => _apiError;
  bool get hasLoadedApi => _hasLoadedApi;

  int get pendingRegistrationsCount => _registrations
      .where((r) => r.status == RegistrationStatus.pending)
      .length;

  int get approvedRegistrationsCount => _registrations
      .where((r) => r.status == RegistrationStatus.approved)
      .length;

  int get attendedCount => _registrations.where((r) => r.attended).length;

  String get _today => DateFormat('dd/MM/yyyy').format(DateTime.now());

  Future<void> loadLocal() async {
    final savedEvents = await _storage.getEvents();
    if (savedEvents != null && savedEvents.isNotEmpty) {
      _events = savedEvents;
    }

    final savedRegs = await _storage.getRegistrations();
    if (savedRegs != null && savedRegs.isNotEmpty) {
      _registrations = savedRegs;
    }

    final savedAnnouncements = await _storage.getLocalAnnouncements();
    if (savedAnnouncements != null && savedAnnouncements.isNotEmpty) {
      _localAnnouncements = savedAnnouncements;
    }

    _favoriteEventIds = await _storage.getFavoriteIds();
    notifyListeners();
  }

  Future<void> fetchAnnouncements() async {
    _isLoadingAnnouncements = true;
    _apiError = null;
    notifyListeners();

    try {
      _apiAnnouncements = await _api.fetchAnnouncements();
      _hasLoadedApi = true;
    } catch (e) {
      _apiError = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingAnnouncements = false;
      notifyListeners();
    }
  }

  Future<void> _pushNotification({
    required String title,
    required String body,
    String? targetUsername,
  }) async {
    final item = Announcement(
      id: DateTime.now().millisecondsSinceEpoch,
      title: title.trim(),
      body: body.trim(),
      isFromApi: false,
      date: _today,
      targetUsername: targetUsername,
    );
    _localAnnouncements.insert(0, item);
    await _storage.saveLocalAnnouncements(_localAnnouncements);
    await _notifications.show(title: item.title, body: item.body);
  }

  // Favorites
  bool isFavorite(String eventId) => _favoriteEventIds.contains(eventId);

  List<ClubEvent> get favoriteEvents =>
      _events.where((e) => _favoriteEventIds.contains(e.id)).toList();

  Future<void> toggleFavorite(String eventId) async {
    if (_favoriteEventIds.contains(eventId)) {
      _favoriteEventIds.remove(eventId);
    } else {
      _favoriteEventIds.add(eventId);
    }
    await _storage.saveFavoriteIds(_favoriteEventIds);
    notifyListeners();
  }

  // Events CRUD (BCN)
  Future<void> addEvent(ClubEvent event) async {
    _events.insert(0, event);
    await _storage.saveEvents(_events);
    await _pushNotification(
      title: 'Hoạt động mới từ BCN',
      body: '${event.title} • ${event.date} tại ${event.location}',
    );
    notifyListeners();
  }

  Future<void> updateEvent(ClubEvent updated) async {
    final index = _events.indexWhere((e) => e.id == updated.id);
    if (index != -1) {
      _events[index] = updated;
      await _storage.saveEvents(_events);
      await _pushNotification(
        title: 'Cập nhật hoạt động',
        body: '${updated.title} • ${updated.date} tại ${updated.location}',
      );
      notifyListeners();
    }
  }

  Future<void> deleteEvent(String eventId) async {
    final matched = _events.where((e) => e.id == eventId);
    final deletedTitle = matched.isNotEmpty ? matched.first.title : 'Sự kiện';
    _events.removeWhere((e) => e.id == eventId);
    _favoriteEventIds.remove(eventId);
    _registrations.removeWhere((r) => r.eventId == eventId);
    await Future.wait([
      _storage.saveEvents(_events),
      _storage.saveFavoriteIds(_favoriteEventIds),
      _storage.saveRegistrations(_registrations),
    ]);
    await _pushNotification(
      title: 'Hoạt động đã bị hủy',
      body: 'Ban chủ nhiệm đã gỡ hoạt động: $deletedTitle',
    );
    notifyListeners();
  }

  // Registrations
  bool hasRegistered(String eventId, String username) {
    return _registrations.any(
      (r) =>
          r.eventId == eventId &&
          r.memberUsername == username &&
          r.status != RegistrationStatus.rejected,
    );
  }

  List<EventRegistration> registrationsForUser(String username) {
    return _registrations.where((r) => r.memberUsername == username).toList();
  }

  Future<void> submitRegistration(EventRegistration registration) async {
    _registrations.insert(0, registration);
    await _storage.saveRegistrations(_registrations);
    await _pushNotification(
      title: 'Đơn đăng ký mới',
      body:
          '${registration.memberName} vừa đăng ký: ${registration.eventTitle}',
    );
    notifyListeners();
  }

  Future<void> updateRegistrationStatus(
    String regId,
    RegistrationStatus status,
  ) async {
    final index = _registrations.indexWhere((r) => r.id == regId);
    if (index != -1) {
      _registrations[index] = _registrations[index].copyWith(status: status);
      await _storage.saveRegistrations(_registrations);
      notifyListeners();
    }
  }

  Future<void> approveAndAttend(String regId, bool attended) async {
    final index = _registrations.indexWhere((r) => r.id == regId);
    if (index != -1) {
      final reg = _registrations[index];
      _registrations[index] = reg.copyWith(
        status: attended
            ? RegistrationStatus.approved
            : RegistrationStatus.rejected,
        attended: attended,
      );
      await _storage.saveRegistrations(_registrations);
      await _pushNotification(
        title: attended
            ? 'Đã duyệt & điểm danh có mặt'
            : 'Cập nhật trạng thái vắng mặt',
        body: attended
            ? '${reg.memberName} đã được duyệt tham gia ${reg.eventTitle}'
            : '${reg.memberName} được ghi nhận vắng / từ chối ở ${reg.eventTitle}',
        targetUsername: reg.memberUsername,
      );
      notifyListeners();
    }
  }

  List<EventRegistration> registrationsForEvent(String eventId) {
    return _registrations.where((r) => r.eventId == eventId).toList();
  }

  Future<void> toggleAttendance(String regId, bool attended) async {
    final index = _registrations.indexWhere((r) => r.id == regId);
    if (index != -1) {
      _registrations[index] = _registrations[index].copyWith(attended: attended);
      await _storage.saveRegistrations(_registrations);
      notifyListeners();
    }
  }

  Future<void> cancelRegistration(String regId) async {
    _registrations.removeWhere((r) => r.id == regId);
    await _storage.saveRegistrations(_registrations);
    notifyListeners();
  }

  // Announcements (local add by BCN)
  Future<void> addLocalAnnouncement({
    required String title,
    required String body,
    String? date,
  }) async {
    final item = Announcement(
      id: DateTime.now().millisecondsSinceEpoch,
      title: title.trim(),
      body: body.trim(),
      isFromApi: false,
      date: date ?? _today,
    );
    _localAnnouncements.insert(0, item);
    await _storage.saveLocalAnnouncements(_localAnnouncements);
    await _notifications.show(title: item.title, body: item.body);
    notifyListeners();
  }

  Future<void> deleteAnnouncement(Announcement item) async {
    if (item.isFromApi) {
      _apiAnnouncements.removeWhere((a) => a.id == item.id);
    } else {
      _localAnnouncements.removeWhere((a) => a.id == item.id);
      await _storage.saveLocalAnnouncements(_localAnnouncements);
    }
    notifyListeners();
  }

  // Reset seed data helper
  Future<void> resetAllDemoData() async {
    _events = List.of(SeedData.events);
    _registrations = List.of(SeedData.initialRegistrations);
    _localAnnouncements = List.of(SeedData.fallbackAnnouncements);
    _favoriteEventIds = [];
    await Future.wait([
      _storage.saveEvents(_events),
      _storage.saveRegistrations(_registrations),
      _storage.saveLocalAnnouncements(_localAnnouncements),
      _storage.saveFavoriteIds(_favoriteEventIds),
    ]);
    notifyListeners();
  }
}
