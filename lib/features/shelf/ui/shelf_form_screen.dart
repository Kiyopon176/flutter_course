import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_error_text.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/date_form_field.dart';
import '../models/duplicate_entry_exception.dart';
import '../models/reading_status.dart';
import '../models/shelf_entry.dart';
import '../models/shelf_validators.dart';
import '../state/shelf_model.dart';

/// Create and edit, one screen (R24, R25).
///
/// Dirty = the values on screen differ from [initial] (ShelfEntry ==).
/// A dirty form asks before leaving, a clean one does not, and Save never
/// asks: it pops with the entry the server returned.
class ShelfFormScreen extends StatefulWidget {
  const ShelfFormScreen({super.key, required this.initial});

  final ShelfEntry initial;

  @override
  State<ShelfFormScreen> createState() => _ShelfFormScreenState();
}

class _ShelfFormScreenState extends State<ShelfFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers live in State and are disposed with it.
  late final _title = TextEditingController(text: widget.initial.title);
  late final _author = TextEditingController(text: widget.initial.author);
  late final _total = TextEditingController(
    text: widget.initial.totalPages == 0 ? '' : '${widget.initial.totalPages}',
  );
  late final _read = TextEditingController(text: '${widget.initial.pagesRead}');
  late final _review = TextEditingController(text: widget.initial.review);
  late final _started = TextEditingController(
    text: DateFormField.format(widget.initial.startedOn),
  );
  late final _finished = TextEditingController(
    text: switch (widget.initial.finishedOn) {
      final DateTime d => DateFormField.format(d),
      null => '',
    },
  );

  late ReadingStatus _status = widget.initial.status;
  late int? _rating = widget.initial.rating;
  late DateTime _startedOn = widget.initial.startedOn;
  late DateTime? _finishedOn = widget.initial.finishedOn;

  bool _saving = false;
  String? _error;

  ShelfEntry _draft() {
    final review = _review.text.trim();
    return widget.initial.copyWith(
      title: _title.text.trim(),
      author: _author.text.trim(),
      status: _status,
      totalPages: int.tryParse(_total.text.trim()) ?? 0,
      pagesRead: int.tryParse(_read.text.trim()) ?? 0,
      rating: () => _rating,
      review: () => review.isEmpty ? null : review,
      startedOn: _startedOn,
      finishedOn: () => _finishedOn,
    );
  }

  bool get _dirty => _draft() != widget.initial;

  Future<void> _onPop(bool didPop, ShelfEntry? result) async {
    if (didPop) return; // Clean form, or Save popped with the result.
    final leave = await confirm(
      context,
      title: 'Discard changes?',
      message: 'What you typed on this screen will be lost.',
      yes: 'Discard',
    );
    if (leave && mounted) Navigator.pop(context);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await context.read<ShelfModel>().save(_draft());
      if (!mounted) return;
      Navigator.pop(context, saved); // pop, not maybePop: Save never asks.
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = apiErrorText(e));
    } on DuplicateEntryException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    for (final c in [_title, _author, _total, _read, _review]) {
      c.dispose();
    }
    _started.dispose();
    _finished.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return PopScope<ShelfEntry>(
      canPop: !_dirty || _saving,
      onPopInvokedWithResult: _onPop,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.initial.isNew ? 'Add to shelf' : 'Edit entry'),
        ),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: () => setState(() {}), // re-evaluates _dirty
          child: ListView(
            padding: const EdgeInsets.all(16),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              ..._fields(),
              const SizedBox(height: 24),
              if (error != null) ...[
                Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                const SizedBox(height: 8),
              ],
              BusyButton(busy: _saving, onPressed: _save, label: 'Save'),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _fields() => [
    _text(_title, 'Title', (v) => ShelfValidators.required(v, 'title')),
    _text(_author, 'Author', (v) => ShelfValidators.required(v, 'author')),
    DropdownButtonFormField<ReadingStatus>(
      initialValue: _status,
      decoration: const InputDecoration(labelText: 'Status'),
      items: [
        for (final s in ReadingStatus.values)
          DropdownMenuItem(value: s, child: Text(s.label)),
      ],
      onChanged: (s) => setState(() => _status = s ?? _status),
    ),
    _text(_total, 'Total pages', ShelfValidators.totalPages, number: true),
    _text(
      _read,
      'Pages read',
      (v) => ShelfValidators.pagesRead(v, totalPages: _total.text),
      number: true,
    ),
    DropdownButtonFormField<int?>(
      initialValue: _rating,
      decoration: const InputDecoration(labelText: 'Rating'),
      items: [
        const DropdownMenuItem(child: Text('Not rated')),
        for (var stars = 1; stars <= 5; stars++)
          DropdownMenuItem(value: stars, child: Text('★' * stars)),
      ],
      onChanged: (r) => setState(() => _rating = r),
    ),
    DateFormField(
      controller: _started,
      label: 'Started on',
      value: _startedOn,
      onPicked: (d) => setState(() => _startedOn = d ?? _startedOn),
    ),
    DateFormField(
      controller: _finished,
      label: 'Finished on',
      value: _finishedOn,
      optional: true,
      onPicked: (d) => setState(() => _finishedOn = d),
      validator: (_) => ShelfValidators.finishedOn(
        _finishedOn,
        started: _startedOn,
        status: _status,
      ),
    ),
    TextFormField(
      controller: _review,
      decoration: const InputDecoration(labelText: 'Review (optional)'),
      minLines: 2,
      maxLines: 5,
      textInputAction: TextInputAction.done,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    ),
  ];

  Widget _text(
    TextEditingController controller,
    String label,
    FormFieldValidator<String> validator, {
    bool number = false,
  }) => TextFormField(
    controller: controller,
    validator: validator,
    decoration: InputDecoration(labelText: label),
    keyboardType: number ? TextInputType.number : TextInputType.text,
    textInputAction: TextInputAction.next,
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
  );
}
