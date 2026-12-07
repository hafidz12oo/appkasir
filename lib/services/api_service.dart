import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/menu_model.dart';

class ApiService {
  /// Ganti URL berikut dengan endpoint MockAPI milik Anda.
  /// Contoh format MockAPI: `https://xxxxx.mockapi.io/api/v1/menus`
  static const String baseUrl = 'https://appkasir-xxxx.onrender.com/menus';

  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Uri _buildUri([String? id]) {
    final normalizedBaseUrl = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse(id == null ? normalizedBaseUrl : '$normalizedBaseUrl/$id');
  }

  Map<String, String> get _headers => const {
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
      };

  Future<List<MenuModel>> getMenus() async {
    try {
      final response = await _client.get(_buildUri()).timeout(_timeout);
      _checkStatus(response, const [200]);

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw Exception('Format respons API tidak valid (bukan list).');
      }

      return decoded
          .map((item) => MenuModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server timeout. Periksa jaringan internet Anda.',
      );
    } on http.ClientException {
      throw Exception(
        'Koneksi terputus. Tidak dapat terhubung ke server API.',
      );
    } on FormatException {
      throw Exception(
        'Data dari server tidak dapat dibaca (format JSON tidak valid).',
      );
    } catch (error) {
      if (error is Exception) rethrow;
      throw Exception('Gagal mengambil daftar menu: $error');
    }
  }

  Future<MenuModel> createMenu(MenuModel menu) async {
    try {
      final response = await _client
          .post(
            _buildUri(),
            headers: _headers,
            body: jsonEncode(menu.toJson()),
          )
          .timeout(_timeout);

      _checkStatus(response, const [200, 201]);
      return _decodeSingleMenu(response.body);
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server timeout. Menu gagal ditambahkan.',
      );
    } on http.ClientException {
      throw Exception(
        'Koneksi terputus. Menu gagal ditambahkan.',
      );
    } on FormatException {
      throw Exception(
        'Data dari server tidak dapat dibaca (format JSON tidak valid).',
      );
    } catch (error) {
      if (error is Exception) rethrow;
      throw Exception('Gagal menambahkan menu: $error');
    }
  }

  Future<MenuModel> updateMenu(String id, MenuModel menu) async {
    try {
      final response = await _client
          .put(
            _buildUri(id),
            headers: _headers,
            body: jsonEncode(menu.toJson()),
          )
          .timeout(_timeout);

      _checkStatus(response, const [200, 201]);
      return _decodeSingleMenu(response.body);
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server timeout. Perubahan menu gagal disimpan.',
      );
    } on http.ClientException {
      throw Exception(
        'Koneksi terputus. Perubahan menu gagal disimpan.',
      );
    } on FormatException {
      throw Exception(
        'Data dari server tidak dapat dibaca (format JSON tidak valid).',
      );
    } catch (error) {
      if (error is Exception) rethrow;
      throw Exception('Gagal memperbarui menu: $error');
    }
  }

  Future<void> deleteMenu(String id) async {
    try {
      final response = await _client.delete(_buildUri(id)).timeout(_timeout);
      _checkStatus(response, const [200, 201, 204]);
    } on TimeoutException {
      throw Exception(
        'Koneksi ke server timeout. Menu gagal dihapus.',
      );
    } on http.ClientException {
      throw Exception(
        'Koneksi terputus. Menu gagal dihapus.',
      );
    } catch (error) {
      if (error is Exception) rethrow;
      throw Exception('Gagal menghapus menu: $error');
    }
  }

  MenuModel _decodeSingleMenu(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Format respons API tidak valid (bukan objek menu).');
    }
    return MenuModel.fromJson(decoded);
  }

  void _checkStatus(http.Response response, List<int> expectedStatusCodes) {
    if (!expectedStatusCodes.contains(response.statusCode)) {
      final body = response.body.trim();
      final detail = body.isEmpty ? '' : ' Detail: $body';
      throw Exception(
        'Permintaan ke server gagal '
        '(status ${response.statusCode}).$detail',
      );
    }
  }
}
