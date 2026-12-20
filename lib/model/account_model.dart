import 'package:flutter/material.dart';

enum AccountType { cash, bank, creditCard, wallet, savings }

extension AccountTypeExtension on AccountType {
  String get label {
    switch (this) {
      case AccountType.cash:
        return 'Cash';
      case AccountType.bank:
        return 'Bank';
      case AccountType.creditCard:
        return 'Credit Card';
      case AccountType.wallet:
        return 'Wallet';
      case AccountType.savings:
        return 'Savings';
    }
  }

  IconData get icon {
    switch (this) {
      case AccountType.cash:
        return Icons.wallet_rounded;
      case AccountType.bank:
        return Icons.account_balance_rounded;
      case AccountType.creditCard:
        return Icons.credit_card_rounded;
      case AccountType.wallet:
        return Icons.account_balance_wallet_rounded;
      case AccountType.savings:
        return Icons.savings_rounded;
    }
  }

  Color get color {
    switch (this) {
      case AccountType.cash:
        return const Color(0xFF0F6E56);
      case AccountType.bank:
        return const Color(0xFF1565C0);
      case AccountType.creditCard:
        return const Color(0xFFE24B4A);
      case AccountType.wallet:
        return const Color(0xFF6A1B9A);
      case AccountType.savings:
        return const Color(0xFFE65100);
    }
  }
}

class AccountModel {
  final String id;
  final String name; // account name
  final AccountType type;
  final double balance;
  final bool isDefault;

  const AccountModel({
    required this.id,
    required this.name,
    required this.type,
    this.balance = 0.0,
    this.isDefault = false,
  });

  AccountModel copyWith({
    String? id,
    String? name,
    AccountType? type,
    double? balance,
    bool? isDefault,
  }) {
    return AccountModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.index,
      'balance': balance,
      'isDefault': isDefault ? 1 : 0,
    };
  }

  factory AccountModel.fromMap(Map<String, dynamic> map) {
    return AccountModel(
      id: map['id'] as String,
      name: map['name'] as String,
      type: AccountType.values[map['type'] as int],
      balance: (map['balance'] as num).toDouble(),
      isDefault: (map['isDefault'] as int) == 1,
    );
  }
}
