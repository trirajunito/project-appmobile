import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const String _keyToken = "user_token";
  static const String _keySchoolCode = "school_code";
  static const String _keyUserId = "user_id";
  static const String _keyTimestamp = "login_time";
  static const int sessionDurationMinutes = 15; // durasi session 15 menit

  /// ✅ Simpan session login (token, kode sekolah, & waktu login)
  static Future<void> saveSession(String token, String schoolCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
    await prefs.setString(_keySchoolCode, schoolCode);
    await prefs.setInt(_keyTimestamp, DateTime.now().millisecondsSinceEpoch);
  }

  /// ✅ Simpan user_id (buat absensi)
  static Future<void> saveUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserId, userId);
  }

  /// ✅ Ambil user_id aktif
  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserId);
  }

  /// ✅ Ambil session aktif, sekaligus cek apakah sudah expired
  static Future<Map<String, String>?> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_keyToken);
    final schoolCode = prefs.getString(_keySchoolCode);
    final timestamp = prefs.getInt(_keyTimestamp);

    if (token == null || schoolCode == null || timestamp == null) return null;

    final now = DateTime.now().millisecondsSinceEpoch;
    final diffMinutes = (now - timestamp) / (1000 * 60);

    if (diffMinutes > sessionDurationMinutes) {
      await clearSession();
      return null;
    }

    return {"token": token, "schoolCode": schoolCode};
  }

  /// ✅ Ambil hanya token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  /// ✅ Ambil kode sekolah aktif
  static Future<String?> getSchoolCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keySchoolCode);
  }

  /// ✅ Perbarui waktu session tanpa ubah token
  static Future<void> refreshSessionTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyTimestamp, DateTime.now().millisecondsSinceEpoch);
  }

  /// ✅ Hapus data session
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keySchoolCode);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyTimestamp);
  }

  /// 🧹 Hapus semua data SharedPreferences
  static Future<void> clearAllPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
