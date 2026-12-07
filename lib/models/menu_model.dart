class MenuModel {
  final String? id;
  final String namaMenu;
  final String kategori;
  final int harga;
  final int stok;
  final String deskripsi;

  const MenuModel({
    this.id,
    required this.namaMenu,
    required this.kategori,
    required this.harga,
    required this.stok,
    required this.deskripsi,
  });

  factory MenuModel.fromJson(Map<String, dynamic> json) {
    return MenuModel(
      id: json['id']?.toString(),
      namaMenu: (json['namaMenu'] ?? json['nama_menu'])?.toString() ?? '',
      kategori: json['kategori']?.toString() ?? 'Makanan',
      harga: _parseInt(json['harga']),
      stok: _parseInt(json['stok']),
      deskripsi: json['deskripsi']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'namaMenu': namaMenu,
      'kategori': kategori,
      'harga': harga,
      'stok': stok,
      'deskripsi': deskripsi,
    };
  }

  MenuModel copyWith({
    String? id,
    String? namaMenu,
    String? kategori,
    int? harga,
    int? stok,
    String? deskripsi,
  }) {
    return MenuModel(
      id: id ?? this.id,
      namaMenu: namaMenu ?? this.namaMenu,
      kategori: kategori ?? this.kategori,
      harga: harga ?? this.harga,
      stok: stok ?? this.stok,
      deskripsi: deskripsi ?? this.deskripsi,
    );
  }

  /// Menu dianggap sama jika memiliki `id` yang sama.
  /// Diperlukan agar keranjang pesanan (map dengan key MenuModel)
  /// tetap konsisten saat daftar menu di-refresh dari API.
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MenuModel &&
        id != null &&
        other.id != null &&
        other.id == id;
  }

  @override
  int get hashCode => id == null ? identityHashCode(this) : id!.hashCode;

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}
