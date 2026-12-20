// ignore_for_file: deprecated_member_use

import 'package:expenses_manager/common/text_btn.dart';
import 'package:expenses_manager/core/constant/app_text.dart';
import 'package:expenses_manager/core/utils/theme/theme.dart';
import 'package:expenses_manager/model/transaction.dart';
import 'package:expenses_manager/view/add_transaction.dart';
import 'package:expenses_manager/view/widget/transaction_tile.dart';
import 'package:expenses_manager/view_model/transaction.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class TransactionsScreen extends StatefulWidget {
  final bool showBackButtom;
  const TransactionsScreen({super.key, this.showBackButtom = false});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange(
    BuildContext context,
    TransactionProvider provider,
  ) async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: provider.startDate != null && provider.endDate != null
          ? DateTimeRange(start: provider.startDate!, end: provider.endDate!)
          : null,
      builder: (context, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (range != null) {
      provider.setDateRange(range.start, range.end);
    }
  }

  void _showSortSheet(BuildContext context, TransactionProvider provider) {
    final colors = Theme.of(context).appColors;
    showModalBottomSheet(
      context: context,
      backgroundColor: colors.pageBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sort by',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: colors.textColor,
              ),
            ),
            const SizedBox(height: 16),
            ...SortBy.values.map((s) {
              final labels = {
                SortBy.dateDesc: 'Date: Newest first',
                SortBy.dateAsc: 'Date: Oldest first',
                SortBy.amountDesc: 'Amount: High to low',
                SortBy.amountAsc: 'Amount: Low to high',
              };
              return RadioListTile<SortBy>(
                value: s,
                groupValue: provider.sortBy,
                title: Text(
                  labels[s]!,
                  style: TextStyle(fontSize: 14, color: colors.textColor),
                ),
                activeColor: AppColors.primary,
                contentPadding: EdgeInsets.zero,
                onChanged: (v) {
                  if (v != null) provider.setSortBy(v);
                  Navigator.pop(context);
                },
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showCategorySheet(BuildContext context, TransactionProvider provider) {
    final colors = Theme.of(context).appColors;
    showModalBottomSheet(
      context: context,
      backgroundColor: colors.pageBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filter by Category',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: colors.textColor,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _CategoryChip(
                  label: 'All',
                  selected: provider.selectedCategory == null,
                  color: AppColors.primaryLight,
                  icon: Icons.apps_rounded,
                  onTap: () {
                    provider.setCategory(null);
                    Navigator.pop(context);
                  },
                ),
                ...TransactionCategory.values.map(
                  (c) => _CategoryChip(
                    label: c.label,
                    selected: provider.selectedCategory == c,
                    color: c.color,
                    icon: c.icon,
                    onTap: () {
                      provider.setCategory(c);
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  bool get _hasActiveFilters {
    final p = context.read<TransactionProvider>();
    return p.startDate != null ||
        p.selectedCategory != null ||
        p.sortBy != SortBy.dateDesc;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final colors = Theme.of(context).appColors;
    final filtered = provider.filteredTransactions;

    return Scaffold(
      appBar: AppBar(
        leading: widget.showBackButtom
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
          AppString.appTransactionText,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: colors.textColor,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          if (_hasActiveFilters)
            CommonTextButton(
              title: 'Clear',
              fontsize: 13,
              textColor: AppColors.red,
              onPressed: () {
                provider.clearFilters();
                _searchCtrl.clear();
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: TextField(
              controller: _searchCtrl,
              onChanged: provider.setSearch,
              style: TextStyle(color: colors.textColor),
              decoration: InputDecoration(
                hintText: 'Search transactions…',
                hintStyle: TextStyle(color: colors.labelColor, fontSize: 14),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: colors.labelColor,
                ),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: colors.labelColor,
                        ),
                        onPressed: () {
                          _searchCtrl.clear();
                          provider.setSearch('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: colors.inputFill,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colors.borderColor, width: 0.8),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colors.borderColor, width: 0.8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.primaryLight,
                    width: 1.2,
                  ),
                ),
              ),
            ),
          ),

          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _FilterChip(
                  label: provider.startDate != null
                      ? '${_fmtDate(provider.startDate!)} → ${_fmtDate(provider.endDate!)}'
                      : 'Date Range',
                  icon: Icons.date_range_rounded,
                  active: provider.startDate != null,
                  onTap: () => _pickDateRange(context, provider),
                  onClear: provider.startDate != null
                      ? () => provider.setDateRange(null, null)
                      : null,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: provider.selectedCategory?.label ?? 'Category',
                  icon:
                      provider.selectedCategory?.icon ?? Icons.category_rounded,
                  active: provider.selectedCategory != null,
                  onTap: () => _showCategorySheet(context, provider),
                  onClear: provider.selectedCategory != null
                      ? () => provider.setCategory(null)
                      : null,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: _sortLabel(provider.sortBy),
                  icon: Icons.sort_rounded,
                  active: provider.sortBy != SortBy.dateDesc,
                  onTap: () => _showSortSheet(context, provider),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Text(
                  '${filtered.length} transaction${filtered.length == 1 ? '' : 's'}',
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.labelColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long_rounded,
                          size: 48,
                          color: colors.borderColor,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No transactions found',
                          style: TextStyle(
                            color: colors.labelColor,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final tx = filtered[i];
                      return Dismissible(
                        key: Key(tx.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: AppColors.red,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.delete_rounded,
                            color: Colors.white,
                          ),
                        ),
                        confirmDismiss: (_) async {
                          return await showDialog<bool>(
                            context: context,
                            builder: (ctx) {
                              final dColors = Theme.of(ctx).appColors;
                              return AlertDialog(
                                backgroundColor: dColors.pageBg,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                title: Text(
                                  'Delete Transaction',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: dColors.textColor,
                                  ),
                                ),
                                content: Text(
                                  'This cannot be undone.',
                                  style: TextStyle(color: dColors.labelColor),
                                ),
                                actions: [
                                  CommonTextButton(
                                    title: 'Cancel',
                                    textColor: dColors.labelColor,
                                    onPressed: () => Navigator.pop(ctx, false),
                                  ),
                                  CommonTextButton(
                                    title: 'Delete',
                                    textColor: AppColors.red,
                                    onPressed: () => Navigator.pop(ctx, true),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        onDismissed: (_) => provider.deleteTransaction(tx.id),
                        child: TransactionTile(
                          transaction: tx,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  AddTransactionScreen(existing: tx),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _fmtDate(DateTime d) => '${d.day}/${d.month}';

  String _sortLabel(SortBy s) {
    switch (s) {
      case SortBy.dateDesc:
        return 'Newest';
      case SortBy.dateAsc:
        return 'Oldest';
      case SortBy.amountDesc:
        return 'High → Low';
      case SortBy.amountAsc:
        return 'Low → High';
    }
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const _FilterChip({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).appColors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.only(
          left: 10,
          right: onClear != null ? 4 : 10,
          top: 6,
          bottom: 6,
        ),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : colors.chipBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? AppColors.primary : colors.borderColor,
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: active ? Colors.white : colors.labelColor,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: active ? Colors.white : colors.textColor,
              ),
            ),
            if (onClear != null) ...[
              const SizedBox(width: 4),
              GestureDetector(
                onTap: onClear,
                child: Icon(
                  Icons.close_rounded,
                  size: 14,
                  color: active ? Colors.white70 : colors.labelColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).appColors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color : colors.chipBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? color : colors.borderColor,
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: selected ? Colors.white : color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: selected ? Colors.white : colors.textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
