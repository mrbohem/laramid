import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/medicine_controller.dart';
import '../models/medicine.dart';
import '../models/variant.dart';

class AddMedicineScreen extends StatefulWidget {
  const AddMedicineScreen({super.key});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final controller = Get.find<MedicineController>();

  // Medicine fields
  final _nameController = TextEditingController();
  final _genericNameController = TextEditingController();
  final _manufacturerController = TextEditingController();
  final _categoryController = TextEditingController();
  final _descriptionController = TextEditingController();

  // Variant list
  final List<VariantFormData> _variants = [VariantFormData()];

  @override
  void dispose() {
    _nameController.dispose();
    _genericNameController.dispose();
    _manufacturerController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _addVariant() {
    setState(() {
      _variants.add(VariantFormData());
    });
  }

  void _removeVariant(int index) {
    if (_variants.length > 1) {
      setState(() {
        _variants.removeAt(index);
      });
    }
  }

  Future<void> _saveMedicine() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validate at least one variant
    if (_variants.isEmpty) {
      Get.snackbar(
        'Error',
        'Please add at least one variant',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Create medicine object
    final medicine = Medicine(
      id: 0, // Will be set by backend
      name: _nameController.text.trim(),
      genericName: _genericNameController.text.trim().isEmpty
          ? null
          : _genericNameController.text.trim(),
      manufacturer: _manufacturerController.text.trim().isEmpty
          ? null
          : _manufacturerController.text.trim(),
      category: _categoryController.text.trim().isEmpty
          ? null
          : _categoryController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      variants: _variants.map((v) => v.toVariant()).toList(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final success = await controller.createMedicine(medicine);
    if (success) {
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Medicine'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Medicine Information Section
            Text(
              'Medicine Information',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Medicine Name *',
                hintText: 'e.g., Dolo',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.medication),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter medicine name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _genericNameController,
              decoration: const InputDecoration(
                labelText: 'Generic Name',
                hintText: 'e.g., Paracetamol',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.science),
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _manufacturerController,
              decoration: const InputDecoration(
                labelText: 'Manufacturer',
                hintText: 'e.g., Micro Labs',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.factory),
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _categoryController,
              decoration: const InputDecoration(
                labelText: 'Category',
                hintText: 'e.g., Analgesic',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Brief description of the medicine',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),

            // Variants Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dosage Variants',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: _addVariant,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Variant'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Add different dosages and forms (e.g., 500mg Tablet, 650mg Tablet)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            const SizedBox(height: 16),

            // Variant Forms
            ..._variants.asMap().entries.map((entry) {
              final index = entry.key;
              final variant = entry.value;

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Variant ${index + 1}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (_variants.length > 1)
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _removeVariant(index),
                              color: theme.colorScheme.error,
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: variant.strengthAmountController,
                              decoration: const InputDecoration(
                                labelText: 'Strength *',
                                hintText: '500',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Required';
                                }
                                if (double.tryParse(value) == null) {
                                  return 'Invalid';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: variant.strengthUnit,
                              decoration: const InputDecoration(
                                labelText: 'Unit *',
                                border: OutlineInputBorder(),
                              ),
                              items: ['mg', 'g', 'ml', 'l', 'IU']
                                  .map((unit) => DropdownMenuItem(
                                        value: unit,
                                        child: Text(unit),
                                      ))
                                  .toList(),
                              onChanged: (value) {
                                setState(() {
                                  variant.strengthUnit = value!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      DropdownButtonFormField<String>(
                        value: variant.form,
                        decoration: const InputDecoration(
                          labelText: 'Form *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.medical_services),
                        ),
                        items: [
                          'Tablet',
                          'Capsule',
                          'Syrup',
                          'Injection',
                          'Cream',
                          'Ointment',
                          'Drops',
                          'Inhaler'
                        ]
                            .map((form) => DropdownMenuItem(
                                  value: form,
                                  child: Text(form),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            variant.form = value!;
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: variant.priceController,
                        decoration: const InputDecoration(
                          labelText: 'Price *',
                          hintText: '5.00',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.currency_rupee),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter price';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Invalid price';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: variant.packagingController,
                        decoration: const InputDecoration(
                          labelText: 'Packaging',
                          hintText: 'e.g., 10 tablets per strip',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.inventory_2),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 24),

            // Save Button
            Obx(() => FilledButton(
                  onPressed: controller.isLoading.value ? null : _saveMedicine,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                  child: controller.isLoading.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save Medicine'),
                )),
          ],
        ),
      ),
    );
  }
}

// Helper class to manage variant form data
class VariantFormData {
  final TextEditingController strengthAmountController;
  final TextEditingController priceController;
  final TextEditingController packagingController;
  String strengthUnit;
  String form;

  VariantFormData()
      : strengthAmountController = TextEditingController(),
        priceController = TextEditingController(),
        packagingController = TextEditingController(),
        strengthUnit = 'mg',
        form = 'Tablet';

  Variant toVariant() {
    return Variant(
      id: 0,
      medicineId: 0,
      strengthAmount: double.parse(strengthAmountController.text),
      strengthUnit: strengthUnit,
      form: form,
      price: double.parse(priceController.text),
      sku: '',
      packaging: packagingController.text.trim().isEmpty
          ? null
          : packagingController.text.trim(),
      isActive: true,
      displayName: '',
      availableStock: 0,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  void dispose() {
    strengthAmountController.dispose();
    priceController.dispose();
    packagingController.dispose();
  }
}
