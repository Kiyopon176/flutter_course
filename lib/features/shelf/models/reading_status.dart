/// Where a book is on the shelf. [wire] is what goes to the server.
enum ReadingStatus {
  wantToRead('want', 'Want to read'),
  reading('reading', 'Reading'),
  finished('finished', 'Finished');

  const ReadingStatus(this.wire, this.label);

  final String wire;
  final String label;

  /// null for a value the server should never send.
  static ReadingStatus? fromWire(String wire) =>
      values.where((s) => s.wire == wire).firstOrNull;
}
