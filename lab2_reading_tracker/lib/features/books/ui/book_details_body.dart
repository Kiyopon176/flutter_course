import 'package:flutter/material.dart';

import '../../../core/widgets/open_link.dart';
import '../models/book.dart';
import '../models/book_details.dart';

/// The nested objects of a work, rendered: description, subjects, the
/// `links` list, plus an https: link to the book page and a mailto: share.
class BookDetailsBody extends StatelessWidget {
  const BookDetailsBody({super.key, required this.book, required this.details});

  final Book book;
  final BookDetails details;

  Uri get _shareByMail => Uri(
    scheme: 'mailto',
    // Built by hand: Uri's queryParameters encode spaces as "+",
    // which mail apps show literally.
    query:
        'subject=${Uri.encodeComponent(book.title)}'
        '&body=${Uri.encodeComponent('Have a look: ${book.webUrl}')}',
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final description = details.description;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (description != null) ...[
          Text('About', style: text.titleMedium),
          const SizedBox(height: 8),
          Text(description),
          const SizedBox(height: 16),
        ],
        if (details.topSubjects.isNotEmpty) ...[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in details.topSubjects) Chip(label: Text(s)),
            ],
          ),
          const SizedBox(height: 16),
        ],
        Text('Links', style: text.titleMedium),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.open_in_browser),
          title: const Text('Open in browser'),
          subtitle: Text('${book.webUrl}'),
          onTap: () => openLink(context, book.webUrl),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.mail_outline),
          title: const Text('Recommend by email'),
          onTap: () => openLink(context, _shareByMail),
        ),
        for (final link in details.links)
          if (link.uri case final uri?)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.link),
              title: Text(link.title),
              subtitle: Text(uri.host),
              onTap: () => openLink(context, uri),
            ),
      ],
    );
  }
}
