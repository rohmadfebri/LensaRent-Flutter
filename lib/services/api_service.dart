// services/api_service.dart

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/camera.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.1.11:8000/api';

  // =====================================================
  // HEADER AUTENTIKASI
  // =====================================================

  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    return {
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, String>> _jsonHeaders() async {
    return {
      ...await _headers(),
      'Content-Type': 'application/json',
    };
  }

  // =====================================================
  // MEMBACA RESPONSE API
  // =====================================================

  static Map<String, dynamic> _decodeResponse(
    http.Response response,
  ) {
    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception('Respons server tidak valid.');
    }

    if (decoded is! Map) {
      throw Exception('Format respons server tidak sesuai.');
    }

    final result = Map<String, dynamic>.from(decoded);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final errors = result['errors'];

      if (errors is Map && errors.isNotEmpty) {
        final firstError = errors.values.first;

        if (firstError is List && firstError.isNotEmpty) {
          throw Exception(firstError.first.toString());
        }
      }

      throw Exception(
        result['message']?.toString() ??
            'Permintaan gagal (${response.statusCode}).',
      );
    }

    if (result['success'] == false) {
      throw Exception(
        result['message']?.toString() ?? 'Permintaan gagal.',
      );
    }

    return result;
  }

  static List<Map<String, dynamic>> _parseList(dynamic data) {
    if (data is! List) {
      throw Exception('Format data dari server tidak sesuai.');
    }

    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  // =====================================================
  // LOGIN ADMIN DAN PELANGGAN
  // =====================================================

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    required String role,
  }) async {
    final endpoint =
        role == 'admin' ? '/auth/login-admin' : '/auth/login-pelanggan';

    final response = await http
        .post(
          Uri.parse('$baseUrl$endpoint'),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'email': email,
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 20));

    final result = _decodeResponse(response);
    final data = result['data'];

    if (data is! Map) {
      throw Exception('Data login tidak sesuai.');
    }

    final user = role == 'admin' ? data['admin'] : data['pelanggan'];

    if (user is! Map) {
      throw Exception('Data akun tidak ditemukan.');
    }

    final token = data['token'];

    if (token == null || token.toString().isEmpty) {
      throw Exception('Token login tidak ditemukan.');
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('token', token.toString());
    await prefs.setString('role', role);

    await prefs.setString(
      'profile_name',
      role == 'admin'
          ? (user['nama_admin'] ?? '').toString()
          : (user['nama_pelanggan'] ?? '').toString(),
    );

    await prefs.setString(
      'profile_email',
      (user['email'] ?? '').toString(),
    );

    return result;
  }

  // =====================================================
  // LOGOUT
  // =====================================================

  static Future<void> logout() async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/logout'),
            headers: await _headers(),
          )
          .timeout(const Duration(seconds: 20));

      _decodeResponse(response);
    } finally {
      final prefs = await SharedPreferences.getInstance();

      await prefs.remove('token');
      await prefs.remove('role');
      await prefs.remove('profile_name');
      await prefs.remove('profile_email');
    }
  }

  // =====================================================
  // MENGAMBIL KATEGORI
  // =====================================================

  static Future<List<Map<String, dynamic>>> getCategories() async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/kategori'),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 20));

    final result = _decodeResponse(response);

    return _parseList(result['data']);
  }

  // =====================================================
  // MENGAMBIL SEMUA BARANG
  // =====================================================

  static Future<List<Camera>> getBarang() async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/barang'),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 20));

    final result = _decodeResponse(response);
    final data = _parseList(result['data']);

    return data.map((barang) {
      final kategori = barang['kategori'];

      final detailBarang = barang['detail_barang'] ?? barang['detailBarang'];

      final stok = int.tryParse(
            barang['stok']?.toString() ?? '0',
          ) ??
          0;

      bool tersedia = stok > 0;

      if (detailBarang is List && detailBarang.isNotEmpty) {
        tersedia = tersedia &&
            detailBarang.any((unit) {
              if (unit is! Map) return false;

              final status = (unit['status_unit'] ?? unit['status'] ?? '')
                  .toString()
                  .toLowerCase();

              return status == 'tersedia';
            });
      }

      return Camera(
        id: barang['id_barang'].toString(),
        name: barang['nama_barang']?.toString() ?? 'Tanpa Nama',
        category: kategori is Map
            ? kategori['nama_kategori']?.toString() ?? '-'
            : '-',
        pricePerDay: (double.tryParse(
                  barang['harga_sewa']?.toString() ?? '0',
                ) ??
                0)
            .round(),
        imagePath: barang['foto_url']?.toString(),
        description: barang['deskripsi']?.toString() ?? '',
        isAvailable: tersedia,
        jenisBarang: barang['jenis_barang']?.toString(),
        idKategori: barang['id_kategori']?.toString(),
        stok: stok,
      );
    }).toList();
  }

  // =====================================================
  // KATALOG KAMERA PELANGGAN
  // =====================================================

  static Future<List<Camera>> getCameras() async {
    final barang = await getBarang();

    return barang.where((item) {
      return item.jenisBarang?.trim().toLowerCase() == 'kamera';
    }).toList();
  }

  // =====================================================
  // TAMBAH BARANG
  // =====================================================

  static Future<void> createBarang({
    required String idKategori,
    required String namaBarang,
    required String jenisBarang,
    required String hargaSewa,
    required String stok,
    required String deskripsi,
    String? fotoPath,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/barang'),
    );

    request.headers.addAll(await _headers());

    request.fields.addAll({
      'id_kategori': idKategori,
      'nama_barang': namaBarang,
      'jenis_barang': jenisBarang,
      'harga_sewa': hargaSewa,
      'stok': stok,
      'deskripsi': deskripsi,
    });

    if (fotoPath != null && fotoPath.isNotEmpty) {
      request.files.add(
        await http.MultipartFile.fromPath('foto', fotoPath),
      );
    }

    final streamedResponse =
        await request.send().timeout(const Duration(seconds: 30));

    final response = await http.Response.fromStream(streamedResponse);

    _decodeResponse(response);
  }

  // =====================================================
  // UPDATE BARANG
  // =====================================================

  static Future<void> updateBarang({
    required String id,
    required String idKategori,
    required String namaBarang,
    required String jenisBarang,
    required String hargaSewa,
    required String stok,
    required String deskripsi,
    String? fotoPath,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/barang/$id'),
    );

    request.headers.addAll(await _headers());

    request.fields.addAll({
      '_method': 'PUT',
      'id_kategori': idKategori,
      'nama_barang': namaBarang,
      'jenis_barang': jenisBarang,
      'harga_sewa': hargaSewa,
      'stok': stok,
      'deskripsi': deskripsi,
    });

    if (fotoPath != null && fotoPath.isNotEmpty) {
      request.files.add(
        await http.MultipartFile.fromPath('foto', fotoPath),
      );
    }

    final streamedResponse =
        await request.send().timeout(const Duration(seconds: 30));

    final response = await http.Response.fromStream(streamedResponse);

    _decodeResponse(response);
  }

  // =====================================================
  // HAPUS BARANG
  // =====================================================

  static Future<void> deleteBarang(String id) async {
    final response = await http
        .delete(
          Uri.parse('$baseUrl/barang/$id'),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 20));

    _decodeResponse(response);
  }

  // =====================================================
  // MENGAMBIL DATA PENYEWAAN
  // =====================================================

  static Future<List<Map<String, dynamic>>> getPenyewaan() async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/penyewaan'),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 20));

    final result = _decodeResponse(response);

    return _parseList(result['data']);
  }

  // =====================================================
  // MENGAMBIL PEMBAYARAN PELANGGAN
  // =====================================================

  static Future<Map<String, dynamic>> getPembayaranPelanggan() async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/pembayaran-pelanggan'),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 20));

    return _decodeResponse(response);
  }

  // =====================================================
  // MENGAMBIL SEMUA PEMBAYARAN ADMIN
  // =====================================================

  static Future<List<Map<String, dynamic>>> getPembayaranAdmin() async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/pembayaran'),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 20));

    final result = _decodeResponse(response);

    return _parseList(result['data']);
  }

  // =====================================================
  // MENGAMBIL TOTAL PEMBAYARAN ADMIN
  // =====================================================

  static Future<int> getTotalPembayaranAdmin() async {
    final data = await getPembayaranAdmin();

    int total = 0;

    for (final pembayaran in data) {
      if (pembayaran['status_pembayaran']?.toString() == 'berhasil') {
        final jumlah = double.tryParse(
              pembayaran['jumlah_bayar']?.toString() ?? '0',
            ) ??
            0;

        total += jumlah.round();
      }
    }

    return total;
  }

  // =====================================================
  // MEMBUAT PEMBAYARAN ADMIN
  // =====================================================

  static Future<Map<String, dynamic>> createPembayaran({
    required String idSewa,
    required int jumlahBayar,
    required String metodePembayaran,
    String jenisPembayaran = 'sewa',
    String statusPembayaran = 'berhasil',
    String? keterangan,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/pembayaran'),
          headers: await _jsonHeaders(),
          body: jsonEncode({
            'id_sewa': idSewa,
            'jenis_pembayaran': jenisPembayaran,
            'jumlah_bayar': jumlahBayar,
            'metode_pembayaran': metodePembayaran,
            'status_pembayaran': statusPembayaran,
            if (keterangan != null && keterangan.trim().isNotEmpty)
              'keterangan': keterangan.trim(),
          }),
        )
        .timeout(const Duration(seconds: 20));

    return _decodeResponse(response);
  }

  // =====================================================
  // MEMBUAT PENYEWAAN
  // =====================================================

  static Future<Map<String, dynamic>> createPenyewaan({
    required String tanggalSewa,
    required String tanggalKembali,
    String? catatan,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/penyewaan'),
          headers: await _jsonHeaders(),
          body: jsonEncode({
            'tanggal_sewa': tanggalSewa,
            'tanggal_kembali': tanggalKembali,
            if (catatan != null && catatan.trim().isNotEmpty)
              'catatan': catatan.trim(),
          }),
        )
        .timeout(const Duration(seconds: 20));

    return _decodeResponse(response);
  }

  // =====================================================
  // MEMBUAT DETAIL PENYEWAAN
  // =====================================================

  static Future<Map<String, dynamic>> createDetailPenyewaan({
    required String idSewa,
    required String idBarang,
    required int jumlah,
    required int durasiHari,
    String kondisiKeluar = 'baik',
    String? idDetailBarang,
    String? keterangan,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/detail-penyewaan'),
          headers: await _jsonHeaders(),
          body: jsonEncode({
            'id_sewa': idSewa,
            'id_barang': idBarang,
            'jumlah': jumlah,
            'durasi_hari': durasiHari,
            'kondisi_keluar': kondisiKeluar,
            if (idDetailBarang != null && idDetailBarang.isNotEmpty)
              'id_detail_barang': idDetailBarang,
            if (keterangan != null && keterangan.trim().isNotEmpty)
              'keterangan': keterangan.trim(),
          }),
        )
        .timeout(const Duration(seconds: 20));

    return _decodeResponse(response);
  }

  // =====================================================
  // UPDATE STATUS PENYEWAAN
  // =====================================================

  static Future<Map<String, dynamic>> updatePenyewaan({
    required String id,
    required String status,
  }) async {
    final response = await http
        .patch(
          Uri.parse('$baseUrl/penyewaan/$id'),
          headers: await _jsonHeaders(),
          body: jsonEncode({
            'status_sewa': status,
          }),
        )
        .timeout(const Duration(seconds: 20));

    return _decodeResponse(response);
  }

  // =====================================================
  // UPDATE KONDISI DETAIL PENYEWAAN
  // =====================================================

  static Future<Map<String, dynamic>> updateDetailPenyewaan({
    required String id,
    required String kondisiMasuk,
    String? keterangan,
  }) async {
    final response = await http
        .patch(
          Uri.parse('$baseUrl/detail-penyewaan/$id'),
          headers: await _jsonHeaders(),
          body: jsonEncode({
            'kondisi_masuk': kondisiMasuk,
            if (keterangan != null) 'keterangan': keterangan,
          }),
        )
        .timeout(const Duration(seconds: 20));

    return _decodeResponse(response);
  }

  // =====================================================
  // PROSES PENGEMBALIAN PENYEWAAN
  // =====================================================

  static Future<Map<String, dynamic>> returnPenyewaan({
    required String id,
    required String tanggalPengembalian,
    String? catatan,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/penyewaan/$id/pengembalian'),
          headers: await _jsonHeaders(),
          body: jsonEncode({
            'tanggal_pengembalian': tanggalPengembalian,
            if (catatan != null && catatan.trim().isNotEmpty)
              'catatan': catatan.trim(),
          }),
        )
        .timeout(const Duration(seconds: 20));

    return _decodeResponse(response);
  }
}
