// ignore_for_file: deprecated_member_use

import 'package:expenses_manager/core/utils/theme/theme.dart';
import 'package:expenses_manager/model/account_model.dart';
import 'package:expenses_manager/view/account.dart';
import 'package:expenses_manager/view/widget/summary_tile.dart';
import 'package:expenses_manager/view_model/account.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AccountSummaryWidget extends StatelessWidget {
  const AccountSummaryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).appColors;

    return Consumer<AccountProvider>(
      builder: (context, provider, _) {
        final accounts = [...provider.accounts]
          ..sort((a, b) {
            if (a.isDefault) return -1;
            if (b.isDefault) return 1;
            return a.name.compareTo(b.name);
          });

        final totalBalance =
            accounts.fold<double>(0, (s, a) => s + a.balance);
        final totalDebt = accounts
            .where((a) => a.balance < 0)
            .fold<double>(0, (s, a) => s + a.balance.abs());

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.borderColor, width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Accounts',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: colors.textColor,
                        ),
                      ),
                      Text(
                        '${accounts.length} active account${accounts.length == 1 ? '' : 's'}',
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.labelColor,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AccountsScreen()),
                    ),
                    child: const Text(
                      'Manage →',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF1D9E75),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Summary row
              Row(
                children: [
                  Expanded(
                    child: SummaryTile(
                      label: 'Total Balance',
                      value: _fmt(totalBalance),
                      valueColor: totalBalance >= 0
                          ? const Color(0xFF0F6E56)
                          : const Color(0xFFE24B4A),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SummaryTile(
                      label: 'Accounts',
                      value: '${accounts.length}',
                      valueColor: colors.textColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SummaryTile(
                      label: 'In Debt',
                      value: totalDebt > 0 ? _fmt(totalDebt) : '—',
                      valueColor: totalDebt > 0
                          ? const Color(0xFFE24B4A)
                          : colors.labelColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Divider(height: 1, color: colors.borderColor),
              const SizedBox(height: 16),

              // Account cards
              if (accounts.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'No accounts yet',
                      style: TextStyle(
                        color: colors.labelColor,
                        fontSize: 14,
                      ),
                    ),
                  ),
                )
              else
                Column(
                  children: accounts
                      .map(
                        (account) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _AccountCard(account: account),
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        );
      },
    );
  }

  static String _fmt(double v) {
    final abs = v.abs();
    final prefix = v < 0 ? '-' : '';
    if (abs >= 100000) return '$prefix₹${(abs / 100000).toStringAsFixed(1)}L';
    if (abs >= 1000) return '$prefix₹${(abs / 1000).toStringAsFixed(1)}K';
    return '$prefix₹${abs.toStringAsFixed(0)}';
  }
}

class _AccountCard extends StatelessWidget {
  final AccountModel account;
  const _AccountCard({required this.account});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).appColors;
    final isPositive = account.balance >= 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: account.isDefault
              ? const Color(0xFF0F6E56)
              : colors.borderColor,
          width: account.isDefault ? 1.5 : 0.8,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: account.type.color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              account.type.icon,
              size: 20,
              color: account.type.color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        account.name,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colors.textColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (account.isDefault)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F6E56).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'Default',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F6E56),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  account.type.label,
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.labelColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${isPositive ? '' : '-'}₹${_fmt(account.balance.abs())}',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isPositive
                  ? const Color(0xFF0F6E56)
                  : const Color(0xFFE24B4A),
            ),
          ),
        ],
      ),
    );
  }

  static String _fmt(double v) {
    if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }
}