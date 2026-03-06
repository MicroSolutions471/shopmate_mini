import 'package:carbon_icons/carbon_icons.dart';
import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/shop_provider.dart';
import '../widgets/status_bar_wrapper.dart';
import '../tabs/dashboard_tab.dart';
import '../tabs/inventory_tab.dart';
import '../tabs/invoices_tab.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _tabs = [DashboardTab(), InventoryTab(), InvoicesTab()];

    return StatusBarWrapper(
      child: Scaffold(
        appBar: AppBar(
          title: Consumer<ShopProvider>(
            builder: (context, shopProvider, _) {
              String title = '';
              if (_currentIndex == 0) {
                title = shopProvider.shop?.name ?? 'Dashboard';
              } else if (_currentIndex == 1) {
                title = 'Inventory';
              } else {
                title = 'Invoices';
              }
              return Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              );
            },
          ),
          leadingWidth: 70,
          leading: Row(
            children: [
              SizedBox(width: 16),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Image.asset(
                  'assets/image/logo.png',
                  width: 36,
                  height: 36,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(EneftyIcons.setting_2_outline),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
          ],
        ),
        body: IndexedStack(index: _currentIndex, children: _tabs),
        bottomNavigationBar: SafeArea(
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: _onTabTapped,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(CarbonIcons.dashboard),
                activeIcon: Icon(CarbonIcons.dashboard_reference),
                label: 'Dashboard',
              ),
              BottomNavigationBarItem(
                icon: Icon(EneftyIcons.forward_item_outline),
                activeIcon: Icon(EneftyIcons.forward_item_bold),
                label: 'Inventory',
              ),
              BottomNavigationBarItem(
                icon: Icon(EneftyIcons.receipt_2_2_outline),
                activeIcon: Icon(EneftyIcons.receipt_2_2_bold),
                label: 'Invoices',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
