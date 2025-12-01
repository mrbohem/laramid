import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/variant.dart';
import '../services/api_service.dart';

class EditVariantScreen extends StatefulWidget {
  final Variant variant;
  final String medicineName;
  final VoidCallback onUpdated;

  const EditVariantScreen({
    super.key,
    required this.variant,
    required this.medicineName,
    required this.onUpdated,
  });

  @override
  State<EditVariantScreen> createState() => _EditVariantScreenState();
}

class _EditVariantScreenState extends State<EditVariantScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();
  bool _isLoading = false;

  late final TextEditingController _strengthController;
  late final TextEditingController _priceController;
  late final TextEditingController _packagingController;
  late String _selectedUnit;
  late String _selectedForm;
  late bool _isActive;

  final List<String> _units = ['mg', 'g', 'ml', 'l', 'IU', '%'];
  final List<String> _forms = [
    'Tablet',
    'Capsule',
    'Syrup',
    'Injection',
    'Cream',
    'Ointment',
    'Drops',
    'Inhaler',
    'Powder',
    'Gel',
  ];

  @override
  void initState() {
    super.initState();
    _strengthController = TextEditingController(
      text: widget.variant.strengthAmount.toString(),
    );
    _priceController = TextEditingController(
      text: widget.variant.price.toString(),
    );
    _packagingController = TextEditingController(
      text: widget.variant.packaging ?? '',
    );
    _selectedUnit = widget.variant.strengthUnit;
    _selectedForm = widget.variant.form;
    _isActive = widget.variant.isActive;
  }

  @override
  void dispose() {
    _strengthController.dispose();
    _priceController.dispose();
    _packagingController.dispose();
    super.dispose();
  }

  Future<void> _updateVariant() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final data = {
        'strength_amount': double.parse(_strengthController.text.trim()),
        'strength_unit': _selectedUnit,
        'form': _selectedForm,
        'price': double.parse(_priceController.text.trim()),
        'packaging': _packagingController.text.trim().isEmpty
            ? null
            : _packagingController.text.trim(),
        'is_active': _isActive,
      };

      await _apiService.updateVariant(widget.variant.id, data);

      setState(() => _isLoading = false);

      Get.snackbar(
        'Success',
        'Variant updated successfully',
        snackPosition: SnackPosition.BOTTOM,
      );

      widget.onUpdated();
      Get.back();
    } catch (e) {
      setState(() => _isLoading = false);
      Get.snackbar(
        'Error',
        'Failed to update variant: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Variant'),
        content: Text(
          'Are you sure you want to delete "${widget.variant.displayName}"? '
          'This will also delete all associated batches. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isLoading = true);
      try {
        await _apiService.deleteVariant(widget.variant.id);

        Get.snackbar(
          'Success',
          'Variant deleted successfully',
          snackPosition: SnackPosition.BOTTOM,
        );

        widget.onUpdated();
        Get.back();
      } catch (e) {
        setState(() => _isLoading = false);
        Get.snackbar(
          'Error',
          'Failed to delete variant: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Edit Variant', style: TextStyle(fontSize: 18)),
            Text(widget.medicineName, style: const TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _confirmDelete,
            tooltip: 'Delete Variant',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Info Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Variant Information',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Current SKU: ${widget.variant.sku}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.outline,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Available Stock: ${widget.variant.availableStock} units',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.outline,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Strength
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _strengthController,
                          decoration: const InputDecoration(
                            labelText: 'Strength Amount *',
                            hintText: 'e.g., 650',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Required';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Invalid number';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedUnit,
                          decoration: const InputDecoration(
                            labelText: 'Unit *',
                            border: OutlineInputBorder(),
                          ),
                          items: _units.map((unit) {
                            return DropdownMenuItem(
                              value: unit,
                              child: Text(unit),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => _selectedUnit = value!);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Form
                  DropdownButtonFormField<String>(
                    value: _selectedForm,
                    decoration: const InputDecoration(
                      labelText: 'Form *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.medical_services),
                    ),
                    items: _forms.map((form) {
                      return DropdownMenuItem(value: form, child: Text(form));
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedForm = value!);
                    },
                  ),
                  const SizedBox(height: 16),

                  // Price
                  TextFormField(
                    controller: _priceController,
                    decoration: const InputDecoration(
                      labelText: 'Price *',
                      hintText: 'e.g., 5.00',
                      border: OutlineInputBorder(),
                      prefixText: '₹ ',
                      prefixIcon: Icon(Icons.currency_rupee),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter price';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Please enter valid price';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Packaging
                  TextFormField(
                    controller: _packagingController,
                    decoration: const InputDecoration(
                      labelText: 'Packaging',
                      hintText: 'e.g., 15 tablets per strip',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.inventory_2),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),

                  // Active Status
                  SwitchListTile(
                    title: const Text('Active Status'),
                    subtitle: Text(
                      _isActive
                          ? 'This variant is active and available'
                          : 'This variant is inactive',
                    ),
                    value: _isActive,
                    onChanged: (value) {
                      setState(() => _isActive = value);
                    },
                  ),
                  const SizedBox(height: 24),

                  // Batches Info
                  if (widget.variant.batches.isNotEmpty)
                    Card(
                      color: theme.colorScheme.secondaryContainer.withOpacity(
                        0.3,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.inventory,
                                  color: theme.colorScheme.secondary,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Inventory Batches',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'This variant has ${widget.variant.batches.length} batch(es). '
                              'Batches are managed separately.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.outline,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Save Button
                  FilledButton(
                    onPressed: _updateVariant,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                    child: const Text('Save Changes'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
    );
  }
}
