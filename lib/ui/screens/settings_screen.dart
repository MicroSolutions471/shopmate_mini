import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:enefty_icons/enefty_icons.dart';

import '../../core/constants/app_colors.dart';
import '../widgets/status_bar_wrapper.dart';
import '../../providers/settings_provider.dart';
import '../../providers/shop_provider.dart';
import '../../providers/theme_provider.dart';
import 'edit_shop_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StatusBarWrapper(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Settings'),
          elevation: 0,
          centerTitle: true,
        ),
        body: SafeArea(
          child: Consumer2<ThemeProvider, ShopProvider>(
            builder: (context, themeProvider, shopProvider, _) {
              return ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                children: [
                  // Shop Section
                  _buildSectionHeader(context, 'Shop Profile'),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: Theme.of(context).dividerColor.withOpacity(0.1),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              EneftyIcons.shop_outline,
                              size: 28,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  shopProvider.shop?.name ?? 'Shop Name',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (shopProvider.shop?.address != null &&
                                    shopProvider.shop!.address!.isNotEmpty)
                                  Text(
                                    shopProvider.shop!.address!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Theme.of(context).hintColor,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          IconButton.filledTonal(
                            icon: const Icon(
                              EneftyIcons.edit_2_outline,
                              size: 20,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const EditShopScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Preferences Group
                  _buildSectionHeader(context, 'Preferences'),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: Theme.of(context).dividerColor.withOpacity(0.1),
                      ),
                    ),
                    child: Column(
                      children: [
                        Consumer<SettingsProvider>(
                          builder: (context, settings, _) {
                            return ListTile(
                              dense: true,
                              leading: const Icon(
                                EneftyIcons.notification_bing_outline,
                                color: AppColors.primary,
                              ),
                              title: const Text(
                                'Low Stock Threshold',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(
                                'Alert below ${settings.lowStockThreshold} units',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildCounterButton(
                                    context,
                                    icon: Icons.remove,
                                    onPressed: settings.lowStockThreshold > 0
                                        ? () => settings.setLowStockThreshold(
                                            settings.lowStockThreshold - 1,
                                          )
                                        : null,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    child: Text(
                                      '${settings.lowStockThreshold}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  _buildCounterButton(
                                    context,
                                    icon: Icons.add,
                                    onPressed: () =>
                                        settings.setLowStockThreshold(
                                          settings.lowStockThreshold + 1,
                                        ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1, indent: 56, thickness: 0.1),
                        Consumer<SettingsProvider>(
                          builder: (context, settings, _) {
                            return ListTile(
                              dense: true,
                              leading: const Icon(
                                EneftyIcons.receipt_outline,
                                color: AppColors.primary,
                              ),
                              title: const Text(
                                'Receipt Footer',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(
                                settings.receiptFooter,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: const Icon(
                                Icons.chevron_right,
                                size: 20,
                              ),
                              onTap: () => _showFooterEdit(context, settings),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Appearance Group
                  _buildSectionHeader(context, 'Appearance'),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: Theme.of(context).dividerColor.withOpacity(0.1),
                      ),
                    ),
                    child: Column(
                      children: [
                        _buildThemeOption(
                          context,
                          'System Default',
                          EneftyIcons.setting_2_outline,
                          ThemeMode.system,
                          themeProvider,
                        ),
                        const Divider(height: 1, indent: 56, thickness: 0.1),
                        _buildThemeOption(
                          context,
                          'Light Mode',
                          EneftyIcons.sun_outline,
                          ThemeMode.light,
                          themeProvider,
                        ),
                        const Divider(height: 1, indent: 56, thickness: 0.1),
                        _buildThemeOption(
                          context,
                          'Dark Mode',
                          EneftyIcons.moon_outline,
                          ThemeMode.dark,
                          themeProvider,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // About Group
                  _buildSectionHeader(context, 'About'),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: Theme.of(context).dividerColor.withOpacity(0.1),
                      ),
                    ),
                    child: ListTile(
                      dense: true,
                      leading: const Icon(
                        EneftyIcons.info_circle_outline,
                        color: AppColors.primary,
                      ),
                      title: const Text(
                        'App Version',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: Text(
                        '1.0.0',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).hintColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: AppColors.primary.withOpacity(0.8),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context,
    String title,
    IconData icon,
    ThemeMode mode,
    ThemeProvider provider,
  ) {
    final isSelected = provider.themeMode == mode;
    return ListTile(
      dense: true,
      leading: Icon(
        icon,
        color: isSelected ? AppColors.primary : Theme.of(context).hintColor,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected
          ? const Icon(
              EneftyIcons.tick_circle_outline,
              color: AppColors.primary,
              size: 20,
            )
          : null,
      onTap: () => provider.setThemeMode(mode),
    );
  }

  Widget _buildCounterButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    final isDisabled = onPressed == null;
    final color = isDisabled
        ? Theme.of(context).disabledColor
        : AppColors.primary;

    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        visualDensity: VisualDensity.compact,
        color: color,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      ),
    );
  }

  void _showFooterEdit(BuildContext context, SettingsProvider settings) async {
    final controller = TextEditingController(text: settings.receiptFooter);
    final theme = Theme.of(context);

    final newFooter = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          left: 20,
          right: 20,
          top: 12,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              'Receipt Footer Note',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Enter footer note...',
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
    if (newFooter != null) {
      settings.setReceiptFooter(newFooter);
    }
  }
}
