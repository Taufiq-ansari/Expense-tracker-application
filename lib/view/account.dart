import 'package:expenses_manager/core/utils/theme/theme.dart';
import 'package:expenses_manager/model/account_model.dart';
import 'package:expenses_manager/view/add_account.dart';
import 'package:expenses_manager/view_model/account.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AccountsScreen extends StatelessWidget {
  final bool showBackButton;
  const AccountsScreen({super.key, this.showBackButton = false});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).appColors;

    return Scaffold(
      appBar: AppBar(
        leading: showBackButton
            ? IconButton(
                icon: Icon(
                  Icons.arrow_back_rounded,
                  size: 22,
                  color: colors.textColor,
                ),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: Column(
          children: [
            Text(
              'Accounts',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: colors.textColor,
                letterSpacing: -0.3,
              ),
            ),
            Text(
              'Personal',
              style: TextStyle(
                fontSize: 12,
                color: colors.labelColor,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              Icons.download_rounded,
              size: 22,
              color: colors.textColor,
            ),
            onPressed: () {
              // Export accounts — implement as needed
            },
          ),
        ],
      ),
      body: Consumer<AccountProvider>(
        builder: (context, provider, _) {
          final accounts = [...provider.accounts]
            ..sort((a, b) {
              if (a.isDefault) return -1;
              if (b.isDefault) return 1;
              return a.name.compareTo(b.name);
            });
          final totalBalance = accounts.fold<double>(
            0,
            (sum, a) => sum + a.balance,
          );

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Summary card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.borderColor, width: 0.8),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colors.iconContainerBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.account_balance_wallet_rounded,
                        size: 22,
                        color: colors.labelColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Balance',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.labelColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '₹${totalBalance.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: totalBalance >= 0
                                ? AppColors.primary
                                : AppColors.red,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Accounts',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.labelColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '${accounts.length}',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: colors.textColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Positive / Negative legend
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Positive',
                    style: TextStyle(fontSize: 12, color: colors.labelColor),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Negative',
                    style: TextStyle(fontSize: 12, color: colors.labelColor),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Account list
              Container(
                decoration: BoxDecoration(
                  color: colors.cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.borderColor, width: 0.8),
                ),
                child: accounts.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            'No accounts yet. Add one below.',
                            style: TextStyle(
                              color: colors.labelColor,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      )
                    : Column(
                        children: accounts.map((account) {
                          final isLast = accounts.last.id == account.id;
                          return Column(
                            children: [
                              _AccountTile(
                                account: account,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        AddAccountScreen(existing: account),
                                  ),
                                ),
                                onSetDefault: () => context
                                    .read<AccountProvider>()
                                    .setDefault(account.id),
                                onDelete: () =>
                                    _confirmDelete(context, account),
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
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'account_fab',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddAccountScreen()),
        ),
        elevation: 2,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, AccountModel account) async {
    final colors = Theme.of(context).appColors;

    if (account.isDefault) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot delete the default account.'),
          backgroundColor: AppColors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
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
            'Delete Account',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: dColors.textColor,
            ),
          ),
          content: Text(
            'Delete "${account.name}"? This cannot be undone.',
            style: TextStyle(color: dColors.labelColor),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                'Cancel',
                style: TextStyle(color: dColors.labelColor),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: AppColors.red),
              ),
            ),
          ],
        );
      },
    );
    if (confirm == true && context.mounted) {
      context.read<AccountProvider>().deleteAccount(account.id);
    }
  }
}

class _AccountTile extends StatelessWidget {
  final AccountModel account;
  final VoidCallback onTap;
  final VoidCallback onSetDefault;
  final VoidCallback onDelete;

  const _AccountTile({
    required this.account,
    required this.onTap,
    required this.onSetDefault,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).appColors;
    final isPositive = account.balance >= 0;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: account.type.color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(account.type.icon, size: 20, color: account.type.color),
      ),
      title: Text(
        account.name,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: colors.textColor,
        ),
      ),
      subtitle: Row(
        children: [
          Text(
            account.type.label,
            style: TextStyle(fontSize: 12, color: colors.labelColor),
          ),
          if (account.isDefault) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'Default',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '₹${account.balance.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isPositive ? AppColors.primary : AppColors.red,
            ),
          ),
          const SizedBox(width: 4),
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert_rounded,
              size: 18,
              color: colors.labelColor,
            ),
            color: colors.cardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            onSelected: (val) {
              if (val == 'edit') onTap();
              if (val == 'default') onSetDefault();
              if (val == 'delete') onDelete();
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'edit',
                child: Text('Edit', style: TextStyle(color: colors.textColor)),
              ),
              if (!account.isDefault)
                PopupMenuItem(
                  value: 'default',
                  child: Text(
                    'Set as Default',
                    style: TextStyle(color: colors.textColor),
                  ),
                ),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Delete', style: TextStyle(color: AppColors.red)),
              ),
            ],
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
