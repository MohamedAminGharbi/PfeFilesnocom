// Handles network requests and API communication with the backend.

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {

  static const String baseUrl = 'https://ungangrened-iris-cosmogonic.ngrok-free.dev/api';

  static Future<Map<String, dynamic>> login(String cinOrEmail, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true'
        },
        body: jsonEncode({
          'cin_or_email': cinOrEmail,
          'password': password,
        }),
      );

      print('Login Response Status: ${response.statusCode}');
      print('Login Response Body: ${response.body}');
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['token'] != null) {

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', data['token']);

        if (data['user'] != null) {
          final user = data['user'];
          await prefs.setString('user_id', user['id']?.toString() ?? '');
          await prefs.setString('user_cin', user['cin_or_email']?.toString() ?? '');
          await prefs.setString('user_name', user['full_name']?.toString() ?? '');
          await prefs.setString('user_role', user['role']?.toString() ?? '');
          await prefs.setString('user_email', user['email']?.toString() ?? '');
          await prefs.setString('user_telephone', user['telephone']?.toString() ?? '');
          await prefs.setString('user_niveau', user['niveau']?.toString() ?? '');
          await prefs.setString('user_department', user['department']?.toString() ?? '');
          await prefs.setString('user_specialite', user['specialite']?.toString() ?? '');
          await prefs.setString('user_classe', user['classe']?.toString() ?? '');
          await prefs.setString('user_profile_picture', user['profile_picture']?.toString() ?? '');
        }

        return {'success': true, 'data': data};
      } else {
        print('Login failed: ${data['message']}');
        return {'success': false, 'message': data['message'] ?? 'Identifiants incorrects'};
      }
    } catch (e) {
      print('Login error: $e');
      return {'success': false, 'message': 'Erreur de connexion au serveur'};
    }
  }

  static Future<Map<String, dynamic>> googleLogin(String email, String fullName, String photoUrl) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/google'),
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true'
        },
        body: jsonEncode({
          'email': email,
          'full_name': fullName,
          'profile_picture': photoUrl
        }),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['token'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', data['token']);

        if (data['user'] != null) {
          final user = data['user'];
          await prefs.setString('user_id', user['id']?.toString() ?? '');
          await prefs.setString('user_cin', user['cin_or_email']?.toString() ?? '');
          await prefs.setString('user_name', user['full_name']?.toString() ?? '');
          await prefs.setString('user_role', user['role']?.toString() ?? '');
          await prefs.setString('user_email', user['email']?.toString() ?? '');
          await prefs.setString('user_telephone', user['telephone']?.toString() ?? '');
          await prefs.setString('user_niveau', user['niveau']?.toString() ?? '');
          await prefs.setString('user_department', user['department']?.toString() ?? '');
          await prefs.setString('user_specialite', user['specialite']?.toString() ?? '');
          await prefs.setString('user_classe', user['classe']?.toString() ?? '');
          await prefs.setString('user_profile_picture', user['profile_picture']?.toString() ?? '');
        }

        return {'success': true, 'data': data};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Erreur de connexion'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur serveur'};
    }
  }

  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/forgot-password'),
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true'
        },
        body: jsonEncode({'email': email}),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      return {'success': response.statusCode == 200, 'message': data['message'], 'simulated_code': data['simulated_code']};
    } catch (e) {
      return {'success': false, 'message': 'Erreur serveur'};
    }
  }

  static Future<Map<String, dynamic>> verifyResetCode(String email, String code) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/verify-reset-code'),
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true'
        },
        body: jsonEncode({'email': email, 'code': code}),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      return {'success': response.statusCode == 200, 'message': data['message']};
    } catch (e) {
      return {'success': false, 'message': 'Erreur serveur'};
    }
  }

  static Future<Map<String, dynamic>> resetPassword(String email, String code, String newPassword) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/reset-password'),
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true'
        },
        body: jsonEncode({'email': email, 'code': code, 'newPassword': newPassword}),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      return {'success': response.statusCode == 200, 'message': data['message']};
    } catch (e) {
      return {'success': false, 'message': 'Erreur serveur'};
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_id');
    await prefs.remove('user_cin');
    await prefs.remove('user_name');
    await prefs.remove('user_role');
    await prefs.remove('user_email');
    await prefs.remove('user_telephone');
    await prefs.remove('user_niveau');
    await prefs.remove('user_department');
    await prefs.remove('user_specialite');
    await prefs.remove('user_classe');
    await prefs.remove('user_profile_picture');
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    return token != null && token.isNotEmpty;
  }

  static Future<Map<String, dynamic>> uploadProfilePicture(String userId, File imageFile) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/auth/upload-avatar'));
      request.headers['ngrok-skip-browser-warning'] = 'true';
      request.fields['userId'] = userId;

      request.files.add(await http.MultipartFile.fromPath(
        'avatar',
        imageFile.path,
        contentType: MediaType('image', 'jpeg'),
      ));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_profile_picture', data['profile_picture']);
        return {'success': true, 'url': data['profile_picture']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Erreur lors du téléchargement'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion serveur'};
    }
  }

  static Future<Map<String, dynamic>> changePassword(String userId, String oldPassword, String newPassword) async {
    try {
      print('Attempting to change password for userId: $userId');
      final response = await http.post(
        Uri.parse('$baseUrl/auth/change-password'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true'
        },
        body: jsonEncode({
          'userId': userId,
          'oldPassword': oldPassword,
          'newPassword': newPassword,
        }),
      ).timeout(const Duration(seconds: 10));

      print('Change Password Response Status: ${response.statusCode}');

      if (response.body.isEmpty) {
        return {'success': false, 'message': 'Le serveur a renvoyé une réponse vide'};
      }

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': data['message'] ?? 'Réussite'};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Erreur lors du changement de mot de passe'};
      }
    } catch (e) {
      print('Change password exception: $e');
      if (e is SocketException) {
        return {'success': false, 'message': 'Impossible de contacter le serveur. Vérifiez votre connexion IP: $baseUrl'};
      }
      return {'success': false, 'message': 'Erreur de connexion au serveur ($e)'};
    }
  }

  static Future<Map<String, dynamic>> getChatRooms() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final response = await http.get(
        Uri.parse('$baseUrl/chat/rooms'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'ngrok-skip-browser-warning': 'true'
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'rooms': data['rooms']};
      } else {
        return {'success': false, 'message': 'Erreur serveur'};
      }
    } catch (e) {
      print('getChatRooms exception: $e');
      return {'success': false, 'message': 'Erreur de connexion'};
    }
  }

  static Future<Map<String, dynamic>> getChatMessages(String roomId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final response = await http.get(
        Uri.parse('$baseUrl/chat/rooms/$roomId/messages'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'ngrok-skip-browser-warning': 'true'
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {'success': true, 'messages': data['messages']};
      } else {
        return {'success': false, 'message': 'Erreur serveur'};
      }
    } catch (e) {
      print('getChatMessages exception: $e');
      return {'success': false, 'message': 'Erreur de connexion'};
    }
  }

  static Future<Map<String, dynamic>> uploadChatFile(File file) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/chat/upload'));
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['ngrok-skip-browser-warning'] = 'true';

      request.files.add(await http.MultipartFile.fromPath(
        'file',
        file.path,
      ));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'fileUrl': data['fileUrl'], 'fileType': data['fileType']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Erreur lors du téléchargement'};
      }
    } catch (e) {
      print('uploadChatFile error: $e');
      return {'success': false, 'message': 'Erreur de connexion serveur'};
    }
  }

  static Future<Map<String, dynamic>> generate2FA() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final response = await http.post(
        Uri.parse('$baseUrl/auth/2fa/generate'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'ngrok-skip-browser-warning': 'true'
        },
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'secret': data['secret'], 'qr_code': data['qr_code']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Erreur lors de la génération'};
      }
    } catch (e) {
      print('generate2FA error: $e');
      return {'success': false, 'message': 'Erreur de connexion'};
    }
  }

  static Future<Map<String, dynamic>> enable2FA(String tokenCode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final authToken = prefs.getString('auth_token');

      final response = await http.post(
        Uri.parse('$baseUrl/auth/2fa/enable'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $authToken',
          'ngrok-skip-browser-warning': 'true'
        },
        body: jsonEncode({'token': tokenCode}),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success']) {
        return {'success': true, 'message': data['message']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Code invalide'};
      }
    } catch (e) {
      print('enable2FA error: $e');
      return {'success': false, 'message': 'Erreur de connexion'};
    }
  }

  static Future<Map<String, dynamic>> verifyLogin2FA(int userId, String tokenCode) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login/verify-2fa'),
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true'
        },
        body: jsonEncode({'userId': userId, 'token': tokenCode}),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'token': data['token'], 'user': data['user']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Code invalide'};
      }
    } catch (e) {
      print('verifyLogin2FA error: $e');
      return {'success': false, 'message': 'Erreur de connexion'};
    }
  }

  static Future<List<dynamic>> getAnnouncements() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/public/announcements'),
        headers: {'ngrok-skip-browser-warning': 'true'},
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['announcements'] ?? [];
      }
      return [];
    } catch (e) { print('API Error: $e'); return []; }
  }

  static Future<List<dynamic>> getDocuments() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/public/documents'),
        headers: {'ngrok-skip-browser-warning': 'true'},
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['documents'] ?? [];
      }
      return [];
    } catch (e) { print('API Error: $e'); return []; }
  }

  static Future<List<dynamic>> getJobOffers() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/public/job-offers'),
        headers: {'ngrok-skip-browser-warning': 'true'},
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['offers'] ?? [];
      }
      return [];
    } catch (e) { print('API Error: $e'); return []; }
  }

  static Future<List<dynamic>> getExams() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/public/exams'),
        headers: {'ngrok-skip-browser-warning': 'true'},
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['exams'] ?? [];
      }
      return [];
    } catch (e) { print('API Error: $e'); return []; }
  }

  static Future<List<dynamic>> getDeliberation(String studentId) async {
    if (studentId.isEmpty) return [];
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/public/deliberation/$studentId'),
        headers: {'ngrok-skip-browser-warning': 'true'},
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['results'] ?? [];
      }
      return [];
    } catch (e) { print('API Error: $e'); return []; }
  }

  static Future<List<dynamic>> getSchedule(String classe) async {
    if (classe.isEmpty) return [];
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/schedule/$classe'),
        headers: {'ngrok-skip-browser-warning': 'true'},
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['schedule'] ?? [];
      }
      return [];
    } catch (e) { print('API Error: $e'); return []; }
  }

  static Future<Map<String, dynamic>> getNotificationSettings(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/auth/notifications/settings/$userId'),
        headers: {'ngrok-skip-browser-warning': 'true'},
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {'success': false};
    } catch (e) {
      print('getNotificationSettings error: $e');
      return {'success': false};
    }
  }

  static Future<Map<String, dynamic>> updateNotificationSettings(String userId, bool push, bool email) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/auth/notifications/settings/$userId'),
        headers: {'Content-Type': 'application/json', 'ngrok-skip-browser-warning': 'true'},
        body: jsonEncode({'push_notifications': push, 'email_notifications': email}),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {'success': false};
    } catch (e) {
      print('updateNotificationSettings error: $e');
      return {'success': false};
    }
  }
}
