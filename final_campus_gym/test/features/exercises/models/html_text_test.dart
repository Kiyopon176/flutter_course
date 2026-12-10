import 'package:campus_gym/features/exercises/models/html_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('paragraphs become lines, list items become bullets', () {
    expect(
      htmlToText('<p>Stand.</p><ol><li>Bend.</li><li>Lift.</li></ol>'),
      'Stand.\n• Bend.\n• Lift.',
    );
  });

  test('entities are decoded and blank lines dropped', () {
    expect(
      htmlToText('<p>Sets &amp; reps&nbsp;</p>\n\n<p></p>'),
      'Sets & reps',
    );
  });
}
