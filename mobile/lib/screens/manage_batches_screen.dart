import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/variant.dart';
import '../models/batch.dart';
import '../services/api_service.dart';
import 'package:intl/intl.dart';

class ManageBatchesScreen extends StatefulWidget {
  final Variant variant;
  final String medicineName;

  const ManageBatchesScreen({
    super.key,
    required this.variant,
    required this.medicineName,
  });

  @override
  State<ManageBatchesScreen> createState() => _ManageBatchesScreenState();
}

class _ManageBatchesScreenState extends State<ManageBatchesScreen> {
  final _apiService = ApiService();
  bool _isLoading = false;
  List<Batch> _batches = [];

  @override
  void initState() {
    super.initState();
    _batches = List.from(widget.variant.batches);
  }

  Future<void> _addBatch() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) =>
          _BatchFormDialog(variantName: widget.variant.displayName),
    );

    if (result != null) {
      setState(() => _isLoading = true);
      try {
        final newBatch = await _apiService.addBatch(widget.variant.id, result);
        setState(() {
          _batches.add(newBatch);
          _isLoading = false;
        });
        Get.snackbar(
          'Success',
          'Batch added successfully',
          snackPosition: SnackPosition.BOTTOM,
        );
      } catch (e) {
        setState(() => _isLoading = false);
        Get.snackbar(
          'Error',
          'Failed to add batch: $e',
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
            const Text('Manage Batches', style: TextStyle(fontSize: 18)),
            Text(
              '${widget.medicineName} - ${widget.variant.displayName}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _batches.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 64,
                    color: theme.colorScheme.outline,
                  ),
                  const SizedBox(height: 16),
                  Text('No batches yet', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                    'Add your first batch to track inventory',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _batches.length,
              itemBuilder: (context, index) {
                final batch = _batches[index];
                return _BatchCard(batch: batch);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addBatch,
        icon: const Icon(Icons.add),
        label: const Text('Add Batch'),
      ),
    );
  }
}

class _BatchCard extends StatelessWidget {
  final Batch batch;

  const _BatchCard({required this.batch});

  Color _getExpiryColor(String status, ThemeData theme) {
    switch (status) {
      case 'expired':
        return theme.colorScheme.error;
      case 'expiring_soon':
        return Colors.orange;
      case 'warning':
        return Colors.amber;
      default:
        return Colors.green;
    }
  }

  String _getExpiryLabel(String status) {
    switch (status) {
      case 'expired':
        return 'EXPIRED';
      case 'expiring_soon':
        return 'EXPIRING SOON';
      case 'warning':
        return 'WARNING';
      default:
        return 'GOOD';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd MMM yyyy');
    final expiryColor = _getExpiryColor(batch.expiryStatus, theme);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Batch: ${batch.batchNumber}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: expiryColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getExpiryLabel(batch.expiryStatus),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _InfoItem(
                    icon: Icons.inventory,
                    label: 'Quantity',
                    value: '${batch.remainingQuantity}/${batch.quantity}',
                  ),
                ),
                Expanded(
                  child: _InfoItem(
                    icon: Icons.calendar_today,
                    label: 'Expiry',
                    value: dateFormat.format(batch.expiryDate),
                  ),
                ),
              ],
            ),
            if (batch.daysUntilExpiry >= 0) ...[
              const SizedBox(height: 8),
              Text(
                '${batch.daysUntilExpiry} days until expiry',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            ],
            if (batch.purchasePrice != null) ...[
              const SizedBox(height: 8),
              Text(
                'Purchase Price: ₹${batch.purchasePrice!.toStringAsFixed(2)}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 16, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BatchFormDialog extends StatefulWidget {
  final String variantName;

  const _BatchFormDialog({required this.variantName});

  @override
  State<_BatchFormDialog> createState() => _BatchFormDialogState();
}

class _BatchFormDialogState extends State<_BatchFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _batchNumberController = TextEditingController();
  final _quantityController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  DateTime? _expiryDate;
  DateTime? _manufacturingDate;

  @override
  void dispose() {
    _batchNumberController.dispose();
    _quantityController.dispose();
    _purchasePriceController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isExpiry) async {
    final initialDate = DateTime.now();
    final firstDate = isExpiry ? DateTime.now() : DateTime(2020);
    final lastDate = DateTime(2030);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked != null) {
      setState(() {
        if (isExpiry) {
          _expiryDate = picked;
        } else {
          _manufacturingDate = picked;
        }
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_expiryDate == null) {
      Get.snackbar('Error', 'Please select expiry date');
      return;
    }

    final data = {
      'batch_number': _batchNumberController.text.trim(),
      'quantity': int.parse(_quantityController.text.trim()),
      'expiry_date': DateFormat('yyyy-MM-dd').format(_expiryDate!),
      if (_manufacturingDate != null)
        'manufacturing_date': DateFormat(
          'yyyy-MM-dd',
        ).format(_manufacturingDate!),
      if (_purchasePriceController.text.trim().isNotEmpty)
        'purchase_price': double.parse(_purchasePriceController.text.trim()),
    };

    Navigator.of(context).pop(data);
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');

    return AlertDialog(
      title: Text('Add Batch - ${widget.variantName}'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _batchNumberController,
                decoration: const InputDecoration(
                  labelText: 'Batch Number *',
                  hintText: 'e.g., BATCH001',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter batch number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _quantityController,
                decoration: const InputDecoration(
                  labelText: 'Quantity *',
                  hintText: 'e.g., 100',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter quantity';
                  }
                  if (int.tryParse(value) == null || int.parse(value) <= 0) {
                    return 'Please enter valid quantity';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _selectDate(context, true),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Expiry Date *',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _expiryDate == null
                        ? 'Select date'
                        : dateFormat.format(_expiryDate!),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _selectDate(context, false),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Manufacturing Date',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _manufacturingDate == null
                        ? 'Select date (optional)'
                        : dateFormat.format(_manufacturingDate!),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _purchasePriceController,
                decoration: const InputDecoration(
                  labelText: 'Purchase Price',
                  hintText: 'e.g., 50.00',
                  border: OutlineInputBorder(),
                  prefixText: '₹ ',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value != null && value.trim().isNotEmpty) {
                    if (double.tryParse(value) == null) {
                      return 'Please enter valid price';
                    }
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Add Batch')),
      ],
    );
  }
}
