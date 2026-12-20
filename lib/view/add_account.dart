import 'package:expenses_manager/common/elevated_btn.dart';
import 'package:expenses_manager/core/utils/theme/theme.dart';
import 'package:expenses_manager/model/account_model.dart';
import 'package:expenses_manager/view_model/account.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class AddAccountScreen extends StatefulWidget {
  final AccountModel? existing;
  const AddAccountScreen({super.key, this.existing});

  @override
  State<AddAccountScreen> createState() => _AddAccountScreenState();
}

class _AddAccountScreenState extends State<AddAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _balanceCtrl = TextEditingController();
  final _bankNameCtrl = TextEditingController();

  AccountType _type = AccountType.cash;
  bool _isDefault = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final acc = widget.existing!;
      _nameCtrl.text = acc.name;
      _balanceCtrl.text = acc.balance.toStringAsFixed(0);
      _type = acc.type;
      _isDefault = acc.isDefault;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _balanceCtrl.dispose();
    _bankNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<AccountProvider>();

    final account = AccountModel(
      id: _isEditing
          ? widget.existing!.id
          : DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameCtrl.text.trim(),
      type: _type,
      balance: _balanceCtrl.text.isEmpty
          ? 0.0
          : double.parse(_balanceCtrl.text),
      isDefault: _isDefault,
    );

    try {
      if (_isEditing) {
        await provider.updateAccount(account);
      } else {
        await provider.addAccount(account);
      }
      if (mounted) Navigator.pop(context, account);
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

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).appColors;
    final needsBankName =
        _type == AccountType.bank || _type == AccountType.creditCard;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.close_rounded,
            size: 22,
            color: colors.textColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEditing ? 'Edit Account' : 'Add Account',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: colors.textColor,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Account Type Selector
            _SectionLabel(label: 'Account Type'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AccountType.values.map((t) {
                final selected = _type == t;
                return GestureDetector(
                  onTap: () => setState(() {
                    _type = t;
                    if (!needsBankName) _bankNameCtrl.clear();
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? t.color : colors.chipBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected ? t.color : colors.borderColor,
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          t.icon,
                          size: 14,
                          color: selected ? Colors.white : t.color,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          t.label,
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

            // Account Name
            _SectionLabel(label: 'Account Name'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              style: TextStyle(color: colors.textColor),
              decoration: _deco(context, hint: 'e.g. HDFC Savings, My Wallet'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),

            // Bank Name (conditional)
            if (needsBankName) ...[
              _SectionLabel(label: 'Bank Name (optional)'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _bankNameCtrl,
                textCapitalization: TextCapitalization.characters,
                style: TextStyle(color: colors.textColor),
                decoration: _deco(context, hint: 'e.g. HDFC, ICICI, SBI'),
              ),
              const SizedBox(height: 16),
            ],

            // Opening Balance
            _SectionLabel(label: 'Opening Balance (optional)'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _balanceCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              style: TextStyle(color: colors.textColor),
              decoration: _deco(
                context,
                hint: '0',
                prefix: Text(
                  '₹ ',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.textColor,
                  ),
                ),
              ),
              validator: (v) {
                if (v != null && v.isNotEmpty) {
                  if (double.tryParse(v) == null) {
                    return 'Enter a valid amount';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Set as Default
            GestureDetector(
              onTap: () => setState(() => _isDefault = !_isDefault),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: colors.cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _isDefault ? AppColors.primary : colors.borderColor,
                    width: _isDefault ? 1.5 : 0.8,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isDefault
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 20,
                      color: _isDefault ? AppColors.primary : colors.labelColor,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Set as Default',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: colors.textColor,
                          ),
                        ),
                        Text(
                          'New transactions will use this account',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.labelColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: CommonElevatedButton(
                onPressed: _save,
                title: _isEditing ? 'Update Account' : 'Add Account',
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  InputDecoration _deco(BuildContext context,
      {required String hint, Widget? prefix}) {
    final colors = Theme.of(context).appColors;
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: colors.labelColor, fontSize: 15),
      prefix: prefix,
      filled: true,
      fillColor: colors.inputFill,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
        borderSide:
            const BorderSide(color: AppColors.primaryLight, width: 1.5),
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