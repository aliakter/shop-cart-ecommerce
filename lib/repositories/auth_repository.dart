import 'dart:convert';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:shop_cart/constants.dart';
import 'package:shop_cart/models/user.dart';
import '../models/business_type_response.dart';

class AuthRepository {
  final String baseUrl;
  String? _authToken; // in-memory cache

  AuthRepository({
    String? baseUrl,
  }) : baseUrl = (() {
          final fallback = 'https://multi-vendor-backend-beta.vercel.app';
          final b = baseUrl;
          if (b == null) return fallback;
          final trimmed = b.trim();
          if (trimmed.isEmpty) return fallback;
          // Remove trailing slashes for consistent join
          return trimmed.replaceAll(RegExp(r'/+$'), '').replaceAll(RegExp(r'/+$'), '');
        })();

  Future<String> getDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id;
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      return iosInfo.identifierForVendor ?? 'unknown';
    }
    return 'unknown_device';
  }

  Future<BusinessTypeResponse> fetchBusinessType() async {
    final uri = Uri.parse('${Constant.baseUrl}/api/admin/business-types');

    final resp = await http.get(uri, headers: {
      'Accept': 'application/json',
    });
    if (resp.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(resp.body);
      return BusinessTypeResponse.fromJson(body);
    } else {
      throw Exception('Failed to BusinessType: ${resp.body}');
    }
  }

  // Check store username availability
  Future<bool> isStoreUsernameAvailable(String username) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final url = _buildUri('/api/customer/vendor-request/username-available?username=${Uri.encodeQueryComponent(username)}');
    try {
      final resp = await http
          .get(url, headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      })
          .timeout(const Duration(seconds: 15));
      print('USERNAME AVAIL RESP [${resp.statusCode}]: ${resp.body}');
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('Failed to check username availability');
      }
      final map = jsonDecode(resp.body) as Map<String, dynamic>;
      // common shapes: { available: true } or { data: { available: true } }
      final data = (map['data'] ?? map) as Map<String, dynamic>;
      final available = (data['available'] ?? data['isAvailable'] ?? data['ok'] ?? false) as bool;
      return available;
    } catch (e) {
      print('USERNAME AVAIL ERROR: $e');
      rethrow;
    }
  }

  // Fetch existing vendor documents and statuses
  Future<List<Map<String, dynamic>>> fetchVendorDocuments() async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final url = _buildUri('/api/customer/vendor-request/documents');
    try {
      final resp = await http
          .get(url, headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      })
          .timeout(const Duration(seconds: 20));
      print('VENDOR DOCS RESP [${resp.statusCode}]: ${resp.body}');
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('Failed to fetch vendor documents');
      }
      final map = jsonDecode(resp.body) as Map<String, dynamic>;
      final data = (map['data'] ?? map['documents'] ?? []) as List<dynamic>;
      return data.map<Map<String, dynamic>>((e) => (e as Map).cast<String, dynamic>()).toList();
    } catch (e) {
      print('VENDOR DOCS ERROR: $e');
      rethrow;
    }
  }

  // Submit store info and documents (URL-based)
  Future<Map<String, dynamic>> submitVendorStoreInfoAndDocuments({
    required Map<String, dynamic> store,
    required List<Map<String, String>> documents,
  }) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final url = _buildUri('/api/customer/vendor-request/store/submit');
    final body = jsonEncode({
      'store': store,
      'documents': documents,
    });
    try {
      final resp = await http
          .post(url, headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      }, body: body)
          .timeout(const Duration(seconds: 30));
      print('STORE SUBMIT RESP [${resp.statusCode}]: ${resp.body}');
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('Failed to submit store info and documents');
      }
      final map = jsonDecode(resp.body) as Map<String, dynamic>;
      return (map['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    } catch (e) {
      print('STORE SUBMIT ERROR: $e');
      rethrow;
    }
  }

  // Submit only documents (docs re-submission) without sending store data again
  Future<Map<String, dynamic>> submitVendorDocumentsOnly({
    required List<Map<String, String>> documents,
  }) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final url = _buildUri('/api/customer/vendor-request/store/submit');
    final body = jsonEncode({
      'documents': documents,
    });
    try {
      final resp = await http
          .post(url, headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      }, body: body)
          .timeout(const Duration(seconds: 30));
      print('DOCS ONLY SUBMIT RESP [${resp.statusCode}]: ${resp.body}');
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('Failed to submit documents only');
      }
      final map = jsonDecode(resp.body) as Map<String, dynamic>;
      return (map['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    } catch (e) {
      print('DOCS ONLY SUBMIT ERROR: $e');
      rethrow;
    }
  }

  // Send OTP to vendor email for credentials setup
  Future<void> sendVendorCredentialsOtp(String email) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final url = _buildUri('/api/customer/vendor-request/credentials/send-otp');
    final body = jsonEncode({ 'email': email });
    try {
      final resp = await http.post(url, headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      }, body: body).timeout(const Duration(seconds: 20));
      print('CRED SEND OTP RESP [${resp.statusCode}]: ${resp.body}');
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('Failed to send credentials OTP');
      }
    } catch (e) {
      print('CRED SEND OTP ERROR: $e');
      rethrow;
    }
  }

  // Verify credentials OTP; returns resetToken required for setting password
  Future<String> verifyVendorCredentialsOtp({required String email, String? otp}) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final url = _buildUri('/api/customer/vendor-request/credentials/verify-otp');
    final bodyMap = <String, dynamic>{ 'email': email };
    if (otp != null && otp.isNotEmpty) bodyMap['otp'] = otp; // backend may ignore
    try {
      final resp = await http
          .post(url, headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      }, body: jsonEncode(bodyMap))
          .timeout(const Duration(seconds: 20));
      print('CRED VERIFY OTP RESP [${resp.statusCode}]: ${resp.body}');
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw 'Failed to verify credentials OTP';
      }
      final map = jsonDecode(resp.body) as Map<String, dynamic>;
      final data = (map['data'] ?? {}) as Map<String, dynamic>;
      final tokenStr = (data['resetToken'] ?? data['token'] ?? '').toString();
      if (tokenStr.isEmpty) throw Exception('resetToken missing');
      return tokenStr;
    } catch (e) {
      print('CRED VERIFY OTP ERROR: $e');
      rethrow;
    }
  }

  // Add vendor login credentials using resetToken
  Future<String> addVendorCredentials({required String email, required String password, required String resetToken}) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final url = _buildUri('/api/customer/vendor-request/credentials');
    final body = jsonEncode({
      'email': email,
      'password': password,
      'resetToken': resetToken,
    });
    try {
      final resp = await http
          .post(url, headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      }, body: body).timeout(const Duration(seconds: 20));
      print('CRED ADD RESP [${resp.statusCode}]: ${resp.body}');
      final map = jsonDecode(resp.body) as Map<String, dynamic>;
      final message = map['message']?.toString() ?? 'Unknown error';

      if (resp.statusCode < 200 || resp.statusCode >= 300 || map['success'] != true) {
        throw message;
      }
      return resp.body;
    } catch (e) {
      print('CRED ADD ERROR: $e');
      rethrow;
    }
  }

  // Normalize mobile number to include +91 and strip separators
  String _normalizeMobile(String input) {
    String p = input.trim();
    p = p.replaceAll(RegExp(r'[^0-9+]'), '');
    p = p.replaceFirst(RegExp(r'^0+'), '');
    if (p.isEmpty) return '+91';
    if (p.startsWith('+')) return p;
    if (p.length == 10) return '+91$p';
    if (p.length == 12 && p.startsWith('91')) return '+$p';
    return p.startsWith('91') ? '+$p' : '+91$p';
  }

  Uri _buildUri(String path) {
    final base = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
    final p = path.startsWith('/') ? path.substring(1) : path;
    return Uri.parse(base).resolve(p);
  }

 /* Future<User> loadCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('current_user');
    if (userJson != null) {
      return User.fromJson(jsonDecode(userJson));
    } else {
      return await createGuestUser();
    }
  }
*/
  Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user', jsonEncode(user.toJson()));
  }

  /// Clears only the locally cached store-setup related fields so you can re-enter store info
  /// without logging out. Optionally clears the username as well.
  Future<void> clearStoreSetupCache({bool clearUsername = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('current_user');
    if (userJson == null) return;
    try {
      final map = (jsonDecode(userJson) as Map).cast<String, dynamic>();
      map['storeName'] = null;
      map['storePinCode'] = null;
      map['storeCity'] = null;
      map['storeState'] = null;
      map['storeAddress'] = null;
      map['storeCoverImage'] = null;
      map['storeProfile'] = null;
      if (clearUsername) map['username'] = null;
      // Social URLs left intact; add here if you want them cleared too:
      // map['facebookUrl'] = null; map['instagramUrl'] = null; map['youtubeUrl'] = null;
      await prefs.setString('current_user', jsonEncode(map));
    } catch (_) {
      // ignore malformed cache silently
    }
  }

  Future<User> _createLocalGuestFallback(String deviceId) async {
    final user = User(
      id: 'guest_$deviceId',
      role: UserRole.guest,
      deviceId: deviceId,
      status: 'PENDING',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await saveUser(user);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('guest_device_id', deviceId);
    return user;
  }

  Future<User> registerGuestIfNeeded() async {
    final deviceId = await getDeviceId();
    final prefs = await SharedPreferences.getInstance();
    final storedDeviceId = prefs.getString('guest_device_id');

    // If guest already registered on this device, try to fetch fresh user or reuse stored user
    if (storedDeviceId == deviceId) {
      final existing = prefs.getString('current_user');
      if (existing != null) {
        return User.fromJson(jsonDecode(existing));
      }
      try {
        final fetched = await fetchGuestUser(deviceId);
        await saveUser(fetched);
        return fetched;
      } catch (_) {
        return _createLocalGuestFallback(deviceId);
      }
    }

    // Register guest via backend
    final url = Uri.parse('$baseUrl/api/customer/guest');
    try {
      final resp = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'deviceId': deviceId}),
      );
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final map = jsonDecode(resp.body) as Map<String, dynamic>;
        final data = map['data'] as Map<String, dynamic>?
          ?? {'id': 'guest_$deviceId', 'role': 'GUEST', 'status': 'PENDING'};
        final role = _mapRole((data['role'] ?? 'GUEST').toString());
        final user = User(
          id: (data['id'] ?? data['_id'] ?? 'guest_$deviceId').toString(),
          role: role,
          deviceId: deviceId,
          status: (data['status'] ?? 'PENDING').toString(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await saveUser(user);
        await prefs.setString('guest_device_id', deviceId);
        return user;
      }
      // On non-2xx, fallback local
      return _createLocalGuestFallback(deviceId);
    } catch (_) {
      // Network error fallback
      return _createLocalGuestFallback(deviceId);
    }
  }

  Future<User> fetchGuestUser(String deviceId) async {
    final url = Uri.parse('$baseUrl/api/customer/guest/$deviceId');
    final resp = await http.get(url);
    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      final map = jsonDecode(resp.body) as Map<String, dynamic>;
      final data = map['data'] as Map<String, dynamic>?
          ?? {'id': 'guest_$deviceId', 'role': 'GUEST', 'status': 'PENDING'};
      final role = _mapRole((data['role'] ?? 'GUEST').toString());
      return User(
        id: (data['id'] ?? data['_id'] ?? 'guest_$deviceId').toString(),
        role: role,
        deviceId: deviceId,
        status: (data['status'] ?? 'PENDING').toString(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }
    throw Exception('Failed to fetch guest user');
  }

  Future<User> registerCustomer({
    required String deviceId,
    required String firstName,
    required String lastName,
    required String mobile,
    required String email,
    required String pinCode,
    required String city,
    required String state,
    required String address,
    required String otp,
  }) async {
    if (otp != '123456') throw Exception('Invalid OTP');
    final currentUser = await loadCurrentUser();
    final updatedUser = currentUser.copyWith(
      role: UserRole.customer,
      firstName: firstName,
      lastName: lastName,
      phone: mobile,
      email: email,
      pinCode: pinCode,
      city: city,
      state: state,
      address: address,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      status: 'active',
    );
    await saveUser(updatedUser);
    return updatedUser;
  }

  Future<String> sendOtp(String phoneNumber) async {
    final url = _buildUri('/api/customer/auth/send-otp');
    try {
  final mobile = _normalizeMobile(phoneNumber);
  print('AuthRepository baseUrl: $baseUrl');
  print('working on otp send in repo before req:$phoneNumber');
  print('AuthRepository.sendOtp -> normalized mobile: $mobile');
    final resp = await http
      .post(
        url,
        headers: {'Content-Type': 'application/json'},
  body: jsonEncode({'mobile': mobile}),
    )
      .timeout(const Duration(minutes: 20));
      print('working on otp send in repo');
      // Print raw response for debugging as requested
      // ignore: avoid_print
      print('SEND OTP RESP [${resp.statusCode}]: ${resp.body}');
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        // Many backends just send a message; we can use phoneNumber as correlation id
        return 'otp_for_$phoneNumber';
      }
      throw Exception('Failed to send OTP');
    } catch (e) {
  print('SEND OTP ERROR: $e');
      rethrow;
    }
  }

  Future<User> verifyOtp({
    required String phoneNumber,
    required String otp,
    required String verificationId,
    Map<String, dynamic>? userData,
  }) async {
  final url = _buildUri('/api/customer/auth/login');
    try {
      final mobile = _normalizeMobile(phoneNumber);
      print('AuthRepository.verifyOtp -> normalized mobile: $mobile');
      final resp = await http
          .post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'mobile': mobile, 'otp': otp}),
      )
          .timeout(const Duration(minutes: 20));
      // Print raw response as requested
      // ignore: avoid_print
      print('VERIFY OTP RESP [${resp.statusCode}]: ${resp.body}');
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('OTP verification failed');
      }

      final map = jsonDecode(resp.body) as Map<String, dynamic>;
      final data = (map['data'] ?? {}) as Map<String, dynamic>;
      final token = data['authToken'] as String?;
      if (token != null && token.isNotEmpty) {
        await _saveAuthToken(token);
        // Mask log
        final head = token.length > 8 ? token.substring(0, 8) : token;
        print('VERIFY OTP: auth token saved (${head}...)');
      }

      // Map backend user to app User; prefer data.user if present
      final current = await loadCurrentUser();
      final userJson = (data['user'] as Map<String, dynamic>?) ?? <String, dynamic>{};
      final roleRaw = (userJson['role'] ?? data['role'] ?? 'CUSTOMER').toString();
      final role = _mapRole(roleRaw);
      final updatedUser = current.copyWith(
        id: (userJson['id'] ?? data['id'] ?? data['_id'] ?? current.id).toString(),
        role: role,
        phone: (userJson['mobile'] as String?) ?? phoneNumber,
        firstName: (userJson['firstName'] as String?) ?? (data['firstName'] as String?),
        lastName: (userJson['lastName'] as String?) ?? (data['lastName'] as String?),
        email: (userJson['email'] as String?) ?? (data['email'] as String?),
        city: (userJson['city'] as String?) ?? (data['city'] as String?),
        state: (userJson['state'] as String?) ?? (data['state'] as String?),
        address: (userJson['address'] as String?) ?? (data['address'] as String?),
        status: (userJson['status'] ?? data['status'] ?? 'active').toString(),
        updatedAt: DateTime.now(),
      );
      await saveUser(updatedUser);
      return updatedUser;
    } catch (e) {
  print('VERIFY OTP ERROR: $e');
      rethrow;
    }
  }

  // Verify OTP for guest vendor registration flow
  Future<bool> verifyGuestOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    final url = _buildUri('/api/customer/auth/guest-verify');
    try {
      final mobile = _normalizeMobile(phoneNumber);
      print('GUEST VERIFY -> normalized mobile: $mobile');
      final resp = await http
          .post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'mobile': mobile, 'otp': otp}),
      )
          .timeout(const Duration(minutes: 20));
      print('GUEST VERIFY RESP [${resp.statusCode}]: ${resp.body}');
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('Guest OTP verification failed');
      }

      final map = jsonDecode(resp.body) as Map<String, dynamic>;
      final data = (map['data'] ?? {}) as Map<String, dynamic>;
      final token = (data['authToken'] ?? data['token']) as String?;
      if (token != null && token.isNotEmpty) {
        await _saveAuthToken(token);
        final head = token.length > 8 ? token.substring(0, 8) : token;
        print('GUEST VERIFY: auth token saved (${head}...)');
      }

      // Optionally update local user with verified phone
      try {
        final current = await loadCurrentUser();
        final userJson = (data['user'] as Map<String, dynamic>?) ?? <String, dynamic>{};
        final updatedUser = current.copyWith(
          phone: (userJson['mobile'] as String?) ?? mobile,
          firstName: userJson['firstName'] as String? ?? current.firstName,
          lastName: userJson['lastName'] as String? ?? current.lastName,
          email: userJson['email'] as String? ?? current.email,
          updatedAt: DateTime.now(),
        );
        await saveUser(updatedUser);
      } catch (_) {
        // ignore local update failures
      }

      return true;
    } catch (e) {
      print('GUEST VERIFY ERROR: $e');
      rethrow;
    }
  }

  Future<void> _saveAuthToken(String token) async {
    _authToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> clearAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _authToken = null;
    print("AuthRepository: cleared auth token and user data.");
  }

  // Fetch required documents for vendor store setup; fallback to sample
  Future<List<Map<String, dynamic>>> fetchVendorDocumentRequirements() async {
    final url = _buildUri('/api/customer/vendor-request/documents');
    try {
      final token = await getAuthToken();
        print('token:$token');
      final resp = await http
          .get(url, headers: {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      })
          .timeout(const Duration(minutes: 20));
      print('DOC REQS RESP [${resp.statusCode}]: ${resp.body}');
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final map = jsonDecode(resp.body) as Map<String, dynamic>;
        final data = (map['data'] ?? map['requirements'] ?? []) as List<dynamic>;
        return data.map<Map<String, dynamic>>((e) => (e as Map).cast<String, dynamic>()).toList();
      }
    } catch (e) {
      print('DOC REQS ERROR: $e');
    }
    return [
     
    ];
  }

  // Check current vendor request status from backend
  Future<Map<String, dynamic>> fetchVendorRequestStatus() async {
    final token = await getAuthToken();
  print('token:$token');
    if (token == null || token.isEmpty) {
      throw Exception('Missing auth token');
    }
    final url = _buildUri('/api/customer/vendor-request/status');
    try {
      final resp = await http
          .get(url, headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      })
          .timeout(const Duration(seconds: 20));
      print('VENDOR STATUS RESP [${resp.statusCode}]: ${resp.body}');
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('Failed to fetch vendor request status');
      }
      final map = jsonDecode(resp.body) as Map<String, dynamic>;
      final data = (map['data'] ?? {}) as Map<String, dynamic>;
      // Normalize status
      final status = (data['status'] ?? data['vendorStatus'] ?? data['state'] ?? '').toString();
      return {
        ...data,
        'status': status.toUpperCase(),
      };
    } catch (e) {
      print('VENDOR STATUS ERROR: $e');
      rethrow;
    }
  }

  // Submit store setup with optional images and documents
  Future<Map<String, dynamic>> submitStoreSetu({
    required String storeName,
    required String pinCode,
    required String city,
    required String state,
    required String address,
    String? storeDescription,
    String? coverImagePath,
    String? profileImagePath,
    List<Map<String, dynamic>> documents = const [],
  }) async {
    final token = await getAuthToken();
    final url = _buildUri('/api/customer/vendor/store/setup');
    try {
      final req = http.MultipartRequest('POST', url);
      if (token != null && token.isNotEmpty) {
        req.headers['Authorization'] = 'Bearer $token';
      }
      req.fields['storeName'] = storeName;
      req.fields['pinCode'] = pinCode;
      req.fields['city'] = city;
      req.fields['state'] = state;
      req.fields['address'] = address;
      if (storeDescription != null && storeDescription.isNotEmpty) {
        // Backend field name may vary; try a common key
        req.fields['description'] = storeDescription;
      }
      if (coverImagePath != null && coverImagePath.isNotEmpty) {
        req.files.add(await http.MultipartFile.fromPath('coverImage', coverImagePath));
      }
      if (profileImagePath != null && profileImagePath.isNotEmpty) {
        req.files.add(await http.MultipartFile.fromPath('profileImage', profileImagePath));
      }
      for (var i = 0; i < documents.length; i++) {
        final d = documents[i];
        final key = (d['key'] ?? 'doc_$i').toString();
        final name = (d['name'] ?? '').toString();
        final path = (d['path'] ?? '').toString();
        req.fields['documents[$i][key]'] = key;
        req.fields['documents[$i][name]'] = name;
        if (path.isNotEmpty) {
          req.files.add(await http.MultipartFile.fromPath('documents[$i][file]', path));
        }
      }
      final streamed = await req.send().timeout(const Duration(minutes: 20));
      final resp = await http.Response.fromStream(streamed);
      print('STORE SETUP RESP [${resp.statusCode}]: ${resp.body}');
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final map = jsonDecode(resp.body) as Map<String, dynamic>;
        return (map['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
      }
      throw Exception('Store setup failed');
    } catch (e) {
      print('STORE SETUP ERROR: $e');
      rethrow;
    }
  }

  Future<String?> getAuthToken() async {
    if (_authToken != null && _authToken!.isNotEmpty) return _authToken;
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
    return _authToken;
  }

  // Fetch the latest authenticated user from backend and persist locally
  Future<User> fetchCurrentUser() async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) {
      return loadCurrentUser();
    }
    final url = _buildUri('/api/customer/profile');
    try {
      final resp = await http
          .get(url, headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      })
          .timeout(const Duration(seconds: 15));
      print('FETCH PROFILE RESP [${resp.statusCode}]: ${resp.body}');
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('Failed to fetch profile');
      }
      final map = jsonDecode(resp.body) as Map<String, dynamic>;
      final data = (map['data'] ?? {}) as Map<String, dynamic>;
      final userJson = (data['user'] ?? data) as Map<String, dynamic>;
      final current = await loadCurrentUser();
      final roleStr = (userJson['role'] ?? current.role?.toString().split('.').last ?? 'customer').toString();
      final updated = current.copyWith(
        id: (userJson['id'] ?? userJson['_id'] ?? current.id).toString(),
        role: _mapRole(roleStr),
        firstName: userJson['firstName'] as String? ?? current.firstName,
        lastName: userJson['lastName'] as String? ?? current.lastName,
        email: userJson['email'] as String? ?? current.email,
        phone: (userJson['mobile'] as String?) ?? (userJson['phone'] as String?) ?? current.phone,
        city: userJson['city'] as String? ?? current.city,
        state: userJson['state'] as String? ?? current.state,
        address: userJson['address'] as String? ?? current.address,
        status: (userJson['status'] ?? current.status)?.toString(),
        storeName: userJson['storeName'] as String? ?? current.storeName,
        storeAddress: userJson['storeAddress'] as String? ?? current.storeAddress,
        updatedAt: DateTime.now(),
      );
      await saveUser(updated);
      return updated;
    } catch (e) {
      print('FETCH PROFILE ERROR: $e');
      return loadCurrentUser();
    }
  }

  // Fetch the latest authenticated user from backend without persisting locally
  Future<User> fetchCurrentUserNoCache() async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) {
      return loadCurrentUser();
    }
    final url = _buildUri('/api/customer/profile');
    try {
      final resp = await http
          .get(url, headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      })
          .timeout(const Duration(seconds: 15));
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('Failed to fetch profile');
      }
      final map = jsonDecode(resp.body) as Map<String, dynamic>;
      final data = (map['data'] ?? {}) as Map<String, dynamic>;
      final userJson = (data['user'] ?? data) as Map<String, dynamic>;
      final current = await loadCurrentUser();
      final roleStr = (userJson['role'] ?? current.role?.toString().split('.').last ?? 'customer').toString();
      final updated = current.copyWith(
        id: (userJson['id'] ?? userJson['_id'] ?? current.id).toString(),
        role: _mapRole(roleStr),
        firstName: userJson['firstName'] as String? ?? current.firstName,
        lastName: userJson['lastName'] as String? ?? current.lastName,
        email: userJson['email'] as String? ?? current.email,
        phone: (userJson['mobile'] as String?) ?? (userJson['phone'] as String?) ?? current.phone,
        city: userJson['city'] as String? ?? current.city,
        state: userJson['state'] as String? ?? current.state,
        address: userJson['address'] as String? ?? current.address,
        status: (userJson['status'] ?? current.status)?.toString(),
        storeName: userJson['storeName'] as String? ?? current.storeName,
        storeAddress: userJson['storeAddress'] as String? ?? current.storeAddress,
        updatedAt: DateTime.now(),
      );
      return updated;
    } catch (_) {
      return loadCurrentUser();
    }
  }

  Future<Map<String, dynamic>> requestVendorAsGuest({
    required String firstName,
    required String lastName,
    required String mobile,
    String? email,
    required String address,
    required String pinCode,
    required String city,
    required String state,
    String country = 'India',
    required String storeName,
    required String storeBusinessType,
    required String storeAddress,
    required String storePinCode,
    required String storeCity,
    required String storeState,
    String storeCountry = 'India',
    String? facebookUrl,
    String? instagramUrl,
    String? youtubeUrl,
  }) async {
    final url = _buildUri('/api/customer/vendor-request/guest');
    final normalizedMobile = _normalizeMobile(mobile);
    final body = <String, dynamic>{
      'firstName': firstName,
      'lastName': lastName,
      'mobile': normalizedMobile,
      if (email != null && email.isNotEmpty) 'email': email,
      'address': address,
      'pinCode': pinCode,
      'city': city,
      'state': state,
      'country': country,
      'storeName': storeName,
      'businessType': storeBusinessType,
      'storeAddress': storeAddress,
      'storePinCode': storePinCode,
      'storeCity': storeCity,
      'storeState': storeState,
      'storeCountry': storeCountry,
      if (facebookUrl != null && facebookUrl.isNotEmpty) 'facebookUrl': facebookUrl,
      if (instagramUrl != null && instagramUrl.isNotEmpty) 'instagramUrl': instagramUrl,
      if (youtubeUrl != null && youtubeUrl.isNotEmpty) 'youtubeUrl': youtubeUrl,
    };
    try {
      print('VENDOR GUEST REQ: $body');
      final resp = await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ).timeout(const Duration(minutes: 20));
      print('VENDOR GUEST RESP [${resp.statusCode}]: ${resp.body}');
      final map = jsonDecode(resp.body) as Map<String, dynamic>;
      if (resp.statusCode < 200 || resp.statusCode >= 300 || (map['success'] == false)) {
        final msg = map['message'] ?? 'Vendor request failed';
        throw Exception(msg);
      }
      return map['data'] as Map<String, dynamic>? ?? <String, dynamic>{};
    } catch (e) {
      print('VENDOR GUEST ERROR: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> requestVendorAsCustomer({
    required String firstName,
    required String lastName,
    required String mobile,
    required String address,
    required String pinCode,
    required String city,
    required String state,
    String country = 'India',
    required String storeName,
    required String storeBusinessType,
    required String storeAddress,
    required String storePinCode,
    required String storeCity,
    required String storeState,
    String storeCountry = 'India',
    String? facebookUrl,
    String? instagramUrl,
    String? youtubeUrl,
  }) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final url = _buildUri('/api/customer/vendor-request');
    print('api path:$url $token');
    final normalizedMobile = _normalizeMobile(mobile);
    final body = <String, dynamic>{
      'firstName': firstName,
      'lastName': lastName,
      'mobile': normalizedMobile,
      'address': address,
      'pinCode': pinCode,
      'city': city,
      'state': state,
      'country': country,
      'storeName': storeName,
      'businessType': storeBusinessType,
      'storeAddress': storeAddress,
      'storePinCode': storePinCode,
      'storeCity': storeCity,
      'storeState': storeState,
      'storeCountry': storeCountry,
      if (facebookUrl != null && facebookUrl.isNotEmpty) 'facebookUrl': facebookUrl,
      if (instagramUrl != null && instagramUrl.isNotEmpty) 'instagramUrl': instagramUrl,
      if (youtubeUrl != null && youtubeUrl.isNotEmpty) 'youtubeUrl': youtubeUrl,
    };
    try {
      print('VENDOR CUSTOMER REQ: $body');
      final resp = await http.post(url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(minutes: 20));
      print('VENDOR CUSTOMER RESP [${resp.statusCode}]: ${resp.body}');
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('Customer vendor request failed');
      }
      final map = jsonDecode(resp.body) as Map<String, dynamic>;
      return map['data'] as Map<String, dynamic>? ?? <String, dynamic>{};
    } catch (e) {
      print('VENDOR CUSTOMER ERROR: $e');
      rethrow;
    }
  }

  Future<User> updateProfile({
    required String firstName,
    required String lastName,
    String? email,
    String? city,
    String? state,
    String? address,
  }) async {
    
    final token = await getAuthToken();
    if (token == null || token.isEmpty) {
      throw Exception('Missing auth token');
    }
    final url = _buildUri('/api/customer/profile');
    final body = <String, dynamic>{
      'firstName': firstName,
      'lastName': lastName,
      if (email != null && email.isNotEmpty) 'email': email,
      if (city != null && city.isNotEmpty) 'city': city,
      if (state != null && state.isNotEmpty) 'state': state,
      if (address != null && address.isNotEmpty) 'address': address,
    };
    try {
      print('UPDATE PROFILE REQ: $body');
      final resp = await http
          .put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      )
          .timeout(const Duration(minutes: 20));
      print('UPDATE PROFILE RESP [${resp.statusCode}]: ${resp.body}');
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('Update profile failed');
      }
      final map = jsonDecode(resp.body) as Map<String, dynamic>;
      // Some backends return updated user under data or data.user
      final data = (map['data'] ?? {}) as Map<String, dynamic>;
      final userJson = (data['user'] ?? data) as Map<String, dynamic>;
      final current = await loadCurrentUser();
      final updated = current.copyWith(
        firstName: userJson['firstName'] as String? ?? firstName,
        lastName: userJson['lastName'] as String? ?? lastName,
        email: userJson['email'] as String? ?? email,
        city: userJson['city'] as String? ?? city,
        state: userJson['state'] as String? ?? state,
        address: userJson['address'] as String? ?? address,
        updatedAt: DateTime.now(),
      );
      await saveUser(updated);
      return updated;
    } catch (e) {
      print('UPDATE PROFILE ERROR: $e');
      rethrow;
    }
  }

  UserRole _mapRole(String raw) {
    switch (raw.toLowerCase()) {
      case 'guest':
      case 'guests':
      case 'g':
      case 'guest_user':
      case 'guestuser':
        return UserRole.guest;
      case 'vendorpending':
      case 'vendor_pending':
      case 'pending':
        return UserRole.vendorPending;
      case 'vendor':
        return UserRole.vendor;
      case 'customer':
      default:
        return UserRole.customer;
    }
  }

  Future<User> submitVendorApplication(String userId, Map<String, dynamic> vendorData) async {
    return updateUser(userId, {
      'role': 'vendorPending',
      ...vendorData,
      'status': 'pending',
    });
  }

  Future<User> approveVendor(String userId) async {
    return updateUser(userId, {'role': 'vendor', 'status': 'approved'});
  }

  Future<User> completeVendorProfile(String userId, Map<String, dynamic> profileData) async {
    return updateUser(userId, profileData);
  }

  // Load current user from persistent storage; register guest if none
  Future<User> loadCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('current_user');
    if (userJson != null) {
      return User.fromJson(jsonDecode(userJson));
    }
    // Ensure guest is registered and persisted
    return registerGuestIfNeeded();
  }

  Future<User> updateUser(String userId, Map<String, dynamic> userData) async {
    final currentUser = await loadCurrentUser();
    if (currentUser.id != userId) throw Exception('User ID mismatch');

    UserRole newRole = currentUser.role ?? UserRole.customer;
    if (userData['role'] != null) {
      newRole = _mapRole(userData['role'].toString());
    }

    final updatedUser = currentUser.copyWith(
      role: newRole,
      firstName: userData['firstName'] ?? currentUser.firstName,
      lastName: userData['lastName'] ?? currentUser.lastName,
      email: userData['email'] ?? currentUser.email,
      pinCode: userData['pinCode'] ?? currentUser.pinCode,
      city: userData['city'] ?? currentUser.city,
      state: userData['state'] ?? currentUser.state,
      address: userData['address'] ?? currentUser.address,
      storeName: userData['storeName'] ?? currentUser.storeName,
      storePinCode: userData['storePinCode'] ?? currentUser.storePinCode,
      storeCity: userData['storeCity'] ?? currentUser.storeCity,
      storeState: userData['storeState'] ?? currentUser.storeState,
      storeAddress: userData['storeAddress'] ?? currentUser.storeAddress,
      facebookUrl: userData['facebookUrl'] ?? currentUser.facebookUrl,
      instagramUrl: userData['instagramUrl'] ?? currentUser.instagramUrl,
      youtubeUrl: userData['youtubeUrl'] ?? currentUser.youtubeUrl,
      profileImage: userData['profileImage'] ?? currentUser.profileImage,
      storeCoverImage: userData['storeCoverImage'] ?? currentUser.storeCoverImage,
      storeProfile: userData['storeProfile'] ?? currentUser.storeProfile,
      updatedAt: DateTime.now(),
      status: userData['status'] ?? currentUser.status,
    );
    await saveUser(updatedUser);
    return updatedUser;
  }
  static User getDefaultUser() {
    return User(
      id: '1',
      role: UserRole.customer,
      deviceId: 'device_123',
      username: '',
      phone: '888-847-7619',
      email: 'tesh619@gmail.com',
      firstName: '',
      lastName: '',
      pinCode: '400001',
      city: 'Mumbai',
      state: 'Maharashtra',
      address: '123 Main St, Mumbai, Maharashtra 400001',
      storeName: 'Reece Boutique',
      storePinCode: '400001',
      storeCity: 'Mumbai',
      storeState: 'Maharashtra',
      storeAddress: '123 Main St, Mumbai, Maharashtra 400001',
      profileImage: null,
      storeProfile: null,
      storeCoverImage: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      status: 'active',
    );
  }

  static List<User> getDefaultUsers() {
    return [
      User(
        id: '1',
        role: UserRole.vendor,
        deviceId: 'device_123',
        username: '',
        phone: '888-847-7619',
        email: 'tesh619@gmail.com',
        firstName: '',
        lastName: '',
        pinCode: '400001',
        city: 'Mumbai',
        state: 'Maharashtra',
        address: '123 Main St, Mumbai, Maharashtra 400001',
        storeName: 'Qoyyum Essentials',
        storePinCode: '400001',
        storeCity: 'Mumbai',
        storeState: 'Maharashtra',
        storeAddress: '123 Main St, Mumbai, Maharashtra 400001',
        profileImage: null,
        storeProfile: 'assets/images/cloth_logo.webp',
        storeCoverImage: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        status: 'active',
      ),
      User(
        id: '2',
        role: UserRole.vendor,
        deviceId: 'device_456',
        username: '@freshmart',
        phone: '999-123-4567',
        email: 'freshmart@gmail.com',
        firstName: 'Ravi',
        lastName: 'K',
        pinCode: '110001',
        city: 'Delhi',
        state: 'Delhi',
        address: '45 Market St, Connaught Place, Delhi 110001',
        storeName: 'Fresh Mart',
        storePinCode: '110001',
        storeCity: 'Delhi',
        storeState: 'Delhi',
        storeAddress: '45 Market St, Connaught Place, Delhi 110001',
        profileImage: null,
        storeProfile: 'assets/images/mart.jpeg',
        storeCoverImage: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        status: 'active',
      ),
    ];
  }
  

  Future<List<Map<String, dynamic>>> getDocumentTypes() async {
    final token = await getAuthToken();
    print('token:$token');
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final url = _buildUri('/api/customer/document-types');
    final resp = await http.get(url, headers: {
      'Authorization': 'Bearer $token',
    });
    if (resp.statusCode == 200) {
      final map = jsonDecode(resp.body);
      return List<Map<String, dynamic>>.from(map['data']['data']);
    } else {
      throw Exception('Failed to fetch document types: ${resp.body}');
    }
  }

  // Upload multiple files and return their URLs (supports various response shapes)
  Future<List<String>> uploadMultipleDocuments(List<File> files) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final url = _buildUri('/api/user/upload/multiple');
    final req = http.MultipartRequest('POST', url);
    req.headers['Authorization'] = 'Bearer $token';
    for (final f in files) {
      req.files.add(await http.MultipartFile.fromPath('files', f.path));
    }
    final streamed = await req.send();
    final resp = await http.Response.fromStream(streamed);
    print('UPLOAD MULTIPLE RESP [${resp.statusCode}]: ${resp.body}');
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception('Failed to upload files: ${resp.statusCode} ${resp.body}');
    }
    try {
      final decoded = jsonDecode(resp.body);
      List<dynamic> arr = [];
      if (decoded is List) {
        arr = decoded;
      } else if (decoded is Map<String, dynamic>) {
        dynamic d = decoded['data'];
        // Handle nested shapes like { data: { urls: [...] } }
        if (d is Map<String, dynamic>) {
          d = d['urls'] ?? d['files'] ?? d['items'] ?? d['result'] ?? d['data'];
        }
        d ??= decoded['urls'] ?? decoded['files'] ?? decoded['items'] ?? decoded['result'];
        if (d is List) {
          arr = d;
        } else if (decoded.containsKey('url') || decoded.containsKey('fileUrl') || decoded.containsKey('secure_url')) {
          arr = [decoded];
        } else if (d is Map<String, dynamic>) {
          // If still a map, try common single object keys
          arr = [d];
        }
      }
      final urls = <String>[];
      for (final it in arr) {
        if (it is String) {
          urls.add(it);
          continue;
        }
        if (it is Map) {
          final m = it;
          final u = (m['fileUrl'] ?? m['url'] ?? m['secure_url'] ?? m['location'] ?? m['href'])?.toString();
          if (u != null && u.isNotEmpty) urls.add(u);
        }
      }
      if (urls.isEmpty) {
        throw Exception('Upload succeeded but no URLs found in response');
      }
      print("asdfafsdfsda:asdfasfa : adfasdfa: ${urls}");
      return urls;
    } catch (e) {
      print('UPLOAD MULTIPLE PARSE ERROR: $e');
      rethrow;
    }
  }

  Future<void> submitStoreSetup(
    Map<String, dynamic> store,
    List<Map<String, dynamic>> documents, {
    File? coverImage,
    File? profileImage,
  }) async {
    final token = await getAuthToken();
    print('Token: $token');
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final url = _buildUri('/api/customer/vendor-request/store/submit');
    final request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';

    // Add store data as JSON
    request.fields['store'] = jsonEncode(store);

    // Add cover and profile images
    if (coverImage != null) {
      request.files.add(await http.MultipartFile.fromPath('coverImage', coverImage.path));
    }
    if (profileImage != null) {
      request.files.add(await http.MultipartFile.fromPath('profileImage', profileImage.path));
    }

    // Add documents
    for (var i = 0; i < documents.length; i++) {
      final doc = documents[i];
      if (doc.containsKey('file')) {
        request.files.add(await http.MultipartFile.fromPath(
          'documents[$i][file]',
          doc['file'],
          filename: doc['documentType'] + '.pdf',
        ));
        request.fields['documents[$i][documentType]'] = doc['documentType'];
      } else if (doc.containsKey('fileUrl')) {
        request.fields['documents[$i][documentType]'] = doc['documentType'];
        request.fields['documents[$i][fileUrl]'] = doc['fileUrl'];
      }
    }

    print('SUBMIT STORE SETUP REQUEST: store=${jsonEncode(store)}, documents=$documents, coverImage=${coverImage?.path}, profileImage=${profileImage?.path}');
    final response = await request.send();
    final respStr = await response.stream.bytesToString();
    print('SUBMIT STORE SETUP RESP [${response.statusCode}]: $respStr');

    if (response.statusCode != 200) {
      throw Exception('Failed to submit store setup: ${response.statusCode} - $respStr');
    }
  }


Future<void> submitStore() async {
  final url = Uri.parse("https://multi-vendor-backend-production.up.railway.app/api/customer/vendor-request/store/submit");
 final token = await getAuthToken();
  final body = {
    "store": {
      "userName": "myshop123",
      "storeName": "testinf",
      "description": "this is for rge rerubf",
      "returnPolicy": "30 days",
      "shippingDay": 3,
      "address": "221B Baker Street",
      "city": "London",
      "state": "London",
      "country": "UK",
      "pinCode": "NW16XE",
      "coverImage": "https://res.cloudinary.com/di6r722sv/image/upload/v1756198396/xn9hh52ig4xb8ijsbrpq.png",
      "profileImage": "https://res.cloudinary.com/di6r722sv/image/upload/v1756198396/xn9hh52ig4xb8ijsbrpq.png"
    },
    "documents": [
      {
        "documentType": "Adharcard",
        "fileUrl": "https://res.cloudinary.com/di6r722sv/raw/upload/v1756198495/c9od99eluhtfl8ndqhqq.pdf"
      },
      {
        "documentType": "IdCard",
        "fileUrl": "https://res.cloudinary.com/di6r722sv/raw/upload/v1756198495/c9od99eluhtfl8ndqhqq.pdf"
      }
    ]
  };

  final response = await http.post(
    url,
    headers: {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    },
    body: jsonEncode(body),
  );

  print("STATUS: ${response.statusCode}");
  print("RESP: ${response.body}");
}

  Future<List<Map<String, dynamic>>> getMyDocuments() async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final url = _buildUri('/api/customer/vendor-request/documents');
    final resp = await http.get(url, headers: {
      'Authorization': 'Bearer $token',
    });
    if (resp.statusCode == 200) {
      final map = jsonDecode(resp.body);
      return List<Map<String, dynamic>>.from(map['data']);
    } else {
      throw Exception('Failed to fetch documents: ${resp.body}');
    }
  }

  Future<String> uploadFile(File file) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final request = http.MultipartRequest('POST', _buildUri('/api/upload'));
    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    final response = await request.send();
    if (response.statusCode == 200) {
      final respStr = await response.stream.bytesToString();
      final json = jsonDecode(respStr);
      return json['secure_url'] ?? json['url'] ?? '';
    } else {
      throw Exception('Failed to upload file: ${response.statusCode}');
    }
  }

}
/*import 'dart:convert';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:shop_cart/models/user.dart';

class AuthRepository {
  final String baseUrl;
  String? _authToken;

  AuthRepository({
    String? baseUrl,
  }) : baseUrl = (() {
          final fallback = 'https://multi-vendor-backend-production.up.railway.app';
          final b = baseUrl;
          if (b == null) return fallback;
          final trimmed = b.trim();
          if (trimmed.isEmpty) return fallback;
          return trimmed.replaceAll(RegExp(r'/+$'), '');
        })();

  Future<String> getDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id;
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      return iosInfo.identifierForVendor ?? 'unknown';
    }
    return 'unknown_device';
  }

  Future<bool> isStoreUsernameAvailable(String username) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final url = _buildUri('/api/customer/vendor-request/username-available?username=${Uri.encodeQueryComponent(username)}');
    try {
      final resp = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));
      print('USERNAME AVAIL RESP [${resp.statusCode}]: ${resp.body}');
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('Failed to check username availability: ${resp.body}');
      }
      final map = jsonDecode(resp.body) as Map<String, dynamic>;
      final data = map.containsKey('data') ? map['data'] : map;
      return data['available'] == true;
    } catch (e) {
      print('USERNAME AVAIL ERR: $e');
      throw Exception('Failed to check username availability: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getDocumentTypes() async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final url = _buildUri('/api/customer/document-types');
    final resp = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
    print('GET DOCUMENT TYPES RESP [${resp.statusCode}]: ${resp.body}');
    if (resp.statusCode == 200) {
      final map = jsonDecode(resp.body);
      return List<Map<String, dynamic>>.from(map['data']['data']);
    } else {
      throw Exception('Failed to fetch document types: ${resp.body}');
    }
  }

  Future<void> submitStoreSetup(
    Map<String, dynamic> store,
    List<Map<String, dynamic>> documents, {
    File? coverImage,
    File? profileImage,
  }) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final url = _buildUri('/api/customer/vendor-request/store/submit');
    final request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';

    // Add store data as JSON
    request.fields['store'] = jsonEncode(store);

    // Add cover and profile images
    if (coverImage != null) {
      request.files.add(await http.MultipartFile.fromPath('coverImage', coverImage.path));
    }
    if (profileImage != null) {
      request.files.add(await http.MultipartFile.fromPath('profileImage', profileImage.path));
    }

    // Add documents
    for (var i = 0; i < documents.length; i++) {
      final doc = documents[i];
      if (doc.containsKey('file')) {
        request.files.add(await http.MultipartFile.fromPath(
          'documents[$i][file]',
          doc['file'],
          filename: doc['documentType'] + '.pdf',
        ));
        request.fields['documents[$i][documentType]'] = doc['documentType'];
      } else if (doc.containsKey('fileUrl')) {
        request.fields['documents[$i][documentType]'] = doc['documentType'];
        request.fields['documents[$i][fileUrl]'] = doc['fileUrl'];
      }
    }

    print('SUBMIT STORE SETUP REQUEST: store=${jsonEncode(store)}, documents=$documents, coverImage=${coverImage?.path}, profileImage=${profileImage?.path}');
    final response = await request.send();
    final respStr = await response.stream.bytesToString();
    print('SUBMIT STORE SETUP RESP [${response.statusCode}]: $respStr');

    if (response.statusCode != 200) {
      throw Exception('Failed to submit store setup: ${response.statusCode} - $respStr');
    }
  }

  Future<List<Map<String, dynamic>>> getMyDocuments() async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final url = _buildUri('/api/customer/vendor-request/documents');
    final resp = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
    print('GET MY DOCUMENTS RESP [${resp.statusCode}]: ${resp.body}');
    if (resp.statusCode == 200) {
      final map = jsonDecode(resp.body);
      return List<Map<String, dynamic>>.from(map['data']);
    } else {
      throw Exception('Failed to fetch documents: ${resp.body}');
    }
  }

  Future<User> fetchCurrentUserNoCache() async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) return getDefaultUser();
    final url = _buildUri('/api/customer/profile');
    final resp = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
    print('FETCH USER RESP [${resp.statusCode}]: ${resp.body}');
    if (resp.statusCode == 200) {
      final map = jsonDecode(resp.body);
      return User.fromJson(map['data']);
    } else {
      return getDefaultUser();
    }
  }

  Future<void> clearStoreSetupCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('store_setup_cache');
  }

  Future<List<Map<String, dynamic>>> fetchVendorDocumentRequirements() async {
    return getDocumentTypes();
  }

  Future<List<Map<String, dynamic>>> fetchVendorDocuments() async {
    return getMyDocuments();
  }

  Future<void> submitVendorStoreInfoAndDocuments({
    required Map<String, dynamic> store,
    required List<Map<String, dynamic>> documents,
  }) async {
    return submitStoreSetup(store, documents);
  }

  Future<User> loadCurrentUser() async {
    return fetchCurrentUserNoCache();
  }

  Future<User> updateUser(String userId, Map<String, dynamic> data) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final url = _buildUri('/api/customer/profile');
    final resp = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(data),
    );
    print('UPDATE USER RESP [${resp.statusCode}]: ${resp.body}');
    if (resp.statusCode == 200) {
      final map = jsonDecode(resp.body);
      return User.fromJson(map['data']);
    } else {
      throw Exception('Failed to update user: ${resp.body}');
    }
  }

  Future<bool> verifyGuestOtp({required String phoneNumber, required String otp}) async {
    final url = _buildUri('/api/customer/verify-guest-otp');
    final resp = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'phoneNumber': phoneNumber,
        'otp': otp,
      }),
    );
    print('VERIFY GUEST OTP RESP [${resp.statusCode}]: ${resp.body}');
    if (resp.statusCode == 200) {
      final map = jsonDecode(resp.body);
      _authToken = map['token'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _authToken!);
      return true;
    } else {
      throw Exception('Failed to verify guest OTP: ${resp.body}');
    }
  }

  Future<User> completeVendorProfile(String userId, Map<String, dynamic> data) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final url = _buildUri('/api/customer/vendor-profile');
    final resp = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(data),
    );
    print('COMPLETE VENDOR PROFILE RESP [${resp.statusCode}]: ${resp.body}');
    if (resp.statusCode == 200) {
      final map = jsonDecode(resp.body);
      return User.fromJson(map['data']);
    } else {
      throw Exception('Failed to complete vendor profile: ${resp.body}');
    }
  }

  Future<User> approveVendor(String userId) async {
    final token = await getAuthToken();
    if (token == null || token.isEmpty) throw Exception('Missing auth token');
    final url = _buildUri('/api/customer/approve-vendor/$userId');
    final resp = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
    print('APPROVE VENDOR RESP [${resp.statusCode}]: ${resp.body}');
    if (resp.statusCode == 200) {
      final map = jsonDecode(resp.body);
      return User.fromJson(map['data']);
    } else {
      throw Exception('Failed to approve vendor: ${resp.body}');
    }
  }

  Uri _buildUri(String path) {
    return Uri.parse('$baseUrl$path');
  }

  Future<String?> getAuthToken() async {
    if (_authToken != null) return _authToken;
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
    return _authToken;
  }

  static User getDefaultUser() {
    return User(
      id: 'default_id',
      role: UserRole.customer,
      deviceId: 'default_device',
      username: '@default',
      phone: '123-456-7890',
      email: 'default@example.com',
      firstName: 'Default',
      lastName: 'User',
      pinCode: '00000',
      city: 'Default City',
      state: 'Default State',
      address: 'Default Address',
      storeName: 'Default Store',
      storePinCode: '00000',
      storeCity: 'Default City',
      storeState: 'Default State',
      storeAddress: 'Default Store Address',
      profileImage: null,
      storeProfile: null,
      storeCoverImage: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      status: 'active',
    );
  }

  static List<User> getDefaultUsers() {
    return [
      User(
        id: '1',
        role: UserRole.vendor,
        deviceId: 'device_123',
        username: '@superstar',
        phone: '888-847-7619',
        email: 'tesh619@gmail.com',
        firstName: 'Mitesh',
        lastName: 'G',
        pinCode: '400001',
        city: 'Mumbai',
        state: 'Maharashtra',
        address: '123 Main St, Mumbai, Maharashtra 400001',
        storeName: 'Qoyyum Essentials',
        storePinCode: '400001',
        storeCity: 'Mumbai',
        storeState: 'Maharashtra',
        storeAddress: '123 Main St, Mumbai, Maharashtra 400001',
        profileImage: null,
        storeProfile: 'assets/images/cloth_logo.webp',
        storeCoverImage: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        status: 'active',
      ),
      User(
        id: '2',
        role: UserRole.vendor,
        deviceId: 'device_456',
        username: '@freshmart',
        phone: '999-123-4567',
        email: 'freshmart@gmail.com',
        firstName: 'Ravi',
        lastName: 'K',
        pinCode: '110001',
        city: 'Delhi',
        state: 'Delhi',
        address: '45 Market St, Connaught Place, Delhi 110001',
        storeName: 'Fresh Mart',
        storePinCode: '110001',
        storeCity: 'Delhi',
        storeState: 'Delhi',
        storeAddress: '45 Market St, Connaught Place, Delhi 110001',
        profileImage: null,
        storeProfile: 'assets/images/mart.jpeg',
        storeCoverImage: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        status: 'active',
      ),
    ];
  }
}*/