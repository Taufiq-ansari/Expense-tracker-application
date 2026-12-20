import 'package:flutter/material.dart';

// enum PaymentType { cash, upi, creditCard, debitCard, netBanking, bank }

// extension PaymentTypeExtension on PaymentType {
//   String get label {
//     switch (this) {
//       case PaymentType.cash:
//         return 'Cash';
//       case PaymentType.upi:
//         return 'UPI';
//       case PaymentType.creditCard:
//         return 'Credit Card';
//       case PaymentType.debitCard:
//         return 'Debit Card';
//       case PaymentType.netBanking:
//         return 'Net Banking';
//     }
//   }

//   String get icon {
//     switch (this) {
//       case PaymentType.cash:
//         return '💵';
//       case PaymentType.upi:
//         return '📱';
//       case PaymentType.creditCard:
//         return '💳';
//       case PaymentType.debitCard:
//         return '🏧';
//       case PaymentType.netBanking:
//         return '🏦';
//     }
//   }

//   bool get isBank => this != PaymentType.cash;
// }

enum TransactionType { credit, debit, transfer }

enum TransactionCategory {
  food,
  transport,
  shopping,
  entertainment,
  health,
  utilities,
  salary,
  other,
}

extension CategoryExtension on TransactionCategory {
  String get label {
    switch (this) {
      case TransactionCategory.food:
        return 'Food';
      case TransactionCategory.transport:
        return 'Transport';
      case TransactionCategory.shopping:
        return 'Shopping';
      case TransactionCategory.entertainment:
        return 'Entertainment';
      case TransactionCategory.health:
        return 'Health';
      case TransactionCategory.utilities:
        return 'Utilities';
      case TransactionCategory.salary:
        return 'Salary';
      case TransactionCategory.other:
        return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case TransactionCategory.food:
        return Icons.restaurant_rounded;
      case TransactionCategory.transport:
        return Icons.directions_car_rounded;
      case TransactionCategory.shopping:
        return Icons.shopping_bag_rounded;
      case TransactionCategory.entertainment:
        return Icons.movie_rounded;
      case TransactionCategory.health:
        return Icons.favorite_rounded;
      case TransactionCategory.utilities:
        return Icons.bolt_rounded;
      case TransactionCategory.salary:
        return Icons.account_balance_wallet_rounded;
      case TransactionCategory.other:
        return Icons.category_rounded;
    }
  }

  Color get color {
    switch (this) {
      case TransactionCategory.food:
        return const Color(0xFFFF6B6B);
      case TransactionCategory.transport:
        return const Color(0xFF4ECDC4);
      case TransactionCategory.shopping:
        return const Color(0xFFFFBE0B);
      case TransactionCategory.entertainment:
        return const Color(0xFF845EC2);
      case TransactionCategory.health:
        return const Color(0xFFFF9671);
      case TransactionCategory.utilities:
        return const Color(0xFF0081CF);
      case TransactionCategory.salary:
        return const Color(0xFF1D9E75);
      case TransactionCategory.other:
        return const Color(0xFF8D99AE);
    }
  }
}

class TransactionModel {
  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final TransactionCategory category;
  final String accountId;
  final String toAccountId;
  final String accountName;
  final String toAccountName;
  // final String? bankName;
  final DateTime date;
  final String? note;

  TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.accountId,
    required this.toAccountId,
    this.accountName = 'Cash',
    this.toAccountName = '',
    required this.date,
    // this.bankName,
    this.note,
  });

  TransactionModel copyWith({
    String? id,
    String? title,
    double? amount,
    TransactionType? type,
    TransactionCategory? category,
    // PaymentType? payments,
    DateTime? date,
    // String? bankName,
    String? note,
    String? accountId,
    String? toAccountId,
    String? accountName,
    String? toAccountName,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      // paymentType: payments ?? paymentType,
      date: date ?? this.date,
      // bankName: bankName ?? this.bankName,
      note: note ?? this.note,
      accountId: accountId ?? this.accountId,
      toAccountId: toAccountId ?? this.toAccountId,
      accountName: accountName ?? this.accountName,
      toAccountName: toAccountName ?? this.toAccountName,
    );
  }
}
