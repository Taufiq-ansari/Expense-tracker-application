import 'package:expenses_manager/core/constant/app_color.dart';
import 'package:expenses_manager/view_model/theme_provider.dart';
import 'package:expenses_manager/view/account.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final isDark = theme.isDark;

    final bg = isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF4F3EE);
    final cardBg = isDark ? const Color(0xFF2C2C2E) : Colors.white;
    final dividerColor = isDark
        ? const Color(0xFF3A3A3C)
        : const Color(0xFFECEBE4);
    final labelColor = isDark ? const Color(0xFF8E8E93) : AppColors.labelColor;
    final textColor = isDark ? Colors.white : AppColors.textColor;
    final borderColor = isDark
        ? const Color(0xFF3A3A3C)
        : const Color(0xFFD3D1C7);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, size: 22, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Settings',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: textColor,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(label: 'Appearance', labelColor: labelColor),
          const SizedBox(height: 8),
          _Card(
            cardBg: cardBg,
            borderColor: borderColor,
            children: [
              _ToggleTile(
                icon: isDark
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                iconColor: isDark
                    ? const Color(0xFFBF8FF0)
                    : const Color(0xFFF5A623),
                iconBg: isDark
                    ? const Color(0xFFBF8FF0).withOpacity(0.15)
                    : const Color(0xFFF5A623).withOpacity(0.12),
                title: 'Dark Theme',
                subtitle: isDark ? 'Dark mode is on' : 'Light mode is on',
                value: isDark,
                textColor: textColor,
                labelColor: labelColor,
                onChanged: (_) => context.read<ThemeProvider>().toggle(),
              ),
            ],
          ),

          const SizedBox(height: 24),

          _SectionHeader(label: 'Data Management', labelColor: labelColor),
          const SizedBox(height: 8),
          _Card(
            cardBg: cardBg,
            borderColor: borderColor,
            children: [
              _ActionTile(
                icon: Icons.account_balance_wallet_rounded,
                iconColor: const Color(0xFF0F6E56),
                iconBg: const Color(0xFF0F6E56).withOpacity(0.1),
                title: 'Manage Accounts',
                subtitle: 'Add, edit or delete accounts',
                textColor: textColor,
                labelColor: labelColor,
                dividerColor: dividerColor,
                showDivider: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AccountsScreen()),
                ),
              ),
              _ActionTile(
                icon: Icons.receipt_long_rounded,
                iconColor: const Color(0xFF1565C0),
                iconBg: const Color(0xFF1565C0).withOpacity(0.1),
                title: 'Generate Statement',
                subtitle: 'Export your transaction history',
                textColor: textColor,
                labelColor: labelColor,
                dividerColor: dividerColor,
                showDivider: true,
                onTap: () => _showComingSoon(context, 'Generate Statement'),
              ),
              _ActionTile(
                icon: Icons.description_rounded,
                iconColor: const Color(0xFFE65100),
                iconBg: const Color(0xFFE65100).withOpacity(0.1),
                title: 'Generate Invoice',
                subtitle: 'Create a PDF invoice',
                textColor: textColor,
                labelColor: labelColor,
                dividerColor: dividerColor,
                showDivider: false,
                onTap: () => _showComingSoon(context, 'Generate Invoice'),
              ),
            ],
          ),

          const SizedBox(height: 24),

          _SectionHeader(label: 'About', labelColor: labelColor),
          const SizedBox(height: 8),
          _Card(
            cardBg: cardBg,
            borderColor: borderColor,
            children: [
              _ActionTile(
                icon: Icons.info_outline_rounded,
                iconColor: const Color(0xFF0F6E56),
                iconBg: const Color(0xFF0F6E56).withOpacity(0.1),
                title: 'App Version',
                subtitle: '1.0.0',
                textColor: textColor,
                labelColor: labelColor,
                dividerColor: dividerColor,
                showDivider: true,
                showChevron: false,
                onTap: null,
              ),
              _ActionTile(
                icon: Icons.star_outline_rounded,
                iconColor: const Color(0xFFF5A623),
                iconBg: const Color(0xFFF5A623).withOpacity(0.1),
                title: 'Rate the App',
                subtitle: 'Enjoying the app? Leave a review',
                textColor: textColor,
                labelColor: labelColor,
                dividerColor: dividerColor,
                showDivider: true,
                onTap: () => _showComingSoon(context, 'Rate App'),
              ),
              _ActionTile(
                icon: Icons.privacy_tip_outlined,
                iconColor: const Color(0xFF1565C0),
                iconBg: const Color(0xFF1565C0).withOpacity(0.1),
                title: 'Privacy Policy',
                subtitle: 'How we handle your data',
                textColor: textColor,
                labelColor: labelColor,
                dividerColor: dividerColor,
                showDivider: true,
                onTap: () => _showComingSoon(context, 'Privacy Policy'),
              ),
              _ActionTile(
                icon: Icons.help_outline_rounded,
                iconColor: const Color(0xFF6A1B9A),
                iconBg: const Color(0xFF6A1B9A).withOpacity(0.1),
                title: 'Help & Support',
                subtitle: 'Get help or report an issue',
                textColor: textColor,
                labelColor: labelColor,
                dividerColor: dividerColor,
                showDivider: false,
                onTap: () => _showComingSoon(context, 'Help & Support'),
              ),
            ],
          ),

          const SizedBox(height: 32),

          // App signature
          Center(
            child: Text(
              'Expenses Manager',
              style: TextStyle(
                fontSize: 13,
                color: labelColor,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.3,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              'Made with ♥',
              style: TextStyle(fontSize: 12, color: labelColor),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature — coming soon'),
        backgroundColor: const Color(0xFF0F6E56),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final Color labelColor;
  const _SectionHeader({required this.label, required this.labelColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 0),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
          color: labelColor,
        ),
      ),
    );
  }
}

// ─── Card wrapper ─────────────────────────────────────────────────────────────
class _Card extends StatelessWidget {
  final Color cardBg;
  final Color borderColor;
  final List<Widget> children;
  const _Card({
    required this.cardBg,
    required this.borderColor,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Column(children: children),
    );
  }
}

// ─── Toggle Tile ──────────────────────────────────────────────────────────────
class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final bool value;
  final Color textColor;
  final Color labelColor;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.textColor,
    required this.labelColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: labelColor),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF0F6E56),
          ),
        ],
      ),
    );
  }
}

// ─── Action Tile ──────────────────────────────────────────────────────────────
class _ActionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final Color textColor;
  final Color labelColor;
  final Color dividerColor;
  final bool showDivider;
  final bool showChevron;
  final VoidCallback? onTap;

  const _ActionTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.textColor,
    required this.labelColor,
    required this.dividerColor,
    required this.showDivider,
    this.showChevron = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(fontSize: 12, color: labelColor),
                      ),
                    ],
                  ),
                ),
                if (showChevron)
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: labelColor,
                  ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(height: 1, color: dividerColor, indent: 68, endIndent: 16),
      ],
    );
  }
}
