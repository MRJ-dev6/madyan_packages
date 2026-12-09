/// One row of content the host app already downloaded and stored.
class QfOfflineRow {
  const QfOfflineRow({
    required this.text,
    required this.start,
    required this.end,
  });

  final String text;

  /// First and last verse id this row covers (one row can cover a range).
  final int start;
  final int end;
}

/// What [QfClient] needs from a host app's offline store. The client never
/// opens files or databases itself: the app owns that, and answers here.
abstract class QfOfflineStore {
  /// Whether the given group ('tafsirs' / 'translations') and edition are
  /// downloaded on this device.
  bool isDownloaded(String group, int editionId);

  /// The stored row for one verse, or null when it is not there.
  Future<QfOfflineRow?> rowFor(String group, int editionId, int verseId);

  /// Flat verse id for a (surah, ayah) pair.
  int verseIdOf(int surah, int ayah);

  /// 'surah:ayah' for a flat verse id.
  String verseKeyOfId(int verseId);
}
