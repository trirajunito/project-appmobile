import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';

class SessionService {
  static const String _keyToken = "user_token";
  static const String _keySchoolCode = "school_code";
  static const String _keyUserId = "user_id";
  static const String _keyUserName = "user_name";
  static const String _keyTimestamp = "login_time";
  static const int sessionDurationMinutes = 720; // 12 jam

  /// ✅ Simpan session utama (token, kode sekolah, nama user)
  static Future<void> saveSession(
    String token,
    String schoolCode, {
    String? userName,
    String? userId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
    await prefs.setString(_keySchoolCode, schoolCode);
    await prefs.setInt(_keyTimestamp, DateTime.now().millisecondsSinceEpoch);

    if (userName != null && userName.isNotEmpty) {
      await prefs.setString(_keyUserName, userName);
    }

    if (userId != null && userId.isNotEmpty) {
      await prefs.setString(_keyUserId, userId);
    }

    print("✅ Session saved: user=$userName, school=$schoolCode");
  }

  /// ✅ Simpan user ID (opsional jika diset terpisah)
  static Future<void> saveUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserId, userId);
  }

  /// ✅ Simpan nama user (opsional)
  static Future<void> saveUserName(String userName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserName, userName);
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserId);
  }

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName);
  }

  /// ✅ Ambil seluruh session aktif (token, schoolCode, user info)
  static Future<Map<String, dynamic>?> getSession() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString(_keyToken);
    final schoolCode = prefs.getString(_keySchoolCode);
    final userName = prefs.getString(_keyUserName);
    final userId = prefs.getString(_keyUserId);
    final timestamp = prefs.getInt(_keyTimestamp);

    if (token == null || schoolCode == null || timestamp == null) {
      print("⚠️ Session belum ada atau tidak lengkap");
      return null;
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final diffMinutes = (now - timestamp) / (1000 * 60);

    if (diffMinutes > sessionDurationMinutes) {
      print("⚠️ Session expired (${diffMinutes.toStringAsFixed(0)} menit)");
      await clearSession();
      return null;
    } else {
      await refreshSessionTime(); // perpanjang waktu
    }

    // ✅ Jika user name belum ada, ambil ulang dari AuthService
    String? fixedUserName = userName;
    if (fixedUserName == null || fixedUserName.isEmpty) {
      final meData = await AuthService.me().catchError((_) => null);
      final meName = meData?["data"]?["name"];
      if (meName != null) {
        fixedUserName = meName;
        await saveUserName(meName);
      }
    }

    return {
      "token": token,
      "schoolCode": schoolCode,
      "userName": fixedUserName,
      "userId": userId,
    };
  }

  /// ✅ Ambil token langsung
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  /// ✅ Ambil kode sekolah
  static Future<String?> getSchoolCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keySchoolCode);
  }

  /// ✅ Perbarui waktu login agar tidak expired
  static Future<void> refreshSessionTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyTimestamp, DateTime.now().millisecondsSinceEpoch);
  }

  /// ✅ Hapus session tanpa menghapus prefs lain
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keySchoolCode);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserName);
    await prefs.remove(_keyTimestamp);
    print("🧹 Session cleared");
  }

  /// ✅ Hapus semua data di SharedPreferences
  static Future<void> clearAllPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    print("🧹 Semua SharedPreferences sudah dihapus");
  }

  /// ✅ Cek apakah session masih aktif
  static Future<bool> hasActiveSession() async {
    final session = await getSession();
    return session != null;
  }
}
