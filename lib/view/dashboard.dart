// ignore_for_file: use_build_context_synchronously

import 'package:expenses_manager/common/text_btn.dart';
import 'package:expenses_manager/core/constant/app_text.dart';
import 'package:expenses_manager/core/utils/theme/theme.dart';
import 'package:expenses_manager/view/account.dart';
import 'package:expenses_manager/view/add_transaction.dart';
import 'package:expenses_manager/view/analysis.dart';
import 'package:expenses_manager/view/setting/setting.dart';
import 'package:expenses_manager/view/transaction.dart';
import 'package:expenses_manager/view/widget/account_summary.dart';
import 'package:expenses_manager/view/widget/bar_chart.dart';
import 'package:expenses_manager/view/widget/stat_card.dart';
import 'package:expenses_manager/view/widget/top_category.dart';
import 'package:expenses_manager/view/widget/transaction_tile.dart';
import 'package:expenses_manager/view_model/transaction.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    _HomeTab(),
    TransactionsScreen(),
    AccountsScreen(),
    AnalysisScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).appColors;

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      floatingActionButton: FloatingActionButton(
        heroTag: 'dashboard_fab',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
        ),
        elevation: 2,
        child: const Icon(Icons.add_rounded, size: 26),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: colors.cardBg,
        elevation: 8,
        notchMargin: 8,
        shape: const CircularNotchedRectangle(),
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _NavItem(
                      icon: Icons.dashboard_rounded,
                      index: 0,
                      currentIndex: _currentIndex,
                      onTap: (i) => setState(() => _currentIndex = i),
                    ),
                    _NavItem(
                      icon: Icons.receipt_long_rounded,
                      index: 1,
                      currentIndex: _currentIndex,
                      onTap: (i) => setState(() => _currentIndex = i),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 56),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _NavItem(
                      icon: Icons.account_balance_wallet_rounded,
                      index: 2,
                      currentIndex: _currentIndex,
                      onTap: (i) => setState(() => _currentIndex = i),
                    ),
                    _NavItem(
                      icon: Icons.bar_chart_rounded,
                      index: 3,
                      currentIndex: _currentIndex,
                      onTap: (i) => setState(() => _currentIndex = i),
                    ),
                    _NavItem(
                      icon: Icons.settings_rounded,
                      index: 4,
                      currentIndex: _currentIndex,
                      onTap: (i) => setState(() => _currentIndex = i),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Nav Item ────────────────────────────────────────────────────────────────
class _NavItem extends StatelessWidget {
  final IconData icon;
  final int index;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _NavItem({
    required this.icon,
    required this.index,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = currentIndex == index;
    return IconButton(
      icon: Icon(icon),
      color: isSelected
          ? AppColors.primary
          : Theme.of(context).appColors.labelColor,
      onPressed: () => onTap(index),
    );
  }
}

// ─── Home Tab ────────────────────────────────────────────────────────────────
class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final colors = Theme.of(context).appColors;

    if (provider.loading && provider.allTransactions.isEmpty) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primaryLight),
        ),
      );
    }

    if (provider.error != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.cloud_off_rounded,
                  size: 48,
                  color: colors.borderColor,
                ),
                const SizedBox(height: 12),
                Text(
                  'Failed to load: ${provider.error}',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.labelColor, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final now = DateTime.now();
    const monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final recent = List.from(provider.allTransactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    final recentFive = recent.take(5).toList();
    final username = FirebaseAuth.instance.currentUser?.displayName;
    final displayName =
        username?.trim().characters.take(2).toUpperCase() ?? '?';

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.primary,
                    radius: 20,
                    child: Text(
                      displayName.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppString.appDashboardText,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                          color: colors.textColor,
                        ),
                      ),
                      Text(
                        '${monthNames[now.month - 1]} ${now.year}',
                        style: TextStyle(
                          fontSize: 13,
                          color: colors.labelColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) {
                          final dColors = Theme.of(context).appColors;
                          return AlertDialog(
                            backgroundColor: dColors.pageBg,
                            title: Text(
                              'Sign out',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: dColors.textColor,
                              ),
                            ),
                            content: Text(
                              'Are you sure you want to logout?',
                              style: TextStyle(color: dColors.textColor),
                            ),
                            actions: [
                              CommonTextButton(
                                title: 'Cancel',
                                onPressed: () => Navigator.pop(context),
                              ),
                              CommonTextButton(
                                title: 'Ok',
                                textColor: AppColors.red,
                                onPressed: () async {
                                  await FirebaseAuth.instance.signOut();
                                  if (context.mounted) Navigator.pop(context);
                                },
                              ),
                            ],
                          );
                        },
                      );
                    },
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.logout,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Stats
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                children: [
                  _AllTimeCard(
                    income: provider.totalAllTimeIncome,
                    spending: provider.totalAllTimeSpending,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          label: 'This Month\nSpent',
                          amount: provider.thisMonthSpending,
                          icon: Icons.arrow_upward_rounded,
                          iconBg: const Color(0xFFFFEEEE),
                          iconColor: AppColors.red,
                          amountColor: AppColors.red,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          label: 'This Month\nIncome',
                          amount: provider.thisMonthIncome,
                          icon: Icons.arrow_downward_rounded,
                          iconBg: const Color(0xFFE8F8F3),
                          iconColor: AppColors.primaryLight,
                          amountColor: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Bar chart
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: BarChartWidget(
                values: provider.last7DaysSpending,
                labels: provider.last7DayLabels,
              ),
            ),
          ),

          // Top categories
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: TopCategoriesWidget(categories: provider.top3Categories),
            ),
          ),

          // Recent transactions header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Transactions',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: colors.textColor,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Recent transactions list
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TransactionTile(
                  transaction: recentFive[i],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          AddTransactionScreen(existing: recentFive[i]),
                    ),
                  ),
                ),
              ),
              childCount: recentFive.length,
            ),
          ),

          // Account summary
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: AccountSummaryWidget(),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
}

// ─── All Time Card ─────────────────────────────────────────────────────────
class _AllTimeCard extends StatelessWidget {
  final double income;
  final double spending;
  const _AllTimeCard({required this.income, required this.spending});

  @override
  Widget build(BuildContext context) {
    final balance = income - spending;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'All Time Balance',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '₹${_fmt(balance)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _MiniStat(
                label: 'Total Spent',
                value: '₹${_fmt(spending)}',
                color: const Color(0xFFFF8A80),
              ),
              const SizedBox(width: 24),
              _MiniStat(
                label: 'Total Income',
                value: '₹${_fmt(income)}',
                color: const Color(0xFF80FFD0),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _fmt(double v) {
    if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 11),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
