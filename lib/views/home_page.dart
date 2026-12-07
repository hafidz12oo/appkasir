import 'package:flutter/material.dart' hide MenuController;
import 'package:get/get.dart';

import '../controllers/menu_controller.dart';
import '../models/menu_model.dart';
import '../utils/app_colors.dart';
import '../utils/formatters.dart';
import 'detail_page.dart';
import 'form_page.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final MenuController controller = Get.find<MenuController>();
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _logout() {
    controller.logout();
    Get.offAll(() => const LoginPage());
  }

  void _showCartSheet() {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.softCream,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 14),
              const Row(
                children: [
                  Icon(
                    Icons.shopping_cart_rounded,
                    color: AppColors.coffee,
                    size: 22,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Keranjang Pesanan',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(child: Obx(_buildCartList)),
              const Divider(height: 24),
              Obx(_buildCartTotal),
              const SizedBox(height: 12),
              Obx(_buildCheckoutButton),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      ignoreSafeArea: false,
      isDismissible: true,
      enableDrag: true,
    );
  }

  Widget _buildCartList() {
    if (controller.cartItems.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.softCream,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.remove_shopping_cart_rounded,
                size: 32,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Keranjang Masih Kosong',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Buka detail menu lalu tekan "Tambah ke Pesanan".',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      itemCount: controller.cartItems.length,
      separatorBuilder: (_, __) => const SizedBox(height: 4),
      itemBuilder: (context, index) {
        final entry = controller.cartItems.entries.elementAt(index);
        final menu = entry.key;
        final qty = entry.value;

        return Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.softCream,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _iconForCategory(menu.kategori),
                size: 22,
                color: AppColors.coffee,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    menu.namaMenu,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$qty porsi x ${formatRupiah(menu.harga)}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              formatRupiah(menu.harga * qty),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.coffee,
              ),
            ),
            IconButton(
              tooltip: 'Hapus dari keranjang',
              onPressed: () => controller.removeFromCart(menu),
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.danger,
                size: 22,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCartTotal() {
    return Row(
      children: [
        const Text(
          'Total Pembayaran',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
        const Spacer(),
        Text(
          formatRupiah(controller.totalCartPrice),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.coffee,
          ),
        ),
      ],
    );
  }

  Widget _buildCheckoutButton() {
    final isBusy = controller.isSubmitting.value;
    final isEmpty = controller.cartItems.isEmpty;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: (isBusy || isEmpty) ? null : _checkout,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.success,
          disabledBackgroundColor: AppColors.softCream,
          disabledForegroundColor: AppColors.textMuted,
        ),
        icon: isBusy
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.payments_rounded),
        label: Text(
          isBusy ? 'Memproses Pembayaran...' : 'Bayar / Checkout Sekarang',
        ),
      ),
    );
  }

  Future<void> _checkout() async {
    final success = await controller.checkoutCart();
    if (success && mounted) {
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        backgroundColor: Colors.transparent,
        flexibleSpace: _buildCoffeeHeaderBackground(),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Warkop Nusantara',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 4),
            Obx(
              () => Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: controller.isAdmin
                      ? AppColors.amber
                      : Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      controller.isAdmin
                          ? Icons.shield_rounded
                          : Icons.person_rounded,
                      size: 12,
                      color: controller.isAdmin
                          ? AppColors.darkCoffee
                          : const Color(0xFFF2E4D4),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      controller.isAdmin ? 'Mode: Admin' : 'Mode: Pelanggan',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: controller.isAdmin
                            ? AppColors.darkCoffee
                            : const Color(0xFFF2E4D4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        actions: [
          Obx(
            () => controller.isUser
                ? _buildCartButton()
                : const SizedBox.shrink(),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      floatingActionButton: Obx(() {
        if (controller.isAdmin) {
          return FloatingActionButton.extended(
            onPressed: () => Get.to(() => const FormPage()),
            icon: const Icon(Icons.add),
            label: const Text('Tambah Menu'),
          );
        }

        if (controller.cartItems.isEmpty) {
          return const SizedBox.shrink();
        }

        return FloatingActionButton.extended(
          onPressed: _showCartSheet,
          backgroundColor: AppColors.amber,
          foregroundColor: AppColors.darkCoffee,
          icon: const Icon(Icons.shopping_cart_rounded),
          label: Text(
            'Lihat Keranjang (${formatRupiah(controller.totalCartPrice)})',
          ),
        );
      }),
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchAndFilter(),
            Obx(
              () => controller.isAdmin
                  ? _buildInventorySummary()
                  : const SizedBox.shrink(),
            ),
            Expanded(
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFF7EFE5), Color(0xFFEFE3D5)],
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Center(
                        child: Icon(
                          Icons.local_cafe_rounded,
                          size: 280,
                          color: AppColors.coffee.withValues(alpha: 0.03),
                        ),
                      ),
                    ),
                  ),
                  _buildContent(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoffeeHeaderBackground() {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2C1810), Color(0xFF6F4E37)],
            ),
          ),
        ),
        Positioned(
          top: -28,
          right: -14,
          child: Icon(
            Icons.local_cafe_rounded,
            size: 112,
            color: Colors.white.withValues(alpha: 0.07),
          ),
        ),
        Positioned(
          top: 2,
          right: 92,
          child: Icon(
            Icons.coffee_rounded,
            size: 62,
            color: Colors.white.withValues(alpha: 0.07),
          ),
        ),
        Positioned(
          left: 8,
          top: 0,
          right: 8,
          height: 72,
          child: Opacity(
            opacity: 0.1,
            child: Image.network(
              'https://images.unsplash.com/photo-1445116572660-236099ec97a0'
              '?auto=format&fit=crop&w=1400&q=80',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCartButton() {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            tooltip: 'Keranjang Pesanan',
            onPressed: _showCartSheet,
            icon: const Icon(Icons.shopping_cart_rounded),
          ),
          Positioned(
            right: -2,
            top: -2,
            child: Obx(() {
              final totalQty = controller.totalCartQuantity;
              if (totalQty <= 0) return const SizedBox.shrink();
              return Container(
                padding: const EdgeInsets.all(4),
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                decoration: const BoxDecoration(
                  color: AppColors.amber,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$totalQty',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkCoffee,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildInventorySummary() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.softCream),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.dashboard_customize_rounded,
                size: 18,
                color: AppColors.coffee,
              ),
              SizedBox(width: 8),
              Text(
                'Ringkasan Inventaris',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Obx(
                  () => _SummaryTile(
                    icon: Icons.restaurant_menu_rounded,
                    iconColor: AppColors.coffee,
                    label: 'Total Menu',
                    value: '${controller.menuList.length}',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Obx(() {
                  final lowStock = controller.lowStockCount;
                  return _SummaryTile(
                    icon: lowStock > 0
                        ? Icons.warning_amber_rounded
                        : Icons.check_circle_rounded,
                    iconColor: lowStock > 0
                        ? AppColors.danger
                        : AppColors.success,
                    label: 'Stok Menipis (<10)',
                    value: '$lowStock',
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(24),
        bottomRight: Radius.circular(24),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: _buildCoffeeHeaderBackground()),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: controller.updateSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Cari nama menu...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.coffee,
                    ),
                    suffixIcon: Obx(
                      () => controller.searchQuery.value.isEmpty
                          ? const SizedBox.shrink()
                          : IconButton(
                              tooltip: 'Hapus pencarian',
                              icon: const Icon(
                                Icons.close,
                                color: AppColors.textMuted,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                controller.updateSearchQuery('');
                              },
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Obx(
                    () => Row(
                      children: controller.categories.map((category) {
                        final isSelected =
                            controller.selectedCategory.value == category;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: isSelected,
                            onSelected: (_) =>
                                controller.updateCategory(category),
                            showCheckmark: false,
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textDark,
                              fontWeight: FontWeight.w600,
                            ),
                            avatar: Icon(
                              _iconForCategory(category),
                              size: 16,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.coffee,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: AppColors.coffee),
              SizedBox(height: 16),
              Text(
                'Memuat daftar menu...',
                style: TextStyle(color: AppColors.textMuted),
              ),
            ],
          ),
        );
      }

      if (controller.errorMessage.value.isNotEmpty) {
        return _ErrorView(
          message: controller.errorMessage.value,
          onRetry: controller.fetchMenus,
        );
      }

      if (controller.filteredMenuList.isEmpty) {
        return _EmptyView(
          isFiltering: controller.menuList.isNotEmpty,
          onReset: () {
            _searchController.clear();
            controller.updateSearchQuery('');
            controller.updateCategory('Semua');
          },
        );
      }

      return RefreshIndicator(
        color: AppColors.coffee,
        onRefresh: controller.fetchMenus,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          itemCount: controller.filteredMenuList.length,
          itemBuilder: (context, index) {
            final menu = controller.filteredMenuList[index];
            return _MenuCard(
              menu: menu,
              onTap: () => Get.to(() => DetailPage(menu: menu)),
            );
          },
        ),
      );
    });
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.softCream,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 22, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.menu, required this.onTap});

  final MenuModel menu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1.5,
      shadowColor: Colors.black12,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.softCream),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.softCream,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  _iconForCategory(menu.kategori),
                  color: AppColors.coffee,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            menu.namaMenu,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _StockBadge(stok: menu.stok),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      menu.kategori,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.amber,
                      ),
                    ),
                    if (menu.deskripsi.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        menu.deskripsi,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textMuted,
                          height: 1.35,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          formatRupiah(menu.harga),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.coffee,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.chevron_right,
                          color: AppColors.textMuted,
                          size: 20,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StockBadge extends StatelessWidget {
  const _StockBadge({required this.stok});

  final int stok;

  @override
  Widget build(BuildContext context) {
    final isEmpty = stok <= 0;
    final color = isEmpty ? AppColors.danger : AppColors.success;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isEmpty ? 'Habis' : 'Stok $stok',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: AppColors.softCream,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 52,
                color: AppColors.danger,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Gagal Memuat Data',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, height: 1.45),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 180,
              child: ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.isFiltering, required this.onReset});

  final bool isFiltering;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: AppColors.softCream,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isFiltering
                    ? Icons.search_off_rounded
                    : Icons.restaurant_menu_rounded,
                size: 52,
                color: AppColors.coffee,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isFiltering ? 'Menu Tidak Ditemukan' : 'Belum Ada Menu',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isFiltering
                  ? 'Coba ubah kata kunci pencarian atau filter kategori.'
                  : 'Tambahkan menu pertama Anda dengan tombol di bawah.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, height: 1.45),
            ),
            if (isFiltering) ...[
              const SizedBox(height: 20),
              SizedBox(
                width: 180,
                child: OutlinedButton.icon(
                  onPressed: onReset,
                  icon: const Icon(Icons.filter_alt_off),
                  label: const Text('Reset Filter'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

IconData _iconForCategory(String category) {
  switch (category) {
    case 'Minuman':
      return Icons.local_cafe_rounded;
    case 'Camilan':
      return Icons.cookie_rounded;
    case 'Makanan':
      return Icons.restaurant_rounded;
    default:
      return Icons.grid_view_rounded;
  }
}
