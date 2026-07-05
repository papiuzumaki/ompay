import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  String _name = '';
  String _phone = '';
  bool _authenticated = false;

  bool get isLoading => _isLoading;
  bool get authenticated => _authenticated;
  String get name => _name;
  String get phone => _phone;
  String get firstName => _name.split(' ').first;

  Future<bool> login(String phone) async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 1200));
    if (phone.length >= 9) {
      _phone = phone;
      _name = 'Pape Oumar';
      _authenticated = true;
      _isLoading = false;
      notifyListeners();
      return true;
    }
    _isLoading = false;
    notifyListeners();
    return false;
  }

  void logout() {
    _authenticated = false;
    _name = '';
    _phone = '';
    notifyListeners();
  }
}
