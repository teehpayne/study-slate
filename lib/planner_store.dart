import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'assignment.dart';

class PlannerStore extends ChangeNotifier {
  PlannerStore(this._preferences);

  static const _storageKey = 'study_slate.assignments.v1';
  final SharedPreferencesAsync _preferences;
  List<Assignment> _items = const [];
  bool loading = true;
  bool loadFailed = false;
  bool saving = false;

  List<Assignment> get items => _items;

  Future<void> load() async {
    loading = true;
    loadFailed = false;
    notifyListeners();
    try {
      final raw = await _preferences.getString(_storageKey);
      final records = raw == null ? const [] : jsonDecode(raw) as List;
      _items = List.unmodifiable(
        records.map(
          (record) => Assignment.fromJson(record as Map<String, dynamic>),
        ),
      );
    } on Exception catch (error) {
      debugPrint('Study Slate load failed: $error');
      loadFailed = true;
    } on Error catch (error) {
      debugPrint('Study Slate could not read stored assignments: $error');
      loadFailed = true;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> save(Assignment item) {
    final next = [..._items];
    final index = next.indexWhere((entry) => entry.id == item.id);
    if (index == -1) {
      next.add(item);
    } else {
      next[index] = item;
    }
    return _write(next);
  }

  Future<bool> remove(String id) =>
      _write(_items.where((item) => item.id != id).toList());

  Future<bool> _write(List<Assignment> next) async {
    if (saving || loading || loadFailed) return false;
    saving = true;
    notifyListeners();
    try {
      await _preferences.setString(_storageKey, jsonEncode(next));
      _items = List.unmodifiable(next);
      return true;
    } on Exception catch (error) {
      debugPrint('Study Slate save failed: $error');
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
