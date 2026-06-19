import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

// class StorageService extends GetxService {
//   static const String _isLoggedInKey = "is_logged_in";
//   static const String _userTokenKey = "auth_token";
//
//   late SharedPreferences _prefs;
//
//   Future<StorageService> init() async {
//     try {
//       _prefs = await SharedPreferences.getInstance();
//       await FirebaseCrashlytics.instance.log('StorageService ready');
//     } catch (e, stack) {
//       await FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
//       rethrow;
//     }
//     return this;
//   }
//
//   Future<void> saveLoginStatus(bool isLoggedIn, {String? token}) async {
//     try {
//       await _prefs.setBool(_isLoggedInKey, isLoggedIn);
//       if (token != null && token.isNotEmpty) {
//         await _prefs.setString(_userTokenKey, token);
//       }
//     } catch (e, stack) {
//       await FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
//     }
//   }
//
//   Future<bool> isLoggedIn() async {
//     try {
//       return _prefs.getBool(_isLoggedInKey) ?? false;
//     } catch (e, stack) {
//       await FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
//       return false;
//     }
//   }
//
//   Future<String?> getAuthToken() async {
//     try {
//       return _prefs.getString(_userTokenKey);
//     } catch (e, stack) {
//       await FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
//       return null;
//     }
//   }
//
//   Future<void> clearAuthData() async {
//     try {
//       await _prefs.remove(_isLoggedInKey);
//       await _prefs.remove(_userTokenKey);
//     } catch (e, stack) {
//       await FirebaseCrashlytics.instance.recordError(e, stack, fatal: false);
//     }
//   }
// }

///orginal code
class StorageService extends GetxService {
  static const String _isLoggedInKey = "is_logged_in";
  static const String _userTokenKey = "auth_token";

  late SharedPreferences _prefs;

  /// Initialize the service. Must be called before using any other method.
  Future<StorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }


  Future<void> saveUserPremiumStatus(bool isPremium, String expiryDate) async {
    await _prefs.setBool('is_premium', isPremium);
    // Optional: Cache expiration date to verify offline
    await _prefs.setString('premium_expires_at', expiryDate);
  }

  Future<bool?> getUserPremiumStatus() async {
    return _prefs.getBool("is_premium");
  }

  /// Save login status and optional auth token.
  Future<void> saveLoginStatus(bool isLoggedIn, {String? token}) async {
    await _prefs.setBool(_isLoggedInKey, isLoggedIn);
    if (token != null && token.isNotEmpty) {
      await _prefs.setString(_userTokenKey, token);
    }
  }

  /// Used by Splash Screen to decide where to navigate.
  Future<bool> isLoggedIn() async {
    return _prefs.getBool(_isLoggedInKey) ?? false;
  }

  /// Get the saved auth token, or null if none exists.
  Future<String?> getAuthToken() async {
    return _prefs.getString(_userTokenKey);
  }

  /// Clear all auth data (used during logout).
  Future<void> clearAuthData() async {
    await _prefs.remove(_isLoggedInKey);
    await _prefs.remove(_userTokenKey);

    print("is_logged_in: ${_prefs.getBool(_isLoggedInKey)}");
    print("auth_token: ${_prefs.getString(_userTokenKey)}");
  }
}

// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:get/get.dart';
//
// class StorageService extends GetxService {
//   static const String _isLoggedInKey = "is_logged_in";
//   static const String _userTokenKey = "auth_token";
//   late SharedPreferences _prefs;
//
//   // Create an init method
//   Future<StorageService> init() async {
//     _prefs = await SharedPreferences.getInstance();
//     return this;
//   }
//
//   Future<void> saveLoginStatus(bool isLoggedIn, {String? token}) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool(_isLoggedInKey, isLoggedIn);
//     if (token != null) {
//       await prefs.setString(_userTokenKey, token);
//     }
//   }
//
//   // Used by Splash Screen to decide where to go
//   Future<bool> isLoggedIn() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getBool(_isLoggedInKey) ?? false;
//   }
//
//
//   Future<String?> getAuthToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(_userTokenKey);
//   }
//
//
//
//   Future<void> clearAuthData() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(_isLoggedInKey);
//     await prefs.remove(_userTokenKey);
//     // OR prefs.clear(); to wipe everything
//   }
// }