import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/food_item.dart';

/// Shows the add/edit dialog. Returns the new or edited item,
/// or null if the user cancelled.
Future<FoodItem?> showFoodItemDialog(
  BuildContext context, {
  FoodItem? existingItem,
}) {
  return showDialog<FoodItem>(
    context: context,
    builder: (_) => FoodItemDialog(existingItem: existingItem),
  );
}

/// Form for a food item's name and cost, with validation.
class FoodItemDialog extends StatefulWidget {
  const FoodItemDialog({super.key, this.existingItem});

  /// When set, the dialog edits this item instead of creating a new one.
  final FoodItem? existingItem;

  @override
  State<FoodItemDialog> createState() => _FoodItemDialogState();
}

class _FoodItemDialogState extends State<FoodItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController =
      TextEditingController(text: widget.existingItem?.name ?? '');
  late final TextEditingController _costController = TextEditingController(
      text: widget.existingItem?.cost.toStringAsFixed(2) ?? '');

  bool get _isEditing => widget.existingItem != null;

  @override
  void dispose() {
    _nameController.dispose();
    _costController.dispose();
    super.dispose();
  }

  /// Validates the form and closes the dialog with the resulting item.
  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final item = FoodItem(
      id: widget.existingItem?.id,
      name: _nameController.text.trim(),
      cost: double.parse(_costController.text.trim()),
    );
    Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit food item' : 'Add food item'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Item name'),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Please enter a name'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _costController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              decoration: const InputDecoration(
                labelText: 'Cost',
                prefixText: '\$ ',
              ),
              validator: (value) {
                final cost = double.tryParse(value?.trim() ?? '');
                if (cost == null) return 'Enter a valid cost';
                if (cost <= 0) return 'Cost must be greater than 0';
                return null;
              },
              onFieldSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(_isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
