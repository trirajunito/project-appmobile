import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const String _keyToken = "user_token";
  static const String _keySchoolCode = "school_code";
  static const String _keyTimestamp = "login_time";
  static const int sessionDurationMinutes = 15; // durasi session 15 menit

  /// ✅ Simpan session login (token, kode sekolah, & waktu login)
  static Future<void> saveSession(String token, String schoolCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
    await prefs.setString(_keySchoolCode, schoolCode);
    await prefs.setInt(_keyTimestamp, DateTime.now().millisecondsSinceEpoch);
  }

  /// ✅ Ambil session aktif, sekaligus cek apakah sudah expired
  static Future<Map<String, String>?> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_keyToken);
    final schoolCode = prefs.getString(_keySchoolCode);
    final timestamp = prefs.getInt(_keyTimestamp);

    // Jika salah satu tidak ada, berarti belum login
    if (token == null || schoolCode == null || timestamp == null) return null;

    // Hitung berapa menit sejak login
    final now = DateTime.now().millisecondsSinceEpoch;
    final diffMinutes = (now - timestamp) / (1000 * 60);

    // Jika lebih dari durasi, hapus session
    if (diffMinutes > sessionDurationMinutes) {
      await clearSession();
      return null;
    }

    return {"token": token, "schoolCode": schoolCode};
  }

  /// ✅ Perbarui waktu session tanpa ubah token (agar tetap aktif)
  static Future<void> refreshSessionTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyTimestamp, DateTime.now().millisecondsSinceEpoch);
  }

  /// ✅ Hapus hanya data session (bukan semua data prefs)
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keySchoolCode);
    await prefs.remove(_keyTimestamp);
  }
}
