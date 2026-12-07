import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/menu_model.dart';
import '../services/api_service.dart';
import '../utils/app_colors.dart';
import '../utils/formatters.dart';

class MenuController extends GetxController {
  final ApiService _apiService = ApiService();

  final RxList<MenuModel> menuList = <MenuModel>[].obs;
  final RxList<MenuModel> filteredMenuList = <MenuModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString selectedCategory = 'Semua'.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isSubmitting = false.obs;

  var currentRole = 'user'.obs;
  var cartItems = <MenuModel, int>{}.obs;

  bool get isAdmin => currentRole.value == 'admin';
  bool get isUser => currentRole.value == 'user';

  final List<String> categories = const [
    'Semua',
    'Makanan',
    'Minuman',
    'Camilan',
  ];

  @override
  void onInit() {
    super.onInit();
    ever(searchQuery, (_) => _applyFilter());
    ever(selectedCategory, (_) => _applyFilter());
    fetchMenus();
  }

  void loginAs(String role) {
    currentRole.value = role;
    cartItems.clear();
  }

  void logout() {
    currentRole.value = 'user';
    cartItems.clear();
  }

  int get lowStockCount {
    var count = 0;
    for (final menu in menuList) {
      if (menu.stok < 10) count++;
    }
    return count;
  }

  int get totalCartQuantity {
    var total = 0;
    for (final qty in cartItems.values) {
      total += qty;
    }
    return total;
  }

  int get totalCartPrice {
    var total = 0;
    for (final entry in cartItems.entries) {
      total += entry.key.harga * entry.value;
    }
    return total;
  }

  bool addToCart(MenuModel menu, int qty) {
    if (qty <= 0) {
      _showError('Jumlah porsi harus lebih dari 0.', 'Pesanan Tidak Valid');
      return false;
    }

    final alreadyInCart = cartItems[menu] ?? 0;
    final sisaStok = menu.stok - alreadyInCart;

    if (sisaStok <= 0) {
      _showError('Stok "${menu.namaMenu}" sudah habis.', 'Stok Habis');
      return false;
    }

    if (qty > sisaStok) {
      _showError(
        'Jumlah porsi melebihi stok. Sisa stok "${menu.namaMenu}": '
        '$sisaStok porsi.',
        'Stok Tidak Cukup',
      );
      return false;
    }

    cartItems[menu] = alreadyInCart + qty;

    Get.snackbar(
      'Ditambahkan ke Pesanan',
      '${menu.namaMenu} x$qty porsi '
          '(${formatRupiah(menu.harga * qty)}).',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.success,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
    );
    return true;
  }

  void removeFromCart(MenuModel menu) {
    cartItems.remove(menu);
  }

  Future<bool> checkoutCart() async {
    if (cartItems.isEmpty) {
      _showError('Keranjang pesanan masih kosong.', 'Checkout Gagal');
      return false;
    }

    isSubmitting.value = true;

    final receiptLines = <String>[];
    var totalItem = 0;
    var totalPrice = 0;

    try {
      for (final entry in cartItems.entries.toList()) {
        final menu = entry.key;
        final qty = entry.value;

        if (menu.id == null) {
          throw Exception(
            'ID menu "${menu.namaMenu}" tidak ditemukan, '
            'pesanan tidak dapat diproses.',
          );
        }

        final stokTerkini = _findMenuById(menu.id)?.stok ?? menu.stok;
        final stokBaru = stokTerkini - qty;

        await _apiService.updateMenu(
          menu.id!,
          menu.copyWith(stok: stokBaru),
        );

        receiptLines.add('${menu.namaMenu} x$qty');
        totalItem += qty;
        totalPrice += menu.harga * qty;
      }

      cartItems.clear();
      await fetchMenus();

      Get.snackbar(
        'Pembayaran Berhasil',
        'Struk: ${receiptLines.join(', ')}\n'
            'Total: $totalItem porsi • ${formatRupiah(totalPrice)}\n'
            'Stok menu telah diperbarui. Terima kasih!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.success,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 4),
      );
      return true;
    } catch (error) {
      _showError(error, 'Checkout gagal');
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  MenuModel? _findMenuById(String? id) {
    if (id == null) return null;
    for (final menu in menuList) {
      if (menu.id == id) return menu;
    }
    return null;
  }

  Future<void> fetchMenus() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await _apiService.getMenus();
      menuList.assignAll(result);
      _applyFilter();
    } catch (error) {
      menuList.clear();
      filteredMenuList.clear();
      errorMessage.value = _cleanMessage(error);
    } finally {
      isLoading.value = false;
    }
  }

  void updateSearchQuery(String value) {
    searchQuery.value = value;
  }

  void updateCategory(String value) {
    selectedCategory.value = value;
  }

  Future<bool> addMenu(MenuModel menu) async {
    isSubmitting.value = true;
    try {
      final createdMenu = await _apiService.createMenu(menu);
      menuList.insert(0, createdMenu);
      _applyFilter();
      _showSuccess('Menu "${createdMenu.namaMenu}" berhasil ditambahkan.');
      return true;
    } catch (error) {
      _showError(error, 'Gagal menambahkan menu');
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> updateMenu(String id, MenuModel menu) async {
    isSubmitting.value = true;
    try {
      final updatedMenu = await _apiService.updateMenu(id, menu);
      final index = menuList.indexWhere((item) => item.id == id);
      if (index != -1) {
        menuList[index] = updatedMenu;
      } else {
        menuList.add(updatedMenu);
      }
      _applyFilter();
      _showSuccess('Menu "${updatedMenu.namaMenu}" berhasil diperbarui.');
      return true;
    } catch (error) {
      _showError(error, 'Gagal memperbarui menu');
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> deleteMenu(String id) async {
    isSubmitting.value = true;
    try {
      await _apiService.deleteMenu(id);
      menuList.removeWhere((item) => item.id == id);
      _applyFilter();
      _showSuccess('Menu berhasil dihapus.');
      return true;
    } catch (error) {
      _showError(error, 'Gagal menghapus menu');
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  void _applyFilter() {
    final query = searchQuery.value.trim().toLowerCase();
    final category = selectedCategory.value;

    filteredMenuList.assignAll(
      menuList.where((menu) {
        final matchesCategory =
            category == 'Semua' || menu.kategori == category;
        final matchesSearch =
            query.isEmpty || menu.namaMenu.toLowerCase().contains(query);
        return matchesCategory && matchesSearch;
      }).toList(),
    );
  }

  String _cleanMessage(Object error) {
    return error
        .toString()
        .replaceFirst('Exception: ', '')
        .replaceFirst('FormatException: ', '');
  }

  void _showSuccess(String message) {
    Get.snackbar(
      'Berhasil',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.success,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
    );
  }

  void _showError(Object error, String title) {
    Get.snackbar(
      title,
      _cleanMessage(error),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.danger,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 4),
    );
  }
}
