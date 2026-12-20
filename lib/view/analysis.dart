// ignore_for_file: deprecated_member_use

import 'package:expenses_manager/core/utils/theme/theme.dart';
import 'package:expenses_manager/model/transaction.dart';
import 'package:expenses_manager/view_model/transaction.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AnalysisScreen extends StatefulWidget {
  final bool showBackButton;
  const AnalysisScreen({super.key, this.showBackButton = false});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  int _selectedPeriod = 0; // 0=overall, 1=monthly, 2=yearly

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final colors = Theme.of(context).appColors;

    double expense;
    double income;
    double balance;

    switch (_selectedPeriod) {
      case 1:
        expense = provider.thisMonthSpending;
        income = provider.thisMonthIncome;
        break;
      case 2:
        expense = provider.thisYearSpending;
        income = provider.thisYearIncome;
        break;
      default:
        expense = provider.totalAllTimeSpending;
        income = provider.totalAllTimeIncome;
    }
    balance = income - expense;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: widget.showBackButton
            ? IconButton(
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18,
                  color: colors.textColor,
                ),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: Text(
          'Analysis',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: colors.textColor,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Period selector
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: colors.cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.borderColor, width: 0.8),
            ),
            child: Row(
              children: [
                _PeriodTab(
                  label: 'Overall',
                  selected: _selectedPeriod == 0,
                  onTap: () => setState(() => _selectedPeriod = 0),
                ),
                _PeriodTab(
                  label: 'Monthly',
                  selected: _selectedPeriod == 1,
                  onTap: () => setState(() => _selectedPeriod = 1),
                ),
                _PeriodTab(
                  label: 'Yearly',
                  selected: _selectedPeriod == 2,
                  onTap: () => setState(() => _selectedPeriod = 2),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (_selectedPeriod == 2) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.2),
                  width: 0.8,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Showing data for ${provider.currentYear}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
          ],

          // Expense / Income / Balance row
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'Expense',
                  value: expense,
                  color: AppColors.red,
                  icon: Icons.arrow_upward_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  label: 'Income',
                  value: income,
                  color: AppColors.primary,
                  icon: Icons.arrow_downward_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  label: 'Balance',
                  value: balance,
                  color: balance >= 0 ? AppColors.primary : AppColors.red,
                  icon: Icons.account_balance_wallet_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Daily insights
          _SectionTitle(title: 'Daily Insights'),
          const SizedBox(height: 12),

          _InsightCard(
            icon: Icons.today_rounded,
            iconColor: const Color(0xFF1565C0),
            iconBg: const Color(0xFFE6F1FB),
            title: 'Daily average spend',
            subtitle: 'Based on this month so far',
            value: '₹${_fmt(provider.dailyAverageThisMonth)}',
            valueColor: AppColors.red,
          ),
          const SizedBox(height: 10),

          _InsightCard(
            icon: Icons.savings_rounded,
            iconColor: AppColors.primary,
            iconBg: const Color(0xFFE1F5EE),
            title: 'Savings rate',
            subtitle: 'Of income saved this month',
            value: '${provider.savingsRateThisMonth.toStringAsFixed(1)}%',
            valueColor: AppColors.primary,
          ),
          const SizedBox(height: 10),

          if (provider.biggestExpenseThisMonth != null) ...[
            _InsightCard(
              icon: Icons.trending_up_rounded,
              iconColor: AppColors.red,
              iconBg: const Color(0xFFFFEEEE),
              title: 'Biggest expense this month',
              subtitle: provider.biggestExpenseThisMonth!.title,
              value: '₹${_fmt(provider.biggestExpenseThisMonth!.amount)}',
              valueColor: AppColors.red,
            ),
            const SizedBox(height: 10),
          ],

          if (provider.top3Categories.isNotEmpty) ...[
            _InsightCard(
              icon: provider.top3Categories.first.key.icon,
              iconColor: provider.top3Categories.first.key.color,
              iconBg: provider.top3Categories.first.key.color.withOpacity(0.1),
              title: 'Top spending category',
              subtitle: provider.top3Categories.first.key.label,
              value: '₹${_fmt(provider.top3Categories.first.value)}',
              valueColor: provider.top3Categories.first.key.color,
            ),
            const SizedBox(height: 10),
          ],

          // Category breakdown
          const SizedBox(height: 10),
          _SectionTitle(title: 'Spending by Category'),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: colors.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.borderColor, width: 0.8),
            ),
            child: provider.allCategoriesSpending.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        'No spending data yet.',
                        style: TextStyle(color: colors.labelColor),
                      ),
                    ),
                  )
                : Column(
                    children: provider.allCategoriesSpending.asMap().entries.map((
                      entry,
                    ) {
                      final i = entry.key;
                      final e = entry.value;
                      final isLast =
                          i == provider.allCategoriesSpending.length - 1;
                      final pct = provider.totalAllTimeSpending == 0
                          ? 0.0
                          : e.value / provider.totalAllTimeSpending;
                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: e.key.color.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    e.key.icon,
                                    size: 18,
                                    color: e.key.color,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            e.key.label,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: colors.textColor,
                                            ),
                                          ),
                                          Text(
                                            '₹${_fmt(e.value)}',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: e.key.color,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: pct,
                                          minHeight: 5,
                                          backgroundColor: colors.pageBg,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                e.key.color,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${(pct * 100).toStringAsFixed(1)}% of total',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: colors.labelColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!isLast)
                            Divider(
                              height: 1,
                              color: Theme.of(context).dividerColor,
                              indent: 16,
                              endIndent: 16,
                            ),
                        ],
                      );
                    }).toList(),
                  ),
          ),
          const SizedBox(height: 100),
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

class _PeriodTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PeriodTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).appColors;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : colors.labelColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final IconData icon;

  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  static String _fmt(double v) {
    final abs = v.abs();
    final prefix = v < 0 ? '-' : '';
    if (abs >= 100000) return '$prefix₹${(abs / 100000).toStringAsFixed(1)}L';
    if (abs >= 1000) return '$prefix₹${(abs / 1000).toStringAsFixed(1)}K';
    return '$prefix₹${abs.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).appColors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.borderColor, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: colors.labelColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _fmt(value),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final String value;
  final Color valueColor;

  const _InsightCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).appColors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.borderColor, width: 0.8),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colors.textColor,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: colors.labelColor),
                ),
              ],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).appColors.textColor,
        letterSpacing: -0.3,
      ),
    );
  }
}
