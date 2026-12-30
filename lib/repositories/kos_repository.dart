import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';

/// Repository untuk membaca data kos dari Supabase.
class KosRepository {
  KosRepository({SupabaseClient? client}) : _client = client;

  final SupabaseClient? _client;

  SupabaseClient get _supabase => _client ?? Supabase.instance.client;

  /// Mengambil daftar kos publik dengan urutan bawaan yang deterministik:
  /// tersedia (`available_rooms > 0`) di atas, terbaru diperbarui, lalu `id` naik.
  Future<List<Kos>> fetchPublicKos() async {
    final response = await _supabase
        .from('kos')
        .select()
        .order('updated_at', ascending: false)
        .order('id', ascending: true);

    final items = (response as List<dynamic>)
        .map((row) => Kos.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();

    return sortPublicKos(items);
  }

  /// Mengurutkan daftar kos secara deterministik:
  /// 1. Kos tersedia (`!isFull`) di atas kos penuh (`isFull`)
  /// 2. `updatedAt` terbaru di atas
  /// 3. `id` menaik sebagai tie-breaker
  static List<Kos> sortPublicKos(List<Kos> items) {
    final sorted = List<Kos>.from(items);
    sorted.sort((a, b) {
      if (a.isFull != b.isFull) {
        return a.isFull ? 1 : -1;
      }
      final aUpdated = a.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bUpdated = b.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final dateCompare = bUpdated.compareTo(aUpdated);
      if (dateCompare != 0) {
        return dateCompare;
      }
      return a.id.compareTo(b.id);
    });
    return sorted;
  }
}
