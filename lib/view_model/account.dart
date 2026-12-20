import 'package:expenses_manager/model/account_model.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AccountProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<AccountModel> _accounts = [];
  bool _loading = false;

  List<AccountModel> get accounts => List.unmodifiable(_accounts);
  bool get loading => _loading;

  CollectionReference<Map<String, dynamic>> get _col {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('User not logged in');
    return _db.collection('users').doc(uid).collection('accounts');
  }

  // Call this once on login
  void listenToAccounts() {
    _loading = true;
    notifyListeners();

    print('listenToAccounts started');

    _col.snapshots().listen((snapshot) {
      print('accounts updated: ${snapshot.docs.length} docs');
      _accounts = snapshot.docs
          .map((doc) => AccountModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();

      // If no accounts exist yet, create default Cash account
      if (_accounts.isEmpty) {
        _createDefaultCashAccount();
      }

      _loading = false;
      notifyListeners();
    });
  }

  Future<void> _createDefaultCashAccount() async {
    final account = AccountModel(
      id: 'default_cash',
      name: 'Cash',
      type: AccountType.cash,
      balance: 0.0,
      isDefault: true,
    );
    await _col.doc(account.id).set(account.toMap());
  }

  AccountModel? get defaultAccount {
    try {
      return _accounts.firstWhere((a) => a.isDefault);
    } catch (_) {
      return _accounts.isNotEmpty ? _accounts.first : null;
    }
  }

  AccountModel? getById(String id) {
    try {
      return _accounts.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addAccount(AccountModel account) async {
    if (account.isDefault) {
      // Remove default from all others
      for (final a in _accounts.where((a) => a.isDefault)) {
        await _col.doc(a.id).update({'isDefault': 0});
      }
    }
    await _col.doc(account.id).set(account.toMap());
  }

  Future<void> updateAccount(AccountModel updated) async {
    if (updated.isDefault) {
      for (final a in _accounts.where(
        (a) => a.isDefault && a.id != updated.id,
      )) {
        await _col.doc(a.id).update({'isDefault': 0});
      }
    }
    await _col.doc(updated.id).update(updated.toMap());
  }

  Future<void> deleteAccount(String id) async {
    final account = getById(id);
    if (account == null || account.isDefault) return;
    await _col.doc(id).delete();
  }

  Future<void> setDefault(String id) async {
    for (final a in _accounts) {
      await _col.doc(a.id).update({'isDefault': a.id == id ? 1 : 0});
    }
  }

  // Call this after adding/editing/deleting a transaction
  Future<void> applyTransaction({
    required String accountId,
    required double amount,
    required bool isDebit,
  }) async {
    final account = getById(accountId);
    if (account == null) {
      print('applyTransaction: account not found for id: $accountId');
      return;
    }

    final newBalance = isDebit
        ? account.balance - amount
        : account.balance + amount;

    print(
      'applyTransaction: ${account.name} ${account.balance} -> $newBalance',
    );
    await _col.doc(accountId).update({'balance': newBalance});
  }
}
