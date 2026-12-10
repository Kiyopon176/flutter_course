import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book_subject.dart';
import '../state/books_model.dart';

/// The search field and the subject chips.
///
/// Typing is debounced: one request 500 ms after the last key, not one per
/// key. Done on the keyboard searches at once (R22).
class BooksSearchBar extends StatefulWidget {
  const BooksSearchBar({super.key});

  static const debounce = Duration(milliseconds: 500);

  @override
  State<BooksSearchBar> createState() => _BooksSearchBarState();
}

class _BooksSearchBarState extends State<BooksSearchBar> {
  late final _controller = TextEditingController(
    text: context.read<BooksModel>().query,
  );
  Timer? _debounce;

  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(BooksSearchBar.debounce, () => _search(text));
  }

  void _search(String text) {
    _debounce?.cancel();
    final model = context.read<BooksModel>();
    if (text.trim() == model.query) return; // Nothing new to ask.
    unawaited(model.search(text));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = context.select<BooksModel, BookSubject>((m) => m.subject);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Column(
        children: [
          TextField(
            controller: _controller,
            onChanged: _onChanged,
            onSubmitted: _search,
            textInputAction: TextInputAction.search,
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            decoration: const InputDecoration(
              hintText: 'Title or author',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final subject in BookSubject.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(subject.label),
                      selected: subject == selected,
                      onSelected: (_) => unawaited(
                        context.read<BooksModel>().selectSubject(subject),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
