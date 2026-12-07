import 'package:flutter/material.dart' hide MenuController;
import 'package:get/get.dart';

import '../controllers/menu_controller.dart';
import '../models/menu_model.dart';
import '../utils/app_colors.dart';
import '../utils/formatters.dart';
import 'form_page.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.menu});

  final MenuModel menu;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final MenuController controller = Get.find<MenuController>();
  late MenuModel menu;

  int _qty = 1;

  @override
  void initState() {
    super.initState();
    menu = widget.menu;
  }

  Future<void> _editMenu() async {
    final updatedMenu = await Get.to<MenuModel>(
      () => FormPage(menu: menu),
      transition: Transition.rightToLeft,
    );

    if (updatedMenu != null && mounted) {
      setState(() => menu = updatedMenu);
    }
  }

  Future<void> _confirmDelete() async {
    if (menu.id == null) {
      Get.snackbar(
        'Gagal',
        'ID menu tidak ditemukan. Silakan muat ulang data.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    final shouldDelete = await Get.defaultDialog<bool>(
      title: 'Hapus Menu',
      middleText:
          'Yakin ingin menghapus "${menu.namaMenu}"?\nTindakan ini tidak dapat dibatalkan.',
      textCancel: 'Batal',
      textConfirm: 'Hapus',
      confirmTextColor: Colors.white,
      buttonColor: AppColors.danger,
      cancelTextColor: AppColors.coffee,
      titleStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        color: AppColors.textDark,
      ),
      middleTextStyle: const TextStyle(
        color: AppColors.textMuted,
        height: 1.45,
      ),
      onConfirm: () => Get.back(result: true),
      onCancel: () => Get.back(result: false),
    );

    if (shouldDelete != true) return;

    final success = await controller.deleteMenu(menu.id!);
    if (success && mounted) {
      Get.back();
    }
  }

  void _increaseQty() {
    if (_qty >= menu.stok) {
      Get.snackbar(
        'Stok Tidak Cukup',
        'Maksimal ${menu.stok} porsi untuk "${menu.namaMenu}".',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 2),
      );
      return;
    }
    setState(() => _qty++);
  }

  void _decreaseQty() {
    if (_qty > 1) {
      setState(() => _qty--);
    }
  }

  void _addToCart() {
    final success = controller.addToCart(menu, _qty);
    if (success && mounted) {
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Menu'),
        actions: [
          Obx(
            () => controller.isAdmin
                ? IconButton(
                    tooltip: 'Edit menu',
                    onPressed: _editMenu,
                    icon: const Icon(Icons.edit_outlined),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(),
            const SizedBox(height: 16),
            _buildInformationCard(),
            const SizedBox(height: 16),
            _buildDescriptionCard(),
            const SizedBox(height: 28),
            _buildBottomSection(),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    final isEmpty = menu.stok <= 0;

    return Card(
      elevation: 2,
      shadowColor: Colors.black26,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.darkCoffee, AppColors.coffee],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25),
                  width: 1.5,
                ),
              ),
              child: Icon(
                _iconForCategory(menu.kategori),
                size: 44,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              menu.namaMenu,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.amber,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                menu.kategori,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkCoffee,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  formatRupiah(menu.harga),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isEmpty
                        ? AppColors.danger.withValues(alpha: 0.9)
                        : AppColors.success.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isEmpty ? 'Stok Habis' : 'Stok ${menu.stok}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInformationCard() {
    return Card(
      elevation: 1.5,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.softCream),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 20, color: AppColors.coffee),
                SizedBox(width: 8),
                Text(
                  'Informasi Menu',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
            const Divider(height: 28),
            _DetailRow(
              icon: Icons.category_outlined,
              label: 'Kategori',
              value: menu.kategori,
            ),
            const SizedBox(height: 14),
            _DetailRow(
              icon: Icons.payments_outlined,
              label: 'Harga',
              value: formatRupiah(menu.harga),
              valueColor: AppColors.coffee,
            ),
            const SizedBox(height: 14),
            _DetailRow(
              icon: Icons.inventory_2_outlined,
              label: 'Stok',
              value: '${menu.stok} porsi',
              valueColor:
                  menu.stok > 0 ? AppColors.success : AppColors.danger,
            ),
            const SizedBox(height: 14),
            _DetailRow(
              icon: Icons.tag_rounded,
              label: 'ID Menu',
              value: menu.id ?? '-',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionCard() {
    return Card(
      elevation: 1.5,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.softCream),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.description_outlined,
                    size: 20, color: AppColors.coffee),
                SizedBox(width: 8),
                Text(
                  'Deskripsi',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              menu.deskripsi.isEmpty ? 'Tidak ada deskripsi.' : menu.deskripsi,
              style: const TextStyle(
                fontSize: 14,
                height: 1.55,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSection() {
    return Obx(() {
      if (controller.isAdmin) {
        return _buildAdminActions();
      }
      return _buildOrderSection();
    });
  }

  Widget _buildAdminActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: controller.isSubmitting.value ? null : _editMenu,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit Menu'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed:
                controller.isSubmitting.value ? null : _confirmDelete,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('Hapus Menu'),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderSection() {
    if (menu.stok <= 0) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.softCream,
            disabledBackgroundColor: AppColors.softCream,
            disabledForegroundColor: AppColors.textMuted,
          ),
          icon: const Icon(Icons.block_rounded),
          label: const Text('Stok Habis'),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Jumlah Porsi',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
            const Spacer(),
            _QtyButton(
              icon: Icons.remove_rounded,
              onPressed: _decreaseQty,
            ),
            SizedBox(
              width: 52,
              child: Center(
                child: Text(
                  '$_qty',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ),
            _QtyButton(
              icon: Icons.add_rounded,
              onPressed: _increaseQty,
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _addToCart,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.amber,
              foregroundColor: AppColors.darkCoffee,
            ),
            icon: const Icon(Icons.add_shopping_cart_rounded),
            label: Text('+ Tambah ke Pesanan (${formatRupiah(menu.harga * _qty)})'),
          ),
        ),
      ],
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.softCream,
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: 20, color: AppColors.coffee),
        constraints: const BoxConstraints(
          minWidth: 44,
          minHeight: 44,
        ),
        padding: EdgeInsets.zero,
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor = AppColors.textDark,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.softCream,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: AppColors.coffee),
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            color: AppColors.textMuted,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ),
      ],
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
      return Icons.fastfood_rounded;
  }
}
