// ==================================================================
// FITUR: Profil Pengguna
// Mengambil identitas karyawan (nama, NIP, foto) dari GET /api/user
// untuk dipakai bersama oleh Dashboard dan Settings.
// ==================================================================
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'session_manager.dart';

/// Identitas karyawan yang sedang login.
class UserProfile {
  final String nama;
  final String nip;
  final String jabatan;

  const UserProfile({
    required this.nama,
    required this.nip,
    required this.jabatan,
  });
}

enum ProfileStatus {
  /// Data berhasil diambil.
  ok,

  /// Token hilang/kedaluwarsa — pemanggil harus memaksa logout.
  unauthorized,

  /// Jaringan bermasalah atau server membalas error.
  failed,
}

class ProfileResult {
  final ProfileStatus status;
  final UserProfile? profile;
  final String? message;

  const ProfileResult(this.status, {this.profile, this.message});
}

/// Sumber tunggal data profil. Sebelumnya tiap layar menulis sendiri nama
/// dan foto pengguna secara hardcode, sehingga Dashboard dan Settings bisa
/// menampilkan orang yang berbeda.
class UserProfileService {
  // Cache antar-layar agar pindah tab tidak mengunduh ulang profil & foto.
  // Terikat pada token pemiliknya: begitu akun atau token berganti, cache lama
  // tidak berlaku, sehingga data karyawan lain tidak mungkin tampil.
  static String? _cacheToken;
  static UserProfile? _cacheProfile;
  static Uint8List? _cacheFoto;

  static void _ikatCache(String token) {
    if (_cacheToken == token) return;
    _cacheToken = token;
    _cacheProfile = null;
    _cacheFoto = null;
  }

  /// Mengambil nama & NIP. Tidak pernah melempar exception.
  static Future<ProfileResult> fetch({bool refresh = false}) async {
    try {
      final token = await SessionManager.token();
      if (token == null || token.isEmpty) {
        return const ProfileResult(ProfileStatus.unauthorized);
      }

      _ikatCache(token);
      if (!refresh && _cacheProfile != null) {
        return ProfileResult(ProfileStatus.ok, profile: _cacheProfile);
      }

      final res = await http
          .get(
            Uri.parse(ApiConfig.buildUrl(ApiConfig.getUserEndpoint)),
            headers: SessionManager.authHeaders(token),
          )
          .timeout(const Duration(seconds: 8));

      if (res.statusCode == 401) {
        return const ProfileResult(ProfileStatus.unauthorized);
      }
      if (res.statusCode != 200) {
        return ProfileResult(
          ProfileStatus.failed,
          message: 'Gagal memuat profil (${res.statusCode}).',
        );
      }

      final data = jsonDecode(res.body)['data'];
      final profile = UserProfile(
        nama: (data?['nama_lengkap'] as String?) ?? '-',
        nip: (data?['nip'] as String?) ?? '-',
        jabatan: (data?['jabatan'] as String?) ?? '-',
      );
      // Token bisa berganti selama menunggu respons; jangan simpan data lama.
      if (_cacheToken == token) _cacheProfile = profile;
      return ProfileResult(ProfileStatus.ok, profile: profile);
    } on FormatException {
      return const ProfileResult(
        ProfileStatus.failed,
        message: 'Respons server tidak valid.',
      );
    } catch (_) {
      return const ProfileResult(
        ProfileStatus.failed,
        message: 'Gagal terhubung ke server.',
      );
    }
  }

  /// Foto profil sebagai bytes. Kolom `foto_referensi` di server berisi path
  /// pada disk privat, bukan URL publik, jadi gambar hanya bisa diambil lewat
  /// endpoint ber-otentikasi ini — `NetworkImage` tidak akan bisa memuatnya.
  ///
  /// Mengembalikan null bila foto belum diunggah admin (404) atau gagal
  /// diunduh; itu kondisi normal, bukan error yang perlu ditampilkan.
  static Future<Uint8List?> fetchPhoto({bool refresh = false}) async {
    try {
      final token = await SessionManager.token();
      if (token == null || token.isEmpty) return null;

      _ikatCache(token);
      if (!refresh && _cacheFoto != null) return _cacheFoto;

      final res = await http
          .get(
            Uri.parse(
              ApiConfig.buildUrl(ApiConfig.referencePhotoEndpoint),
            ),
            headers: SessionManager.authHeaders(token),
          )
          .timeout(const Duration(seconds: 8));

      if (res.statusCode != 200 || res.bodyBytes.isEmpty) return null;
      if (_cacheToken == token) _cacheFoto = res.bodyBytes;
      return res.bodyBytes;
    } catch (_) {
      return null;
    }
  }
}
