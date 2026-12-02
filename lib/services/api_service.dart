import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/circuit.dart';
import '../models/driver_standing.dart';

/// Error yang pesannya sudah ramah pengguna (bahasa Indonesia).
class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  static const String baseUrl = 'https://api.jolpi.ca/ergast/f1/2026';
  static const Duration timeout = Duration(seconds: 10);

  final http.Client _client;

  // Client bisa di-inject; di test diganti MockClient.
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<DriverStanding>> fetchDriverStandings() async {
    final data = await _getJson('/driverStandings.json');
    final lists = data['MRData']?['StandingsTable']?['StandingsLists'] as List<dynamic>? ?? [];
    if (lists.isEmpty) return []; // awal musim: belum ada klasemen
    final items = lists[0]['DriverStandings'] as List<dynamic>? ?? [];
    return items.map((e) => DriverStanding.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Circuit>> fetchCircuits() async {
    final data = await _getJson('/circuits.json');
    final items = data['MRData']?['CircuitTable']?['Circuits'] as List<dynamic>? ?? [];
    return items.map((e) => Circuit.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Satu tempat untuk GET + timeout + cek statusCode + terjemahan error.
  Future<Map<String, dynamic>> _getJson(String path) async {
    try {
      final response = await _client.get(Uri.parse('$baseUrl$path')).timeout(timeout);
      if (response.statusCode != 200) {
        throw ApiException('Server sedang bermasalah (kode ${response.statusCode}). Coba lagi nanti.');
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on SocketException {
      throw const ApiException('Tidak ada koneksi internet. Periksa jaringan lalu coba lagi.');
    } on http.ClientException {
      throw const ApiException('Gagal terhubung ke server. Periksa jaringan lalu coba lagi.');
    } on TimeoutException {
      throw const ApiException('Server terlalu lama merespons. Coba lagi.');
    } on FormatException {
      throw const ApiException('Data dari server tidak bisa dibaca.');
    }
  }
}
