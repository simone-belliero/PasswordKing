import 'package:flutter/material.dart';
import '../models/account.dart';
import '../services/storage_service.dart';

class AccountProvider with ChangeNotifier {
  final StorageService _storage = StorageService();
  List<Account> _accounts = [];
  List<Account> _filteredAccounts = [];

  List<Account> get accounts => _filteredAccounts;

  Future<void> loadAccounts() async {
    _accounts = await _storage.loadAccounts();
    _filteredAccounts = List.from(_accounts);
    _sortAccounts();
    notifyListeners();
  }

  void _sortAccounts() {
    _accounts.sort((a, b) => a.description.toLowerCase().compareTo(b.description.toLowerCase()));
    _filteredAccounts = List.from(_accounts);
  }

  Future<void> addAccount(Account account) async {
    _accounts.add(account);
    _sortAccounts();
    await _storage.saveAccounts(_accounts);
    notifyListeners();
  }

  Future<void> updateAccount(Account updated) async {
    final index = _accounts.indexWhere((a) => a.id == updated.id);
    if (index != -1) {
      _accounts[index] = updated;
      _sortAccounts();
      await _storage.saveAccounts(_accounts);
      notifyListeners();
    }
  }

  Future<void> deleteAccount(String id) async {
    _accounts.removeWhere((a) => a.id == id);
    _sortAccounts();
    await _storage.saveAccounts(_accounts);
    notifyListeners();
  }

  void search(String query) {
    if (query.isEmpty) {
      _filteredAccounts = List.from(_accounts);
    } else {
      final q = query.toLowerCase();
      _filteredAccounts = _accounts.where((account) {
        return account.description.toLowerCase().contains(q) ||
               account.login.toLowerCase().contains(q) ||
               account.password.toLowerCase().contains(q) ||
               account.notes.toLowerCase().contains(q);
      }).toList();
    }
    notifyListeners();
  }
}