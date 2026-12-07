import 'package:flutter/material.dart' hide MenuController;
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/menu_controller.dart';
import '../models/menu_model.dart';
import '../utils/app_colors.dart';

class FormPage extends StatefulWidget {
  const FormPage({super.key, this.menu});

  final MenuModel? menu;

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _namaController;
  late final TextEditingController _hargaController;
  late final TextEditingController _stokController;
  late final TextEditingController _deskripsiController;

  late String _selectedKategori;

  bool get _isEdit => widget.menu != null;

  @override
  void initState() {
    super.initState();
    final menu = widget.menu;

    _namaController = TextEditingController(text: menu?.namaMenu ?? '');
    _hargaController = TextEditingController(
      text: menu == null ? '' : menu.harga.toString(),
    );
    _stokController = TextEditingController(
      text: menu == null ? '' : menu.stok.toString(),
    );
    _deskripsiController = TextEditingController(text: menu?.deskripsi ?? '');
    _selectedKategori = menu?.kategori ?? 'Makanan';
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    _stokController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final controller = Get.find<MenuController>();
    final menu = MenuModel(
      id: widget.menu?.id,
      namaMenu: _namaController.text.trim(),
      kategori: _selectedKategori,
      harga: int.parse(_hargaController.text.trim()),
      stok: int.parse(_stokController.text.trim()),
      deskripsi: _deskripsiController.text.trim(),
    );

    final bool success;
    if (_isEdit) {
      success = await controller.updateMenu(widget.menu!.id!, menu);
    } else {
      success = await controller.addMenu(menu);
    }

    if (success) {
      Get.back(result: menu);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MenuController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Menu' : 'Tambah Menu'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoBanner(),
                const SizedBox(height: 16),
                _buildFormCard(),
                const SizedBox(height: 24),
                Obx(() {
                  final isSubmitting = controller.isSubmitting.value;
                  return ElevatedButton.icon(
                    onPressed: isSubmitting ? null : _submit,
                    icon: isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            _isEdit
                                ? Icons.save_outlined
                                : Icons.add_circle_outline,
                          ),
                    label: Text(
                      isSubmitting
                          ? 'Menyimpan...'
                          : (_isEdit ? 'Simpan Perubahan' : 'Tambah Menu'),
                    ),
                  );
                }),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Get.back(),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textMuted,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.softCream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.amber.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.coffee,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _isEdit ? Icons.edit_note_rounded : Icons.add_box_outlined,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _isEdit
                  ? 'Perbarui informasi menu yang sudah ada.'
                  : 'Lengkapi data menu baru untuk ditambahkan ke daftar.',
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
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
            const Text(
              'Informasi Menu',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _namaController,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama Menu',
                hintText: 'Contoh: Kopi Susu Gula Aren',
                prefixIcon: Icon(Icons.restaurant_menu),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) {
                  return 'Nama menu wajib diisi';
                }
                if (text.length < 2) {
                  return 'Nama menu minimal 2 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedKategori,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: const ['Makanan', 'Minuman', 'Camilan']
                  .map(
                    (category) => DropdownMenuItem<String>(
                      value: category,
                      child: Row(
                        children: [
                          Icon(
                            _iconForCategory(category),
                            size: 20,
                            color: AppColors.coffee,
                          ),
                          const SizedBox(width: 8),
                          Text(category),
                        ],
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedKategori = value);
                }
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Kategori wajib dipilih';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _hargaController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Harga',
                      hintText: '15000',
                      prefixText: 'Rp ',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                    validator: (value) =>
                        _validateNumber(value, 'Harga'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _stokController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Stok',
                      hintText: '10',
                      prefixIcon: Icon(Icons.inventory_2_outlined),
                    ),
                    validator: (value) => _validateNumber(value, 'Stok'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _deskripsiController,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                hintText: 'Tuliskan bahan atau keunggulan menu...',
                alignLabelWithHint: true,
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: 56),
                  child: Icon(Icons.description_outlined),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Deskripsi wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            Text(
              'Harga dan stok hanya boleh berisi angka.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textMuted.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _validateNumber(String? value, String label) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return '$label wajib diisi';
    }
    final parsed = int.tryParse(text);
    if (parsed == null) {
      return '$label harus berupa angka valid';
    }
    if (parsed < 0) {
      return '$label tidak boleh negatif';
    }
    return null;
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
