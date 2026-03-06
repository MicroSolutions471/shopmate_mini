import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../widgets/status_bar_wrapper.dart';
import '../widgets/date_picker_theme.dart';
import '../../data/models/inventory_item.dart';
import '../../providers/inventory_provider.dart';

class AddItemScreen extends StatefulWidget {
  final InventoryItem? item;

  const AddItemScreen({super.key, this.item});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descController;
  late TextEditingController _stockController;
  late TextEditingController _supplierController;
  late TextEditingController _expiryController;
  late TextEditingController _costPriceController;
  late TextEditingController _sellPriceController;

  late bool _inStock;
  bool _isLoading = false;

  bool get isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.item?.title ?? '');
    _descController = TextEditingController(
      text: widget.item?.description ?? '',
    );
    _stockController = TextEditingController(
      text: widget.item?.stock.toString() ?? '',
    );
    _supplierController = TextEditingController(
      text: widget.item?.supplier ?? '',
    );
    _expiryController = TextEditingController(text: widget.item?.expiry ?? '');
    _costPriceController = TextEditingController(
      text: widget.item?.costPrice.toString() ?? '',
    );
    _sellPriceController = TextEditingController(
      text: widget.item?.sellPrice.toString() ?? '',
    );
    _inStock = widget.item?.inStock ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _stockController.dispose();
    _supplierController.dispose();
    _expiryController.dispose();
    _costPriceController.dispose();
    _sellPriceController.dispose();
    super.dispose();
  }

  void _saveItem() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final itemData = InventoryItem(
        id: widget.item?.id,
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        stock: int.parse(_stockController.text.trim()),
        supplier: _supplierController.text.trim().isEmpty
            ? null
            : _supplierController.text.trim(),
        expiry: _expiryController.text.trim().isEmpty
            ? null
            : _expiryController.text.trim(),
        costPrice: double.parse(_costPriceController.text.trim()),
        sellPrice: double.parse(_sellPriceController.text.trim()),
        inStock: _inStock,
        updatedAt: isEditing
            ? DateTime.now().toIso8601String()
            : widget.item?.updatedAt,
      );

      final provider = context.read<InventoryProvider>();
      if (isEditing) {
        await provider.updateItem(itemData);
      } else {
        await provider.addItem(itemData);
      }

      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StatusBarWrapper(
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditing ? 'Edit Item' : 'Add New Item'),
          actions: [
            TextButton(
              onPressed: _isLoading ? null : _saveItem,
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
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('Basic Details'),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Item Title*'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _supplierController,
                        decoration: const InputDecoration(
                          labelText: 'Supplier',
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _expiryController,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Expiry Date',
                          hintText: 'Select Date',
                          prefixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2050),
                            builder: datePickerTheme,
                          );
                          if (date != null) {
                            setState(() {
                              _expiryController.text = DateFormat(
                                'dd/MM/yyyy',
                              ).format(date);
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),
                _buildSectionTitle('Pricing & Stock'),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _costPriceController,
                        decoration: const InputDecoration(
                          labelText: 'Cost Price*',
                          prefixText: 'Rs. ',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (value) =>
                            value == null ||
                                value.trim().isEmpty ||
                                double.tryParse(value) == null
                            ? 'Invalid'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _sellPriceController,
                        decoration: const InputDecoration(
                          labelText: 'Sell Price*',
                          prefixText: 'Rs. ',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (value) =>
                            value == null ||
                                value.trim().isEmpty ||
                                double.tryParse(value) == null
                            ? 'Invalid'
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _stockController,
                        decoration: InputDecoration(
                          labelText: isEditing
                              ? 'Update Stock*'
                              : 'Initial Stock*',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) =>
                            value == null ||
                                value.trim().isEmpty ||
                                int.tryParse(value) == null
                            ? 'Invalid'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 0,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).inputDecorationTheme.fillColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color:
                                Theme.of(context)
                                    .inputDecorationTheme
                                    .enabledBorder
                                    ?.borderSide
                                    .color ??
                                Theme.of(context).dividerColor.withOpacity(0.1),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                'Available',
                                style: Theme.of(context).textTheme.titleSmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Switch(
                              value: _inStock,
                              onChanged: (val) {
                                setState(() => _inStock = val);
                              },
                              activeColor: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (isEditing && widget.item?.updatedAt != null) ...[
                  const SizedBox(height: 32),
                  Center(
                    child: Text(
                      "Last updated: ${DateFormat('MMM dd, yyyy HH:mm').format(DateTime.parse(widget.item!.updatedAt!))}",
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).hintColor,
      ),
    );
  }
}
