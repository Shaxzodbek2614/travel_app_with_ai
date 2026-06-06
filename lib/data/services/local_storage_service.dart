import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:loyiha/data/models/destination.dart';

class LocalStorageService {
  static late SharedPreferences _prefs;

  static const String _keyThemeMode = 'theme_mode';
  static const String _keyRecentSearches = 'recent_searches';
  static const String _keyCachedDestinations = 'cached_destinations';

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Theme Mode
  static ThemeMode getThemeMode() {
    final modeStr = _prefs.getString(_keyThemeMode);
    switch (modeStr) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  static Future<void> setThemeMode(ThemeMode mode) async {
    String modeStr;
    switch (mode) {
      case ThemeMode.light:
        modeStr = 'light';
        break;
      case ThemeMode.dark:
        modeStr = 'dark';
        break;
      case ThemeMode.system:
        modeStr = 'system';
        break;
    }
    await _prefs.setString(_keyThemeMode, modeStr);
  }

  // Recent Searches
  static List<String> getRecentSearches() {
    return _prefs.getStringList(_keyRecentSearches) ?? [];
  }

  static Future<void> addRecentSearch(String query) async {
    if (query.trim().isEmpty) return;
    final list = getRecentSearches();
    list.removeWhere((item) => item.toLowerCase() == query.trim().toLowerCase());
    list.insert(0, query.trim());
    if (list.length > 10) {
      list.removeLast();
    }
    await _prefs.setStringList(_keyRecentSearches, list);
  }

  static Future<void> clearRecentSearches() async {
    await _prefs.remove(_keyRecentSearches);
  }

  // Cached Destinations
  static List<Destination> getCachedDestinations() {
    final jsonStr = _prefs.getString(_keyCachedDestinations);
    if (jsonStr == null) return [];
    try {
      final decoded = json.decode(jsonStr) as List<dynamic>;
      return decoded
          .map((item) => Destination.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> cacheDestinations(List<Destination> destinations) async {
    try {
      final jsonList = destinations.map((d) => d.toJson()).toList();
      final jsonStr = json.encode(jsonList);
      await _prefs.setString(_keyCachedDestinations, jsonStr);
    } catch (_) {}
  }
}
