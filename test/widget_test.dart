import 'package:flutter_test/flutter_test.dart';

import 'package:appkasir/models/menu_model.dart';

void main() {
  group('MenuModel', () {
    test('fromJson memetakan data JSON ke model dengan benar', () {
      final model = MenuModel.fromJson({
        'id': '1',
        'namaMenu': 'Kopi Susu',
        'kategori': 'Minuman',
        'harga': '18000',
        'stok': 12,
        'deskripsi': 'Kopi susu gula aren',
      });

      expect(model.id, '1');
      expect(model.namaMenu, 'Kopi Susu');
      expect(model.kategori, 'Minuman');
      expect(model.harga, 18000);
      expect(model.stok, 12);
      expect(model.deskripsi, 'Kopi susu gula aren');
    });

    test('toJson menghasilkan map yang siap dikirim ke API', () {
      const model = MenuModel(
        id: '2',
        namaMenu: 'Indomie Goreng',
        kategori: 'Makanan',
        harga: 12000,
        stok: 20,
        deskripsi: 'Indomie goreng spesial',
      );

      expect(model.toJson(), {
        'id': '2',
        'namaMenu': 'Indomie Goreng',
        'kategori': 'Makanan',
        'harga': 12000,
        'stok': 20,
        'deskripsi': 'Indomie goreng spesial',
      });
    });
  });
}
