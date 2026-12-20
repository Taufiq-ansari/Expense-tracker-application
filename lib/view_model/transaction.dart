// ignore_for_file: avoid_types_as_parameter_names

import 'package:expenses_manager/model/transaction.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

enum SortBy { dateDesc, dateAsc, amountDesc, amountAsc }

class TransactionProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  //  In-memory cache
  List<TransactionModel> _transactions = [];
  bool _loading = false;
  String? _error;

  DateTime? _startDate;
  DateTime? _endDate;
  TransactionCategory? _selectedCategory;
  SortBy _sortBy = SortBy.dateDesc;
  String _searchQuery = '';

  bool get loading => _loading;
  String? get error => _error;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  TransactionCategory? get selectedCategory => _selectedCategory;
  SortBy get sortBy => _sortBy;
  String get searchQuery => _searchQuery;
  int get currentYear => DateTime.now().year;

  CollectionReference<Map<String, dynamic>> get _col {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('User not logged in');
    return _db.collection('users').doc(uid).collection('transactions');
  }

  void listenToTransactions() {
    _loading = true;
    notifyListeners();

    _col
        .orderBy('date', descending: true)
        .snapshots()
        .listen(
          (snapshot) {
            _transactions = snapshot.docs
                .map((doc) => _fromDoc(doc.id, doc.data()))
                .toList();
            _loading = false;
            _error = null;
            notifyListeners();
          },
          onError: (e) {
            _error = e.toString();
            _loading = false;
            notifyListeners();
          },
        );
  }

  // add transaction

  Future<void> addTransaction(TransactionModel tx) async {
    try {
      await _col.doc(tx.id).set(_toMap(tx));
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // update trasaction

  Future<void> updateTransaction(TransactionModel updated) async {
    try {
      await _col.doc(updated.id).update(_toMap(updated));
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // delete  transaction

  Future<void> deleteTransaction(String id) async {
    try {
      await _col.doc(id).delete();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  //Serialization

  Map<String, dynamic> _toMap(TransactionModel tx) {
    return {
      'title': tx.title,
      'amount': tx.amount,
      'type': tx.type.name,
      'category': tx.category.name,
      'date': Timestamp.fromDate(tx.date),
      // "bankName": tx.bankName,
      'note': tx.note,
      "accountId": tx.accountId,
      "accountName": tx.accountName,
      "toAccountId": tx.toAccountId,
      "toAccountName": tx.toAccountName,
    };
  }

  TransactionModel _fromDoc(String id, Map<String, dynamic> data) {
    return TransactionModel(
      id: id,
      title: data['title'] as String,
      amount: (data['amount'] as num).toDouble(),
      type: TransactionType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => TransactionType.debit,
      ),
      category: TransactionCategory.values.firstWhere(
        (e) => e.name == data['category'],
        orElse: () => TransactionCategory.other,
      ),
      // bankName: data['bankName'] as String?,
      date: (data['date'] as Timestamp).toDate(),
      note: data['note'] as String?,
      accountId: data['accountId'] as String? ?? '', // FIXED
      accountName: data['accountName'] as String? ?? '',
      toAccountId: data['toAccountId'] as String? ?? '',
      toAccountName: data['toAccountName'] as String? ?? '',
    );
  }

  //all transactions
  List<TransactionModel> get allTransactions =>
      List.unmodifiable(_transactions);

  //  filtered + sorted
  List<TransactionModel> get filteredTransactions {
    List<TransactionModel> result = List.from(_transactions);

    if (_startDate != null) {
      result = result
          .where(
            (t) =>
                t.date.isAfter(_startDate!.subtract(const Duration(days: 1))),
          )
          .toList();
    }
    if (_endDate != null) {
      result = result
          .where((t) => t.date.isBefore(_endDate!.add(const Duration(days: 1))))
          .toList();
    }
    if (_selectedCategory != null) {
      result = result.where((t) => t.category == _selectedCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      result = result
          .where(
            (t) => t.title.toLowerCase().contains(_searchQuery.toLowerCase()),
          )
          .toList();
    }

    switch (_sortBy) {
      case SortBy.dateDesc:
        result.sort((a, b) => b.date.compareTo(a.date));
        break;
      case SortBy.dateAsc:
        result.sort((a, b) => a.date.compareTo(b.date));
        break;
      case SortBy.amountDesc:
        result.sort((a, b) => b.amount.compareTo(a.amount));
        break;
      case SortBy.amountAsc:
        result.sort((a, b) => a.amount.compareTo(b.amount));
        break;
    }

    return result;
  }

  //  Stats
  double get totalAllTimeSpending => _transactions
      .where((t) => t.type == TransactionType.debit)
      .fold(0, (sum, t) => sum + t.amount);

  double get totalAllTimeIncome => _transactions
      .where((t) => t.type == TransactionType.credit)
      .fold(0, (sum, t) => sum + t.amount);

  double get thisMonthSpending {
    final now = DateTime.now();
    return _transactions
        .where(
          (t) =>
              t.type == TransactionType.debit &&
              t.date.month == now.month &&
              t.date.year == now.year,
        )
        .fold(0, (sum, t) => sum + t.amount);
  }

  double get thisMonthIncome {
    final now = DateTime.now();
    return _transactions
        .where(
          (t) =>
              t.type == TransactionType.credit &&
              t.date.month == now.month &&
              t.date.year == now.year,
        )
        .fold(0, (sum, t) => sum + t.amount);
  }

  // Yearly stats
  double get thisYearSpending {
    final now = DateTime.now();
    return _transactions
        .where(
          (t) => t.type == TransactionType.debit && t.date.year == now.year,
        )
        .fold(0, (sum, t) => sum + t.amount);
  }

  double get thisYearIncome {
    final now = DateTime.now();
    return _transactions
        .where(
          (t) => t.type == TransactionType.credit && t.date.year == now.year,
        )
        .fold(0, (sum, t) => sum + t.amount);
  }

  // Monthly breakdown for last 6 months — returns list of {month, income, expense}
  List<Map<String, dynamic>> get last6MonthsData {
    final now = DateTime.now();
    return List.generate(6, (i) {
      final month = DateTime(now.year, now.month - 5 + i);
      final income = _transactions
          .where(
            (t) =>
                t.type == TransactionType.credit &&
                t.date.month == month.month &&
                t.date.year == month.year,
          )
          .fold(0.0, (sum, t) => sum + t.amount);
      final expense = _transactions
          .where(
            (t) =>
                t.type == TransactionType.debit &&
                t.date.month == month.month &&
                t.date.year == month.year,
          )
          .fold(0.0, (sum, t) => sum + t.amount);
      return {'month': month, 'income': income, 'expense': expense};
    });
  }

  // All categories breakdown
  List<MapEntry<TransactionCategory, double>> get allCategoriesSpending {
    final Map<TransactionCategory, double> totals = {};
    for (final t in _transactions.where(
      (t) => t.type == TransactionType.debit,
    )) {
      totals[t.category] = (totals[t.category] ?? 0) + t.amount;
    }
    final sorted = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted;
  }

  // Daily average this month
  double get dailyAverageThisMonth {
    final now = DateTime.now();
    final daysElapsed = now.day;
    return daysElapsed == 0 ? 0 : thisMonthSpending / daysElapsed;
  }

  // Biggest expense this month
  TransactionModel? get biggestExpenseThisMonth {
    final now = DateTime.now();
    final monthly = _transactions
        .where(
          (t) =>
              t.type == TransactionType.debit &&
              t.date.month == now.month &&
              t.date.year == now.year,
        )
        .toList();
    if (monthly.isEmpty) return null;
    return monthly.reduce((a, b) => a.amount > b.amount ? a : b);
  }

  // Savings rate this month
  double get savingsRateThisMonth {
    if (thisMonthIncome == 0) return 0;
    final saved = thisMonthIncome - thisMonthSpending;
    return (saved / thisMonthIncome * 100).clamp(0, 100);
  }

  List<MapEntry<TransactionCategory, double>> get top3Categories {
    final Map<TransactionCategory, double> totals = {};
    for (final t in _transactions.where(
      (t) => t.type == TransactionType.debit,
    )) {
      totals[t.category] = (totals[t.category] ?? 0) + t.amount;
    }
    final sorted = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(3).toList();
  }

  List<double> get last7DaysSpending {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      return _transactions
          .where(
            (t) =>
                t.type == TransactionType.debit &&
                t.date.year == day.year &&
                t.date.month == day.month &&
                t.date.day == day.day,
          )
          .fold(0.0, (sum, t) => sum + t.amount);
    });
  }

  List<String> get last7DayLabels {
    final now = DateTime.now();
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i)); // 0-mon, 6-sun
      return days[day.weekday - 1];
    });
  }

  // Filter actions
  void setDateRange(DateTime? start, DateTime? end) {
    _startDate = start;
    _endDate = end;
    notifyListeners();
  }

  void setCategory(TransactionCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSortBy(SortBy sort) {
    _sortBy = sort;
    notifyListeners();
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    _startDate = null;
    _endDate = null;
    _selectedCategory = null;
    _sortBy = SortBy.dateDesc;
    _searchQuery = '';
    notifyListeners();
  }
}
