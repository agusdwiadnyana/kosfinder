import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

void main() {
  group('Kos model', () {
    test('fromJson and toJson map fields accurately', () {
      final json = <String, dynamic>{
        'id': 'kos-1',
        'owner_id': 'owner-1',
        'name': 'Kos Melati',
        'area': 'Singaraja',
        'address': 'Jl. Udayana No. 10',
        'category': 'Putri',
        'price_per_month': 750000,
        'total_rooms': 10,
        'available_rooms': 3,
        'facilities': ['WiFi', 'AC'],
        'whatsapp': '081234567890',
        'photo_url': '',
        'created_at': '2026-01-01T00:00:00Z',
        'updated_at': '2026-01-02T00:00:00Z',
      };

      final kos = Kos.fromJson(json);

      expect(kos.id, 'kos-1');
      expect(kos.ownerId, 'owner-1');
      expect(kos.name, 'Kos Melati');
      expect(kos.pricePerMonth, 750000);
      expect(kos.facilities, ['WiFi', 'AC']);
      expect(kos.photoUrl, isNull);
      expect(kos.isFull, isFalse);

      final serialized = kos.toJson();
      expect(serialized['price_per_month'], 750000);
      expect(serialized['available_rooms'], 3);
      expect(serialized['whatsapp'], '081234567890');
    });

    test('isFull returns true when availableRooms is 0', () {
      const kos = Kos(
        id: 'kos-2',
        ownerId: 'owner-1',
        name: 'Kos Penuh',
        area: 'Singaraja',
        address: 'Jl. Ahmad Yani',
        category: 'Putra',
        pricePerMonth: 600000,
        totalRooms: 5,
        availableRooms: 0,
        facilities: [],
        whatsapp: '081234567890',
      );

      expect(kos.isFull, isTrue);
    });

    test('normalizeWhatsapp converts 08... and +628... to 628...', () {
      expect(Kos.normalizeWhatsapp('081234567890'), '6281234567890');
      expect(Kos.normalizeWhatsapp('0812-3456-7890'), '6281234567890');
      expect(Kos.normalizeWhatsapp('+6281234567890'), '6281234567890');
      expect(Kos.normalizeWhatsapp('6281234567890'), '6281234567890');
    });

    test('whatsappUri builds wa.me link with normalized number', () {
      const kos = Kos(
        id: 'kos-3',
        ownerId: 'owner-1',
        name: 'Kos Mawar',
        area: 'Singaraja',
        address: 'Jl. Sudirman',
        category: 'Campur',
        pricePerMonth: 800000,
        totalRooms: 8,
        availableRooms: 2,
        facilities: ['WiFi'],
        whatsapp: '081234567890',
      );

      expect(kos.whatsappUri.toString(), 'https://wa.me/6281234567890');
    });
  });

  group('KosRepository.sortPublicKos', () {
    test('places available kos first, then newest updatedAt, then id asc', () {
      final t1 = DateTime.utc(2026, 1, 1);
      final t2 = DateTime.utc(2026, 1, 2);

      final fullNew = Kos(
        id: 'a',
        ownerId: 'o1',
        name: 'Full New',
        area: 'Singaraja',
        address: 'Alamat',
        category: 'Putra',
        pricePerMonth: 500000,
        totalRooms: 4,
        availableRooms: 0,
        facilities: const [],
        whatsapp: '08111',
        updatedAt: t2,
      );
      final availOldB = fullNew.copyWith(
        id: 'b',
        name: 'Avail Old B',
        availableRooms: 2,
        updatedAt: t1,
      );
      final availOldA = fullNew.copyWith(
        id: 'a',
        name: 'Avail Old A',
        availableRooms: 1,
        updatedAt: t1,
      );
      final availNew = fullNew.copyWith(
        id: 'c',
        name: 'Avail New',
        availableRooms: 1,
        updatedAt: t2,
      );

      final sorted = KosRepository.sortPublicKos([
        fullNew,
        availOldB,
        availOldA,
        availNew,
      ]);

      expect(sorted.map((k) => k.id).toList(), ['c', 'a', 'b', 'a']);
      expect(sorted.last.isFull, isTrue);
    });
  });
}
