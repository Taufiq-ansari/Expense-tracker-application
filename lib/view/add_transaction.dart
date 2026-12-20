// ignore_for_file: use_build_context_synchronously

import 'package:expenses_manager/common/elevated_btn.dart';
import 'package:expenses_manager/common/text_btn.dart';
import 'package:expenses_manager/core/constant/app_text.dart';
import 'package:expenses_manager/core/utils/theme/theme.dart';
import 'package:expenses_manager/model/account_model.dart';
import 'package:expenses_manager/model/transaction.dart';
import 'package:expenses_manager/view/account.dart';
import 'package:expenses_manager/view_model/account.dart';
import 'package:expenses_manager/view_model/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class AddTransactionScreen extends StatefulWidget {
  final TransactionModel? existing;
  const AddTransactionScreen({super.key, this.existing});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  TransactionType _type = TransactionType.debit;
  TransactionCategory _category = TransactionCategory.food;
  DateTime _date = DateTime.now();

  AccountModel? _selectedAccount;
  AccountModel? _toAccount;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();

    if (_isEditing) {
      final tx = widget.existing!;
      _titleCtrl.text = tx.title;
      _amountCtrl.text = tx.amount.toStringAsFixed(0);
      _noteCtrl.text = tx.note ?? '';
      _type = tx.type;
      _category = tx.category;
      _date = tx.date;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<AccountProvider>();
      if (_isEditing) {
        _selectedAccount =
            provider.getById(widget.existing!.accountId) ??
            provider.defaultAccount;
        final toId = widget.existing!.toAccountId;
        if (toId.isNotEmpty) {
          _toAccount = provider.getById(toId);
        }
      } else {
        _selectedAccount = provider.defaultAccount;
      }
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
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
    if (picked != null) setState(() => _date = picked);
  }

  void _showAccountPicker({bool isDestination = false}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Consumer<AccountProvider>(
          builder: (context, provider, _) {
            final colors = Theme.of(context).appColors;
            final accounts = [...provider.accounts]
              ..removeWhere(
                (a) => isDestination && a.id == _selectedAccount?.id,
              )
              ..sort((a, b) {
                if (a.isDefault) return -1;
                if (b.isDefault) return 1;
                return a.name.compareTo(b.name);
              });

            return Container(
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 24),
              decoration: BoxDecoration(
                color: colors.pageBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 4),
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: colors.borderColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: colors.iconContainerBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.account_balance_wallet_rounded,
                        size: 20,
                        color: colors.labelColor,
                      ),
                    ),
                    title: Text(
                      isDestination ? 'Select Destination' : 'Select Account',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: colors.textColor,
                      ),
                    ),
                    subtitle: Text(
                      isDestination
                          ? 'Where should the money go?'
                          : 'Choose which account to link this transaction',
                      style: TextStyle(fontSize: 12, color: colors.labelColor),
                    ),
                  ),
                  Divider(height: 1, color: colors.borderColor),
                  if (accounts.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No other accounts. Add one first.',
                          style: TextStyle(
                            color: colors.labelColor,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    )
                  else
                    ...accounts.map((account) {
                      final isSelected = isDestination
                          ? _toAccount?.id == account.id
                          : _selectedAccount?.id == account.id;
                      return ListTile(
                        leading: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: account.type.color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            account.type.icon,
                            size: 18,
                            color: account.type.color,
                          ),
                        ),
                        title: Text(
                          account.name,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: colors.textColor,
                          ),
                        ),
                        subtitle: Text(
                          account.type.label,
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.labelColor,
                          ),
                        ),
                        trailing: isSelected
                            ? Container(
                                width: 28,
                                height: 28,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              )
                            : null,
                        onTap: () {
                          setState(() {
                            if (isDestination) {
                              _toAccount = account;
                            } else {
                              _selectedAccount = account;
                            }
                          });
                          Navigator.pop(ctx);
                        },
                      );
                    }),

                  if (!isDestination) ...[
                    Divider(height: 1, color: colors.borderColor),
                    ListTile(
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: colors.iconContainerBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.add_rounded,
                          size: 20,
                          color: colors.labelColor,
                        ),
                      ),
                      title: Text(
                        'Add New Account',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: colors.labelColor,
                        ),
                      ),
                      onTap: () async {
                        Navigator.pop(ctx);
                        final newAccount = await Navigator.push<AccountModel>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AccountsScreen(),
                          ),
                        );
                        if (newAccount != null) {
                          setState(() => _selectedAccount = newAccount);
                        }
                      },
                    ),
                  ],
                  const SizedBox(height: 8),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedAccount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select an account'),
          backgroundColor: AppColors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    if (_type == TransactionType.transfer && _toAccount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a destination account'),
          backgroundColor: AppColors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    if (_type == TransactionType.transfer &&
        _toAccount != null &&
        _selectedAccount!.id == _toAccount!.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Source and destination account cannot be same.'),
          backgroundColor: AppColors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    final txProvider = context.read<TransactionProvider>();
    final accountProvider = context.read<AccountProvider>();
    final amount = double.parse(_amountCtrl.text);

    final tx = TransactionModel(
      id: _isEditing
          ? widget.existing!.id
          : DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleCtrl.text.trim(),
      amount: amount,
      type: _type,
      category: _category,
      accountId: _selectedAccount!.id,
      accountName: _selectedAccount!.name,
      toAccountId: _type == TransactionType.transfer
          ? (_toAccount?.id ?? '')
          : '',
      toAccountName: _type == TransactionType.transfer
          ? (_toAccount?.name ?? '')
          : '',
      date: _date,
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
    );

    try {
      if (_isEditing) {
        final old = widget.existing!;
        if (old.type == TransactionType.transfer) {
          await accountProvider.applyTransaction(
            accountId: old.accountId,
            amount: old.amount,
            isDebit: false,
          );
          if (old.toAccountId.isNotEmpty) {
            await accountProvider.applyTransaction(
              accountId: old.toAccountId,
              amount: old.amount,
              isDebit: true,
            );
          }
        } else {
          await accountProvider.applyTransaction(
            accountId: old.accountId,
            amount: old.amount,
            isDebit: old.type != TransactionType.debit,
          );
        }

        if (_type == TransactionType.transfer) {
          await accountProvider.applyTransaction(
            accountId: _selectedAccount!.id,
            amount: amount,
            isDebit: true,
          );
          await accountProvider.applyTransaction(
            accountId: _toAccount!.id,
            amount: amount,
            isDebit: false,
          );
        } else {
          await accountProvider.applyTransaction(
            accountId: _selectedAccount!.id,
            amount: amount,
            isDebit: _type == TransactionType.debit,
          );
        }
        await txProvider.updateTransaction(tx);
      } else {
        await txProvider.addTransaction(tx);
        if (_type == TransactionType.transfer) {
          await accountProvider.applyTransaction(
            accountId: _selectedAccount!.id,
            amount: amount,
            isDebit: true,
          );
          await accountProvider.applyTransaction(
            accountId: _toAccount!.id,
            amount: amount,
            isDebit: false,
          );
        } else {
          await accountProvider.applyTransaction(
            accountId: _selectedAccount!.id,
            amount: amount,
            isDebit: _type == TransactionType.debit,
          );
        }
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: $e'),
            backgroundColor: AppColors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  void _delete() async {
    final colors = Theme.of(context).appColors;
    final confirm = await showDialog<bool>(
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
              onPressed: () => Navigator.pop(ctx, false),
            ),
            CommonTextButton(
              title: 'Delete',
              onPressed: () => Navigator.pop(ctx, true),
              textColor: AppColors.red,
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      try {
        final old = widget.existing!;
        final accountProvider = context.read<AccountProvider>();
        if (old.type != TransactionType.transfer) {
          await accountProvider.applyTransaction(
            accountId: old.accountId,
            amount: old.amount,
            isDebit: old.type != TransactionType.debit,
          );
        }
        await context.read<TransactionProvider>().deleteTransaction(old.id);
        if (mounted) Navigator.pop(context);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete: $e'),
              backgroundColor: AppColors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).appColors;
    final isDebit = _type == TransactionType.debit;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.close_rounded, size: 22, color: colors.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEditing
              ? AppString.appEditTransactionText
              : AppString.appAddTransactionText,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: colors.textColor,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.red,
                size: 22,
              ),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Debit / Credit / Transfer toggle
            Container(
              decoration: BoxDecoration(
                color: colors.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.borderColor, width: 0.8),
              ),
              child: Row(
                children: [
                  // Debit
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _type = TransactionType.debit;
                        _toAccount = null;
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: _type == TransactionType.debit
                              ? AppColors.red
                              : Colors.transparent,
                          borderRadius: const BorderRadius.horizontal(
                            left: Radius.circular(13),
                          ),
                          border: Border.all(
                            color: _type == TransactionType.debit
                                ? AppColors.red
                                : colors.borderColor,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.arrow_upward_rounded,
                              size: 16,
                              color: _type == TransactionType.debit
                                  ? Colors.white
                                  : colors.labelColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Debit',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: _type == TransactionType.debit
                                    ? Colors.white
                                    : colors.labelColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Credit
                  Expanded(
                    child: GestureDetector(
                      onTap: () =>
                          setState(() => _type = TransactionType.credit),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: _type == TransactionType.credit
                              ? AppColors.primaryLight
                              : Colors.transparent,
                          border: Border.all(
                            color: _type == TransactionType.credit
                                ? AppColors.primaryLight
                                : colors.borderColor,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.arrow_downward_rounded,
                              size: 16,
                              color: _type == TransactionType.credit
                                  ? Colors.white
                                  : colors.labelColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Credit',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: _type == TransactionType.credit
                                    ? Colors.white
                                    : colors.labelColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Transfer
                  Expanded(
                    child: GestureDetector(
                      onTap: () =>
                          setState(() => _type = TransactionType.transfer),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: _type == TransactionType.transfer
                              ? const Color(0xFF4A90E2)
                              : Colors.transparent,
                          borderRadius: const BorderRadius.horizontal(
                            right: Radius.circular(13),
                          ),
                          border: Border.all(
                            color: _type == TransactionType.transfer
                                ? const Color(0xFF4A90E2)
                                : colors.borderColor,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.swap_horiz_rounded,
                              size: 16,
                              color: _type == TransactionType.transfer
                                  ? Colors.white
                                  : colors.labelColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Transfer',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: _type == TransactionType.transfer
                                    ? Colors.white
                                    : colors.labelColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Amount
            _SectionLabel(label: 'Amount'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: isDebit ? AppColors.red : AppColors.primary,
              ),
              decoration: _deco(
                context,
                hint: '0',
                prefix: Text(
                  '₹ ',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: isDebit ? AppColors.red : AppColors.primary,
                  ),
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Amount is required';
                if (double.tryParse(v) == null || double.parse(v) <= 0) {
                  return 'Enter a valid amount';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Title
            _SectionLabel(label: 'Title'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleCtrl,
              textCapitalization: TextCapitalization.sentences,
              style: TextStyle(color: colors.textColor),
              decoration: _deco(context, hint: 'e.g. Grocery Shopping'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Title is required' : null,
            ),
            const SizedBox(height: 16),

            // Category
            _SectionLabel(label: 'Category'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: TransactionCategory.values.map((c) {
                final selected = _category == c;
                return GestureDetector(
                  onTap: () => setState(() => _category = c),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? c.color : colors.chipBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected ? c.color : colors.borderColor,
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          c.icon,
                          size: 14,
                          color: selected ? Colors.white : c.color,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          c.label,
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
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Account picker
            _SectionLabel(
              label: _type == TransactionType.transfer
                  ? 'From Account'
                  : 'Account',
            ),
            const SizedBox(height: 8),
            _AccountPickerTile(
              account: _selectedAccount,
              label: 'Account',
              placeholder: 'Select account',
              onTap: _showAccountPicker,
              colors: colors,
            ),

            if (_type == TransactionType.transfer) ...[
              const SizedBox(height: 16),
              _SectionLabel(label: 'To Account'),
              const SizedBox(height: 8),
              _AccountPickerTile(
                account: _toAccount,
                label: 'TO ACCOUNT',
                placeholder: 'Select destination account',
                onTap: () => _showAccountPicker(isDestination: true),
                colors: colors,
              ),
            ],
            const SizedBox(height: 16),

            // Date
            _SectionLabel(label: 'Date'),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: colors.cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.borderColor, width: 0.8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 18,
                      color: colors.labelColor,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${_date.day} ${_monthName(_date.month)} ${_date.year}',
                      style: TextStyle(
                        fontSize: 15,
                        color: colors.textColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Note
            _SectionLabel(label: 'Note (optional)'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _noteCtrl,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              style: TextStyle(color: colors.textColor),
              decoration: _deco(context, hint: 'Add a note…'),
            ),
            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: CommonElevatedButton(
                onPressed: _save,
                title: _isEditing ? 'Update Transaction' : 'Save Transaction',
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  InputDecoration _deco(
    BuildContext context, {
    required String hint,
    Widget? prefix,
  }) {
    final colors = Theme.of(context).appColors;
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: colors.labelColor, fontSize: 15),
      prefix: prefix,
      filled: true,
      fillColor: colors.inputFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
        borderSide: const BorderSide(color: AppColors.primaryLight, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.red, width: 1.5),
      ),
      errorStyle: const TextStyle(fontSize: 12, color: AppColors.red),
    );
  }

  String _monthName(int m) {
    const months = [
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
    return months[m - 1];
  }
}

// ─── Reusable account picker tile ────────────────────────────────────────────
class _AccountPickerTile extends StatelessWidget {
  final AccountModel? account;
  final String label;
  final String placeholder;
  final VoidCallback onTap;
  final AppColors colors;

  const _AccountPickerTile({
    required this.account,
    required this.label,
    required this.placeholder,
    required this.onTap,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: colors.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.borderColor, width: 0.8),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: account != null
                    ? account!.type.color.withOpacity(0.12)
                    : colors.iconContainerBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                account?.type.icon ?? Icons.account_balance_wallet_rounded,
                size: 18,
                color: account?.type.color ?? colors.labelColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                      color: colors.labelColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    account?.name ?? placeholder,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: account != null
                          ? colors.textColor
                          : colors.labelColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: colors.labelColor,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
        color: Theme.of(context).appColors.labelColor,
      ),
    );
  }
}
