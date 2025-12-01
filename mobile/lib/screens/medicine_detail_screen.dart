import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../models/medicine.dart';
import '../controllers/medicine_controller.dart';
import 'edit_medicine_screen.dart';
import 'manage_batches_screen.dart';
import 'edit_variant_screen.dart';

class MedicineDetailScreen extends StatefulWidget {
  final Medicine medicine;

  const MedicineDetailScreen({super.key, required this.medicine});

  @override
  State<MedicineDetailScreen> createState() => _MedicineDetailScreenState();
}

class _MedicineDetailScreenState extends State<MedicineDetailScreen> {
  final controller = Get.find<MedicineController>();

  void _refreshMedicine() {
    controller.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.medicine.name),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Get.to(() => EditMedicineScreen(medicine: widget.medicine))?.then(
                (_) {
                  _refreshMedicine();
                },
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Medicine Info Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Icon(
                          Icons.medication,
                          size: 32,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.medicine.name,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (widget.medicine.genericName != null)
                              Text(
                                widget.medicine.genericName!,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: theme.colorScheme.outline,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),

                  if (widget.medicine.manufacturer != null)
                    _InfoRow(
                      icon: Icons.factory,
                      label: 'Manufacturer',
                      value: widget.medicine.manufacturer!,
                    ),
                  if (widget.medicine.category != null)
                    _InfoRow(
                      icon: Icons.category,
                      label: 'Category',
                      value: widget.medicine.category!,
                    ),
                  if (widget.medicine.description != null) ...[
                    const SizedBox(height: 8),
                    _InfoRow(
                      icon: Icons.description,
                      label: 'Description',
                      value: widget.medicine.description!,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Variants Section
          Text(
            'Available Variants',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          if (widget.medicine.variants.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Text(
                    'No variants available',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ),
              ),
            )
          else
            ...widget.medicine.variants.map((variant) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.secondaryContainer,
                    child: Icon(
                      _getFormIcon(variant.form),
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                  title: Text(
                    variant.displayName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('SKU: ${variant.sku}'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${variant.price.toStringAsFixed(2)}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: variant.availableStock > 0
                              ? theme.colorScheme.tertiaryContainer
                              : theme.colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Stock: ${variant.availableStock}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: variant.availableStock > 0
                                ? theme.colorScheme.onTertiaryContainer
                                : theme.colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (variant.packaging != null)
                            _InfoRow(
                              icon: Icons.inventory_2,
                              label: 'Packaging',
                              value: variant.packaging!,
                            ),
                          _InfoRow(
                            icon: Icons.toggle_on,
                            label: 'Status',
                            value: variant.isActive ? 'Active' : 'Inactive',
                          ),
                          const SizedBox(height: 16),

                          // Edit Variant Button
                          Center(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Get.to(
                                  () => EditVariantScreen(
                                    variant: variant,
                                    medicineName: widget.medicine.name,
                                    onUpdated: _refreshMedicine,
                                  ),
                                )?.then((_) {
                                  _refreshMedicine();
                                });
                              },
                              icon: const Icon(Icons.edit, size: 18),
                              label: const Text('Edit Variant Details'),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Batches Section
                          if (variant.batches.isNotEmpty) ...[
                            const Divider(),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Inventory Batches',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () {
                                    Get.to(
                                      () => ManageBatchesScreen(
                                        variant: variant,
                                        medicineName: widget.medicine.name,
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.add, size: 18),
                                  label: const Text('Add Batch'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ...variant.batches.map((batch) {
                              final dateFormat = DateFormat('dd MMM yyyy');
                              final expiryColor = _getExpiryColor(
                                batch.expiryStatus,
                                theme,
                              );

                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: theme
                                      .colorScheme
                                      .surfaceContainerHighest
                                      .withOpacity(0.5),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: expiryColor.withOpacity(0.3),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Batch: ${batch.batchNumber}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: expiryColor,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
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
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'Qty: ${batch.remainingQuantity}/${batch.quantity}',
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ),
                                        Text(
                                          'Exp: ${dateFormat.format(batch.expiryDate)}',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                    if (batch.daysUntilExpiry >= 0)
                                      Text(
                                        '${batch.daysUntilExpiry} days until expiry',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: theme.colorScheme.outline,
                                            ),
                                      ),
                                  ],
                                ),
                              );
                            }),
                          ] else ...[
                            const Divider(),
                            const SizedBox(height: 16),
                            Center(
                              child: Column(
                                children: [
                                  Text(
                                    'No batches available',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.outline,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  FilledButton.icon(
                                    onPressed: () {
                                      Get.to(
                                        () => ManageBatchesScreen(
                                          variant: variant,
                                          medicineName: widget.medicine.name,
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.add),
                                    label: const Text('Add First Batch'),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  IconData _getFormIcon(String form) {
    switch (form.toLowerCase()) {
      case 'tablet':
        return Icons.medication;
      case 'capsule':
        return Icons.medication_liquid;
      case 'syrup':
        return Icons.local_drink;
      case 'injection':
        return Icons.vaccines;
      case 'cream':
      case 'ointment':
        return Icons.healing;
      case 'drops':
        return Icons.water_drop;
      case 'inhaler':
        return Icons.air;
      default:
        return Icons.medical_services;
    }
  }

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
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.outline,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(value, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
