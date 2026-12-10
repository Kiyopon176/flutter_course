import 'package:flutter/material.dart';

/// A read-only text field that opens showDatePicker (R24). The keyboard
/// never appears; the date is only ever picked, so it is always valid.
class DateFormField extends StatelessWidget {
  const DateFormField({
    super.key,
    required this.controller,
    required this.label,
    required this.value,
    required this.onPicked,
    this.validator,
    this.optional = false,
  });

  final TextEditingController controller;
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onPicked;
  final FormFieldValidator<String>? validator;
  final bool optional;

  static String format(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );
    if (picked == null) return; // Cancel keeps the old value.
    controller.text = format(picked);
    onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: () => _pick(context),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: optional && value != null
            ? IconButton(
                tooltip: 'Clear',
                icon: const Icon(Icons.clear),
                onPressed: () {
                  controller.clear();
                  onPicked(null);
                },
              )
            : const Icon(Icons.calendar_today),
      ),
    );
  }
}
