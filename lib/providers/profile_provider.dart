import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../data/demo_data.dart';
import '../data/local_stores.dart';
import '../models/address.dart';

/// The signed-in shopper: name, contact details, saved addresses and
/// notification preference. Persisted locally.
class ProfileProvider extends ChangeNotifier {
  ProfileProvider({required ProfileStore store, this.seedDemoData = true})
    : _store = store;

  final ProfileStore _store;
  final bool seedDemoData;

  String _name = DemoData.defaultName;
  String _email = DemoData.defaultEmail;
  String _phone = DemoData.defaultPhone;
  bool _notificationsEnabled = true;
  final List<Address> _addresses = [];

  String get name => _name;
  String get email => _email;
  String get phone => _phone;
  bool get notificationsEnabled => _notificationsEnabled;
  List<Address> get addresses => List.unmodifiable(_addresses);
  Address? get defaultAddress => _addresses.isEmpty ? null : _addresses.first;

  Address? addressById(String id) {
    for (final address in _addresses) {
      if (address.id == id) {
        return address;
      }
    }
    return null;
  }

  void load() {
    final document = _store.read();
    if (document != null) {
      _name = document.name;
      _email = document.email;
      _phone = document.phone;
      _notificationsEnabled = document.notificationsEnabled;
      _addresses
        ..clear()
        ..addAll(document.addresses);
    } else if (seedDemoData && !_store.hasSeeded) {
      _addresses.add(DemoData.defaultAddress());
      unawaited(_store.markSeeded());
      unawaited(_persist());
    }
    notifyListeners();
  }

  void updateProfile({String? name, String? email, String? phone}) {
    final trimmedName = name?.trim();
    final trimmedEmail = email?.trim();
    final trimmedPhone = phone?.trim();
    if (trimmedName != null && trimmedName.isNotEmpty) {
      _name = trimmedName;
    }
    if (trimmedEmail != null && trimmedEmail.isNotEmpty) {
      _email = trimmedEmail;
    }
    if (trimmedPhone != null && trimmedPhone.isNotEmpty) {
      _phone = trimmedPhone;
    }
    unawaited(_persist());
    notifyListeners();
  }

  void addAddress(Address address) {
    _addresses.removeWhere((existing) => existing.id == address.id);
    _addresses.insert(0, address);
    unawaited(_persist());
    notifyListeners();
  }

  void removeAddress(String id) {
    final before = _addresses.length;
    _addresses.removeWhere((address) => address.id == id);
    if (_addresses.length != before) {
      unawaited(_persist());
      notifyListeners();
    }
  }

  void setNotificationsEnabled(bool value) {
    if (value == _notificationsEnabled) {
      return;
    }
    _notificationsEnabled = value;
    unawaited(_persist());
    notifyListeners();
  }

  /// Restores the default demo profile (used by "Reset demo data").
  void resetProfile() {
    _name = DemoData.defaultName;
    _email = DemoData.defaultEmail;
    _phone = DemoData.defaultPhone;
    _notificationsEnabled = true;
    _addresses
      ..clear()
      ..add(DemoData.defaultAddress());
    notifyListeners();
  }

  Future<void> _persist() => _store.write(
    ProfileDocument(
      name: _name,
      email: _email,
      phone: _phone,
      notificationsEnabled: _notificationsEnabled,
      addresses: _addresses,
    ),
  );
}
