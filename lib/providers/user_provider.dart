import 'package:flutter/material.dart';

class UserProvider with ChangeNotifier {
  String _username = '';
  String _gender = '';

  int _streak = 0;
  DateTime? _lastLoginDate;

  String get username => _username;
  String get gender => _gender;
  int get streak => _streak;
  DateTime? get lastLoginDate => _lastLoginDate;

  void login(String username, String gender) {
    _username = username;
    _gender = gender;
    checkAndUpdateStreak(); // 👈 Check streak on login
    notifyListeners();
  }

  void logout() {
    _username = '';
    _gender = '';
    notifyListeners();
  }

  void setGender(String gender) {
    _gender = gender;
    notifyListeners();
  }

  bool get isLoggedIn => _username.isNotEmpty;

  void checkAndUpdateStreak() {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    if (_lastLoginDate == null) {
      _streak = 1;
    } else {
      final lastDate = DateTime(_lastLoginDate!.year, _lastLoginDate!.month, _lastLoginDate!.day);
      final difference = todayDate.difference(lastDate).inDays;

      if (difference == 1) {
        _streak += 1;
      } else if (difference > 1) {
        _streak = 1;
      }
      // If already logged in today (difference == 0), do nothing
    }

    _lastLoginDate = todayDate;
  }
}
