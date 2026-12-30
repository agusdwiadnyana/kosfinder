/// Model data untuk entitas kos pada KosFinder v1.
class Kos {
  const Kos({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.area,
    required this.address,
    required this.category,
    required this.pricePerMonth,
    required this.totalRooms,
    required this.availableRooms,
    required this.facilities,
    required this.whatsapp,
    this.photoUrl,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String name;
  final String area;
  final String address;
  final String category;
  final int pricePerMonth;
  final int totalRooms;
  final int availableRooms;
  final List<String> facilities;
  final String whatsapp;
  final String? photoUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Bernilai true jika tidak ada kamar tersisa (`availableRooms <= 0`).
  bool get isFull => availableRooms <= 0;

  /// Nomor WhatsApp dalam format internasional `628...`.
  String get normalizedWhatsapp => normalizeWhatsapp(whatsapp);

  /// Tautan WhatsApp siap buka via `url_launcher`.
  Uri get whatsappUri => Uri.parse('https://wa.me/$normalizedWhatsapp');

  /// Tautan telepon siap buka via `url_launcher`.
  Uri get phoneUri => Uri.parse('tel:$normalizedWhatsapp');

  /// Menormalisasi nomor `08...` (atau `+628...`) menjadi `628...`.
  static String normalizeWhatsapp(String raw) {
    final digitsOnly = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.startsWith('62')) {
      return digitsOnly;
    }
    if (digitsOnly.startsWith('0')) {
      return '62${digitsOnly.substring(1)}';
    }
    return digitsOnly;
  }

  factory Kos.fromJson(Map<String, dynamic> json) {
    final rawPhoto = json['photo_url']?.toString().trim();
    return Kos(
      id: json['id']?.toString() ?? '',
      ownerId: json['owner_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      area: json['area']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Campur',
      pricePerMonth: (json['price_per_month'] as num?)?.toInt() ?? 0,
      totalRooms: (json['total_rooms'] as num?)?.toInt() ?? 0,
      availableRooms: (json['available_rooms'] as num?)?.toInt() ?? 0,
      facilities: (json['facilities'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      whatsapp: json['whatsapp']?.toString() ?? '',
      photoUrl: (rawPhoto == null || rawPhoto.isEmpty) ? null : rawPhoto,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'area': area,
      'address': address,
      'category': category,
      'price_per_month': pricePerMonth,
      'total_rooms': totalRooms,
      'available_rooms': availableRooms,
      'facilities': facilities,
      'whatsapp': whatsapp,
      'photo_url': photoUrl,
    };
  }

  Kos copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? area,
    String? address,
    String? category,
    int? pricePerMonth,
    int? totalRooms,
    int? availableRooms,
    List<String>? facilities,
    String? whatsapp,
    String? photoUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Kos(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      area: area ?? this.area,
      address: address ?? this.address,
      category: category ?? this.category,
      pricePerMonth: pricePerMonth ?? this.pricePerMonth,
      totalRooms: totalRooms ?? this.totalRooms,
      availableRooms: availableRooms ?? this.availableRooms,
      facilities: facilities ?? this.facilities,
      whatsapp: whatsapp ?? this.whatsapp,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
