/// Data sirkuit dari Jolpica (Ergast) API.
class Circuit {
  final String circuitId;
  final String circuitName;
  final String locality;
  final String country;
  final double lat;
  final double long;
  final String? imageUrl;

  const Circuit({
    required this.circuitId,
    required this.circuitName,
    required this.locality,
    required this.country,
    required this.lat,
    required this.long,
    required this.imageUrl,
  });

  String get location => '$locality, $country';

  /// Membaca satu elemen `CircuitTable.Circuits[i]`.
  factory Circuit.fromJson(Map<String, dynamic> json) {
    final location = json['Location'] as Map<String, dynamic>? ?? {};

    // Koordinat dikirim sebagai String, jadi pakai tryParse (default 0).
    return Circuit(
      circuitId: json['circuitId'] as String? ?? '',
      circuitName: json['circuitName'] as String? ?? '',
      locality: location['locality'] as String? ?? '',
      country: location['country'] as String? ?? '',
      lat: double.tryParse(location['lat']?.toString() ?? '') ?? 0,
      long: double.tryParse(location['long']?.toString() ?? '') ?? 0,
      // Jolpica tidak menyediakan gambar; URL diisi belakangan dari media.json.
      imageUrl: null,
    );
  }

  /// Salinan objek dengan imageUrl baru (objek asli tidak diubah).
  Circuit withImageUrl(String? url) {
    return Circuit(
      circuitId: circuitId,
      circuitName: circuitName,
      locality: locality,
      country: country,
      lat: lat,
      long: long,
      imageUrl: url,
    );
  }
}
