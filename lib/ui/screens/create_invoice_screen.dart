import 'package:enefty_icons/enefty_icons.dart';
import 'package:fluentui_icons/fluentui_icons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../widgets/status_bar_wrapper.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/invoice.dart';
import '../../data/models/inventory_item.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/invoice_provider.dart';

class CreateInvoiceScreen extends StatefulWidget {
  final Invoice? invoice;

  const CreateInvoiceScreen({super.key, this.invoice});

  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _customerNameController;

  List<InvoiceItem> _selectedItems = [];
  bool _isLoading = false;

  bool get isEditing => widget.invoice != null;

  @override
  void initState() {
    super.initState();
    _customerNameController = TextEditingController(
      text: widget.invoice?.customerName ?? '',
    );
    if (isEditing) {
      _selectedItems = List.from(widget.invoice!.items);
    }
  }

  void _addItemToInvoice(InventoryItem item) {
    setState(() {
      final existingIndex = _selectedItems.indexWhere(
        (i) => i.inventoryItemId == item.id,
      );

      // Check available stock
      int availableStock = item.stock;
      if (isEditing) {
        // Find if this item was in the original invoice
        final originalItemIndex = widget.invoice!.items.indexWhere(
          (oi) => oi.inventoryItemId == item.id,
        );
        if (originalItemIndex >= 0) {
          availableStock += widget.invoice!.items[originalItemIndex].quantity;
        }
      }

      if (existingIndex >= 0) {
        final existing = _selectedItems[existingIndex];
        if (existing.quantity >= availableStock) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Cannot add more \'${item.title}\' than available stock.',
              ),
            ),
          );
          return;
        }
        _selectedItems[existingIndex] = InvoiceItem(
          id: existing.id,
          invoiceId: existing.invoiceId,
          inventoryItemId: existing.inventoryItemId,
          title: existing.title,
          quantity: existing.quantity + 1,
          price: existing.price,
          costPrice: existing.costPrice,
        );
      } else {
        if (availableStock <= 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${item.title} is out of stock!')),
          );
          return;
        }
        _selectedItems.add(
          InvoiceItem(
            invoiceId: widget.invoice?.id ?? 0,
            inventoryItemId: item.id ?? 0,
            title: item.title,
            quantity: 1,
            price: item.sellPrice,
            costPrice: item.costPrice,
          ),
        );
      }
    });
  }

  void _removeOrDecrementItem(int index) {
    setState(() {
      final item = _selectedItems[index];
      if (item.quantity > 1) {
        _selectedItems[index] = InvoiceItem(
          id: item.id,
          invoiceId: item.invoiceId,
          inventoryItemId: item.inventoryItemId,
          title: item.title,
          quantity: item.quantity - 1,
          price: item.price,
          costPrice: item.costPrice,
        );
      } else {
        _selectedItems.removeAt(index);
      }
    });
  }

  double get _totalAmount {
    return _selectedItems.fold(
      0.0,
      (sum, item) => sum + (item.price * item.quantity),
    );
  }

  void _saveInvoice() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one item.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final String customerName = _customerNameController.text.trim().isEmpty
        ? 'Walk-in Customer'
        : _customerNameController.text.trim();

    final invoice = Invoice(
      id: widget.invoice?.id,
      date:
          widget.invoice?.date ??
          DateFormat('dd/MM/yyyy').format(DateTime.now()),
      customerName: customerName,
      totalAmount: _totalAmount,
      items: _selectedItems,
    );

    final invoiceProvider = context.read<InvoiceProvider>();
    final inventoryProvider = context.read<InventoryProvider>();

    if (isEditing) {
      await invoiceProvider.updateInvoice(
        invoice,
        widget.invoice!,
        inventoryProvider,
      );
    } else {
      await invoiceProvider.createInvoice(invoice, inventoryProvider);
    }

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  void _showItemSelectionSheet() {
    String searchQuery = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.8,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          expand: false,
          builder: (_, scrollController) {
            return StatefulBuilder(
              builder: (context, setSheetState) {
                return Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: Consumer<InventoryProvider>(
                    builder: (context, inventoryProvider, _) {
                      final filteredItems = inventoryProvider.items.where((
                        item,
                      ) {
                        return item.title.toLowerCase().contains(
                          searchQuery.toLowerCase(),
                        );
                      }).toList();

                      return Column(
                        children: [
                          // Handle for DraggableScrollableSheet
                          Center(
                            child: Container(
                              margin: const EdgeInsets.only(top: 12),
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).dividerColor.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Select Items',
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: TextField(
                              onChanged: (value) {
                                setSheetState(() {
                                  searchQuery = value;
                                });
                              },
                              decoration: InputDecoration(
                                hintText: 'Search items...',
                                prefixIcon: const Icon(Icons.search),
                                filled: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),

                          Expanded(
                            child: filteredItems.isEmpty
                                ? Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          EneftyIcons.search_normal_outline,
                                          size: 64,
                                          color: Theme.of(
                                            context,
                                          ).hintColor.withOpacity(0.3),
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          'No items found',
                                          style: TextStyle(
                                            color: Theme.of(context).hintColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : ListView.separated(
                                    controller: scrollController,
                                    padding: const EdgeInsets.all(16),
                                    itemCount: filteredItems.length,
                                    separatorBuilder: (context, index) =>
                                        const SizedBox(height: 12),
                                    itemBuilder: (context, index) {
                                      final item = filteredItems[index];

                                      // Display stock: original stock + old invoice quantity - current selected quantity
                                      int displayStock = item.stock;
                                      if (isEditing) {
                                        final originalItem = widget
                                            .invoice!
                                            .items
                                            .firstWhere(
                                              (oi) =>
                                                  oi.inventoryItemId == item.id,
                                              orElse: () => InvoiceItem(
                                                invoiceId: 0,
                                                inventoryItemId: 0,
                                                title: '',
                                                quantity: 0,
                                                price: 0,
                                                costPrice: 0,
                                              ),
                                            );
                                        displayStock += originalItem.quantity;
                                      }

                                      final currentSelected = _selectedItems
                                          .firstWhere(
                                            (si) =>
                                                si.inventoryItemId == item.id,
                                            orElse: () => InvoiceItem(
                                              invoiceId: 0,
                                              inventoryItemId: 0,
                                              title: '',
                                              quantity: 0,
                                              price: 0,
                                              costPrice: 0,
                                            ),
                                          );
                                      displayStock -= currentSelected.quantity;

                                      final canAdd = displayStock > 0;

                                      return Card(
                                        margin: EdgeInsets.zero,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          side: BorderSide(
                                            color: Theme.of(
                                              context,
                                            ).dividerColor.withOpacity(0.1),
                                            width: 1,
                                          ),
                                        ),
                                        child: InkWell(
                                          onTap: !canAdd
                                              ? null
                                              : () {
                                                  _addItemToInvoice(item);
                                                  Navigator.pop(context);
                                                },
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(16.0),
                                            child: Row(
                                              children: [
                                                Container(
                                                  width: 44,
                                                  height: 44,
                                                  decoration: BoxDecoration(
                                                    color: AppColors.primary
                                                        .withOpacity(0.1),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          12,
                                                        ),
                                                  ),
                                                  child: const Icon(
                                                    EneftyIcons
                                                        .forward_item_outline,
                                                    color: AppColors.primary,
                                                    size: 20,
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        item.title,
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        'Stock: $displayStock',
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .bodySmall
                                                            ?.copyWith(
                                                              color: Theme.of(
                                                                context,
                                                              ).hintColor,
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.end,
                                                  children: [
                                                    Text(
                                                      'Rs. ${CurrencyFormatter.format(item.sellPrice)}',
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color:
                                                            AppColors.primary,
                                                      ),
                                                    ),
                                                    if (!canAdd)
                                                      const Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                              top: 4,
                                                            ),
                                                        child: Text(
                                                          'OUT OF STOCK',
                                                          style: TextStyle(
                                                            fontSize: 9,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color:
                                                                AppColors.error,
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      );
                    },
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return StatusBarWrapper(
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditing ? 'Edit Invoice' : 'Create Invoice'),
          actions: [
            TextButton(
              onPressed: _isLoading ? null : _saveInvoice,
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      isEditing ? 'Update' : 'Save',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextFormField(
                  controller: _customerNameController,
                  decoration: const InputDecoration(
                    labelText: 'Customer Name (Optional)',
                    hintText: 'Enter customer name',
                    prefixIcon: Icon(
                      FluentSystemIcons.ic_fluent_person_regular,
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Invoice Items',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _showItemSelectionSheet,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Item'),
                      style: TextButton.styleFrom(
                        backgroundColor: AppColors.primary.withOpacity(0.1),
                        foregroundColor: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: _selectedItems.isEmpty
                    ? Center(
                        child: Text(
                          'No items added yet',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: Theme.of(context).hintColor),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        itemCount: _selectedItems.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final item = _selectedItems[index];
                          return Card(
                            margin: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: Theme.of(
                                  context,
                                ).dividerColor.withOpacity(0.15),
                                width: 0.6,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      EneftyIcons.shopping_bag_outline,
                                      color: AppColors.primary,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          'Rs. ${CurrencyFormatter.format(item.price)} x ${item.quantity}',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Rs. ${CurrencyFormatter.format(item.price * item.quantity)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      IconButton(
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        icon: const Icon(
                                          EneftyIcons.close_outline,
                                          color: AppColors.error,
                                          size: 20,
                                        ),
                                        onPressed: () =>
                                            _removeOrDecrementItem(index),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),

              // Total Bottom Bar
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 20.0,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      offset: const Offset(0, -4),
                      blurRadius: 16,
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Amount',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        'Rs. ${CurrencyFormatter.format(_totalAmount)}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    super.dispose();
  }
}
