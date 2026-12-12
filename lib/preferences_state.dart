import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesState with ChangeNotifier {
  late final Future<void> initialized;
  late SharedPreferences _preferences;
  bool _isAnnotationsEnabled = false;
  double _textScaleFactor = 1;
  bool _isSearchHighlightEnabled = true;
  bool _isExitConfirmationEnabled = false;

  PreferencesState() {
    initialized = _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    _preferences = await SharedPreferences.getInstance();
    _isAnnotationsEnabled = _preferences.getBool(Keys.annotations) ?? false;
    _textScaleFactor = _preferences.getDouble(Keys.textScaleFactor) ?? 1;
    _isSearchHighlightEnabled =
        _preferences.getBool(Keys.searchHighlight) ?? true;
    _isExitConfirmationEnabled =
        _preferences.getBool(Keys.exitConfirmation) ?? false;
    notifyListeners();
  }

  bool get isAnnotationsEnabled => _isAnnotationsEnabled;
  double get textScaleFactor => _textScaleFactor;
  bool get isSearchHighlightEnabled => _isSearchHighlightEnabled;
  bool get isExitConfirmationEnabled => _isExitConfirmationEnabled;

  Future<void> _savePreference(Future<bool> save, String key) async {
    if (!await save) {
      throw StateError('Failed to save preference "$key".');
    }
  }

  Future<void> setIsAnnotationsEnabled(bool isEnabled) async {
    await initialized;
    await _savePreference(
      _preferences.setBool(Keys.annotations, isEnabled),
      Keys.annotations,
    );
    _isAnnotationsEnabled = isEnabled;
    notifyListeners();
  }

  Future<void> setTextScaleFactor(double factor) async {
    if (![1.0, 1.5, 2.0].contains(factor)) {
      throw ArgumentError.value(factor, 'factor', 'Must be 1.0, 1.5, or 2.0');
    }
    await initialized;
    await _savePreference(
      _preferences.setDouble(Keys.textScaleFactor, factor),
      Keys.textScaleFactor,
    );
    _textScaleFactor = factor;
    notifyListeners();
  }

  Future<void> setSearchHighlightEnabled(bool isEnabled) async {
    await initialized;
    await _savePreference(
      _preferences.setBool(Keys.searchHighlight, isEnabled),
      Keys.searchHighlight,
    );
    _isSearchHighlightEnabled = isEnabled;
    notifyListeners();
  }

  Future<void> setExitConfirmationEnabled(bool isEnabled) async {
    await initialized;
    await _savePreference(
      _preferences.setBool(Keys.exitConfirmation, isEnabled),
      Keys.exitConfirmation,
    );
    _isExitConfirmationEnabled = isEnabled;
    notifyListeners();
  }
}

class Keys {
  static const annotations = 'Annotations';
  static const textScaleFactor = 'TextScaleFactor';
  static const searchHighlight = 'SearchHighlight';
  static const exitConfirmation = 'ExitConfirmation';
}
