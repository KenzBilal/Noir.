class AlbumSummary {
  const AlbumSummary({
    required this.id,
    required this.title,
    required this.artistName,
    this.coverUrl,
  });

  final String id;
  final String title;
  final String artistName;
  final String? coverUrl;

  factory AlbumSummary.fromJson(Map<String, dynamic> json) {
    final dynamic artistsData = json['artists'];
    String artistName = 'UNKNOWN ARTIST';

    if (artistsData is Map && artistsData['name'] != null) {
      artistName = artistsData['name'].toString();
    }

    return AlbumSummary(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? json['name'] ?? 'UNTITLED').toString(),
      artistName: artistName,
      coverUrl: json['cover_url']?.toString(),
    );
  }
}
