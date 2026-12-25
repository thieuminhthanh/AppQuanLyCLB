import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class StorageService {
  static const String _keyCurrentUser = 'current_user_username';
  static const String _keyDarkMode = 'is_dark_mode';
  static const String _keyFavoriteEvents = 'favorite_event_ids';
  static const String _keyEvents = 'club_events_json';
  static const String _keyRegistrations = 'club_registrations_json';
  static const String _keyMembers = 'club_members_json';
  static const String _keyLocalAnnouncements = 'club_local_announcements_json';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  // Session
  Future<void> saveCurrentUsername(String username) async {
    final prefs = await _prefs;
    await prefs.setString(_keyCurrentUser, username);
  }

  Future<String?> getCurrentUsername() async {
    final prefs = await _prefs;
    return prefs.getString(_keyCurrentUser);
  }

  Future<void> clearCurrentUser() async {
    final prefs = await _prefs;
    await prefs.remove(_keyCurrentUser);
  }

  // Theme
  Future<void> saveDarkMode(bool isDark) async {
    final prefs = await _prefs;
    await prefs.setBool(_keyDarkMode, isDark);
  }

  Future<bool> getDarkMode() async {
    final prefs = await _prefs;
    return prefs.getBool(_keyDarkMode) ?? false;
  }

  // Favorites
  Future<void> saveFavoriteIds(List<String> ids) async {
    final prefs = await _prefs;
    await prefs.setStringList(_keyFavoriteEvents, ids);
  }

  Future<List<String>> getFavoriteIds() async {
    final prefs = await _prefs;
    return prefs.getStringList(_keyFavoriteEvents) ?? [];
  }

  // Events
  Future<void> saveEvents(List<ClubEvent> events) async {
    final prefs = await _prefs;
    final jsonStr = jsonEncode(events.map((e) => e.toJson()).toList());
    await prefs.setString(_keyEvents, jsonStr);
  }

  Future<List<ClubEvent>?> getEvents() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_keyEvents);
    if (raw == null || raw.isEmpty) return null;
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => ClubEvent.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Registrations
  Future<void> saveRegistrations(List<EventRegistration> regs) async {
    final prefs = await _prefs;
    final jsonStr = jsonEncode(regs.map((e) => e.toJson()).toList());
    await prefs.setString(_keyRegistrations, jsonStr);
  }

  Future<List<EventRegistration>?> getRegistrations() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_keyRegistrations);
    if (raw == null || raw.isEmpty) return null;
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => EventRegistration.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Members
  Future<void> saveMembers(List<ClubMember> members) async {
    final prefs = await _prefs;
    final jsonStr = jsonEncode(members.map((e) => e.toJson()).toList());
    await prefs.setString(_keyMembers, jsonStr);
  }

  Future<List<ClubMember>?> getMembers() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_keyMembers);
    if (raw == null || raw.isEmpty) return null;
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => ClubMember.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Local Announcements
  Future<void> saveLocalAnnouncements(List<Announcement> items) async {
    final prefs = await _prefs;
    final jsonStr = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_keyLocalAnnouncements, jsonStr);
  }

  Future<List<Announcement>?> getLocalAnnouncements() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_keyLocalAnnouncements);
    if (raw == null || raw.isEmpty) return null;
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Announcement.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
