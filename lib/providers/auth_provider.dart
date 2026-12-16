import 'package:flutter/foundation.dart';
import '../models/address.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

/// Manages demo customer authentication state (`currentUser == null` means guest)
/// and customer saved addresses.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  AuthProvider({AuthService? authService})
      : _authService = authService ?? AuthService();

  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Address> get addresses => _currentUser?.addresses ?? const [];

  Address? get defaultAddress {
    final list = addresses;
    if (list.isEmpty) return null;
    for (final addr in list) {
      if (addr.isDefault) return addr;
    }
    return list.first;
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> restoreSession() async {
    try {
      _currentUser = await _authService.restoreSession();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Could not restore demo session: $e';
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _authService.login(email, password);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _authService.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.logout();
      _currentUser = null;
    } catch (e) {
      _errorMessage = 'Logout failed: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addAddress(Address address) async {
    final user = _currentUser;
    if (user == null) return;

    final shouldBeDefault = address.isDefault || user.addresses.isEmpty;
    final updatedList = user.addresses
        .map((a) => shouldBeDefault ? a.copyWith(isDefault: false) : a)
        .toList()
      ..add(address.copyWith(isDefault: shouldBeDefault));

    _currentUser = user.copyWith(addresses: updatedList);
    notifyListeners();
    await _authService.saveUpdatedUser(_currentUser!);
  }

  Future<void> updateAddress(Address updated) async {
    final user = _currentUser;
    if (user == null) return;

    final updatedList = user.addresses.map((a) {
      if (a.id == updated.id) return updated;
      return updated.isDefault ? a.copyWith(isDefault: false) : a;
    }).toList();

    _currentUser = user.copyWith(addresses: updatedList);
    notifyListeners();
    await _authService.saveUpdatedUser(_currentUser!);
  }

  Future<void> setDefaultAddress(String addressId) async {
    final user = _currentUser;
    if (user == null) return;

    final updatedList = user.addresses
        .map((a) => a.copyWith(isDefault: a.id == addressId))
        .toList();

    _currentUser = user.copyWith(addresses: updatedList);
    notifyListeners();
    await _authService.saveUpdatedUser(_currentUser!);
  }

  Future<void> removeAddress(String addressId) async {
    final user = _currentUser;
    if (user == null) return;

    final remaining =
        user.addresses.where((a) => a.id != addressId).toList();
    if (remaining.isNotEmpty && !remaining.any((a) => a.isDefault)) {
      remaining[0] = remaining[0].copyWith(isDefault: true);
    }

    _currentUser = user.copyWith(addresses: remaining);
    notifyListeners();
    await _authService.saveUpdatedUser(_currentUser!);
  }
}
