import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/profile_model.dart';

class ProfileStorage {
  static const _keyProfiles = 'profiles';
  static const _keySelectedId = 'selected_profile_id';

  Future<List<ProfileModel>> getProfiles() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_keyProfiles);
    if (json == null) {
      final defaults = _defaultProfiles();
      await saveProfiles(defaults);
      return defaults;
    }
    final list = jsonDecode(json) as List<dynamic>;
    return list
        .map((e) => ProfileModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  List<ProfileModel> _defaultProfiles() {
    return [
      const ProfileModel(id: 'user1', name: 'User', isKid: false),
      const ProfileModel(id: 'kids1', name: 'Kids', isKid: true),
    ];
  }

  Future<void> saveProfiles(List<ProfileModel> profiles) async {
    final prefs = await SharedPreferences.getInstance();
    final list = profiles.map((p) => p.toJson()).toList();
    await prefs.setString(_keyProfiles, jsonEncode(list));
  }

  Future<String?> getSelectedProfileId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keySelectedId);
  }

  Future<void> setSelectedProfileId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySelectedId, id);
  }

  Future<void> addProfile(ProfileModel profile) async {
    final profiles = await getProfiles();
    if (profiles.any((p) => p.id == profile.id)) return;
    profiles.add(profile);
    await saveProfiles(profiles);
  }

  Future<void> updateProfile(ProfileModel profile) async {
    final profiles = await getProfiles();
    final i = profiles.indexWhere((p) => p.id == profile.id);
    if (i >= 0) {
      profiles[i] = profile;
      await saveProfiles(profiles);
    }
  }

  Future<void> deleteProfile(String id) async {
    final profiles = await getProfiles();
    profiles.removeWhere((p) => p.id == id);
    await saveProfiles(profiles);
    final current = await getSelectedProfileId();
    if (current == id) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keySelectedId);
    }
  }
}
