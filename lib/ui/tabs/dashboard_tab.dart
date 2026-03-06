import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/invoice_provider.dart';
import '../widgets/dashboard_chart.dart';

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  ChartTimeRange _selectedRange = ChartTimeRange.thisMonth;

  @override
  void initState() {
    super.initState();
    // Load invoices when tab is initialized
    Future.microtask(() => context.read<InvoiceProvider>().loadInvoices());
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<InventoryProvider, InvoiceProvider>(
      builder: (context, inventoryProvider, invoiceProvider, _) {
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            await inventoryProvider.loadItems();
            await invoiceProvider.loadInvoices();
          },
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              // Full Width Card
              _buildSummaryCard(
                context,
                title: 'Inventory Value',
                value:
                    'Rs. ${CurrencyFormatter.format(inventoryProvider.totalInventoryValue)}',
                icon: Icons.attach_money_rounded,
                color: AppColors.success,
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      context,
                      title: 'Invoices',
                      value: invoiceProvider.invoices.length.toString(),
                      icon: Icons.receipt_long_rounded,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryCard(
                      context,
                      title: 'Items',
                      value: inventoryProvider.totalUniqueItems.toString(),
                      icon: Icons.category_rounded,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryCard(
                      context,
                      title: 'Stock',
                      value: inventoryProvider.totalStockQuantity.toString(),
                      icon: Icons.inventory_2_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      context,
                      title: 'Low Stock',
                      value: inventoryProvider.lowStockItems.length.toString(),
                      icon: Icons.warning_rounded,
                      color: AppColors.warning,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryCard(
                      context,
                      title: 'Out of Stock',
                      value: inventoryProvider.outOfStockItems.length
                          .toString(),
                      icon: Icons.error_outline_rounded,
                      color: AppColors.error,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Chart Section (Moved below Overview)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Performance',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).hintColor,
                    ),
                  ),
                  _buildRangeSelector(),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: Theme.of(context).dividerColor.withOpacity(0.1),
                    width: 0.8,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      DashboardChart(
                        data: invoiceProvider.getChartData(_selectedRange),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildLegendItem('Sale', AppColors.primary),
                          const SizedBox(width: 16),
                          _buildLegendItem('Profit', AppColors.success),
                          const SizedBox(width: 16),
                          _buildLegendItem('Cost', AppColors.error),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withOpacity(0.1),
          width: 0.5,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: title.contains('Inventory Value') ? 20 : 12,
          vertical: title.contains('Inventory Value') ? 16 : 10,
        ),
        child: Column(
          crossAxisAlignment: title.contains('Inventory Value')
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: title.contains('Inventory Value') ? 20 : 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: Theme.of(context).hintColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRangeSelector() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).dividerColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: PopupMenuButton<ChartTimeRange>(
        initialValue: _selectedRange,
        onSelected: (range) {
          setState(() => _selectedRange = range);
        },
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: ChartTimeRange.thisMonth,
            child: Text('This Month'),
          ),
          const PopupMenuItem(
            value: ChartTimeRange.sixMonths,
            child: Text('6 Months'),
          ),
          const PopupMenuItem(
            value: ChartTimeRange.lastYear,
            child: Text('Last Year'),
          ),
          const PopupMenuItem(
            value: ChartTimeRange.allTime,
            child: Text('All Time'),
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _getRangeLabel(_selectedRange),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const Icon(
                Icons.arrow_drop_down,
                size: 18,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getRangeLabel(ChartTimeRange range) {
    switch (range) {
      case ChartTimeRange.thisMonth:
        return 'Month';
      case ChartTimeRange.sixMonths:
        return '6 Months';
      case ChartTimeRange.lastYear:
        return 'Year';
      case ChartTimeRange.allTime:
        return 'All';
    }
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor),
        ),
      ],
    );
  }
}
