import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'database_service.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:1337';

  // ============================================================
  // TOKEN / UTILISATEUR
  // ============================================================

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt');
  }

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  static Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('username');
  }

  static Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('email');
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // ============================================================
  // REGISTER
  // ============================================================

  static Future<Map<String, dynamic>> register({
    required String username,
    required String phone,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/local/register'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
      }),
    );

    debugPrint('REGISTER STATUS = ${response.statusCode}');
    debugPrint('REGISTER BODY = ${response.body}');

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      try {
        final data = jsonDecode(response.body);

        throw Exception(
          data['error']?['message'] ??
              'Erreur lors de la création du compte',
        );
      } catch (e) {
        throw Exception('Erreur inscription : $e');
      }
    }

    final data = jsonDecode(response.body);

    final jwt = data['jwt'];
    final user = data['user'];

    if (jwt == null || user == null) {
      throw Exception('Réponse invalide du serveur');
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('jwt', jwt);
    await prefs.setInt('user_id', user['id']);

    await prefs.setString(
      'username',
      user['username'] ?? username,
    );

    await prefs.setString(
      'email',
      user['email'] ?? email,
    );

    // Enregistrement du téléphone
    await updateUserPhone(
      userId: user['id'],
      phone: phone,
      token: jwt,
    );

    debugPrint('INSCRIPTION RÉUSSIE');
    debugPrint('USER ID = ${user['id']}');

    return {
      'jwt': jwt,
      'user': user,
    };
  }

  // ============================================================
  // UPDATE PHONE
  // ============================================================

  static Future<void> updateUserPhone({
    required int userId,
    required String phone,
    required String token,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/users/$userId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'phone': phone,
      }),
    );

    debugPrint(
      'UPDATE PHONE STATUS = ${response.statusCode}',
    );

    debugPrint(
      'UPDATE PHONE BODY = ${response.body}',
    );

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      try {
        final data = jsonDecode(response.body);

        throw Exception(
          data['error']?['message'] ??
              'Impossible de modifier le téléphone',
        );
      } catch (e) {
        throw Exception('Erreur téléphone : $e');
      }
    }
  }

  // ============================================================
  // LOGIN
  // ============================================================

  static Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/local'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'identifier': identifier,
        'password': password,
      }),
    );

    debugPrint('LOGIN STATUS = ${response.statusCode}');
    debugPrint('LOGIN BODY = ${response.body}');

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      try {
        final data = jsonDecode(response.body);

        throw Exception(
          data['error']?['message'] ??
              'Identifiants incorrects',
        );
      } catch (e) {
        throw Exception('Erreur connexion : $e');
      }
    }

    final data = jsonDecode(response.body);

    final jwt = data['jwt'];
    final user = data['user'];

    if (jwt == null || user == null) {
      throw Exception(
        'Réponse de connexion invalide',
      );
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('jwt', jwt);
    await prefs.setInt('user_id', user['id']);

    await prefs.setString(
      'username',
      user['username'] ?? '',
    );

    await prefs.setString(
      'email',
      user['email'] ?? '',
    );

    debugPrint('========== LOGIN ==========');
    debugPrint('LOGIN RÉUSSI');
    debugPrint('USER ID = ${user['id']}');
    debugPrint(
      'USERNAME = ${user['username']}',
    );
    debugPrint(
      'JWT = ${jwt.toString().substring(
        0,
        jwt.toString().length > 20
            ? 20
            : jwt.toString().length,
      )}...',
    );
    debugPrint('===========================');

    return {
      'jwt': jwt,
      'user': user,
    };
  }

  // ============================================================
  // GET USER PHONE
  // ============================================================

  static Future<String?> getUserPhone() async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      return null;
    }

    final response = await http.get(
      Uri.parse('$baseUrl/api/users/me'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    debugPrint(
      'GET USER STATUS = ${response.statusCode}',
    );

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      final data = jsonDecode(response.body);

      return data['phone']?.toString();
    }

    return null;
  }

  // ============================================================
  // GET PROFILE PICTURE URL
  // ============================================================

  static Future<String?> getProfilePictureUrl() async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      return null;
    }

    final response = await http.get(
      Uri.parse(
        '$baseUrl/api/users/me?populate=profilePicture',
      ),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    debugPrint(
      'GET PROFILE STATUS = ${response.statusCode}',
    );

    debugPrint(
      'GET PROFILE BODY = ${response.body}',
    );

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw Exception(
        'Impossible de récupérer la photo de profil',
      );
    }

    final data = jsonDecode(response.body);

    dynamic photo = data['profilePicture'];

    // ============================================================
    // STRAPI : récupérer la vraie donnée de la relation média
    // ============================================================

    if (photo is Map && photo['data'] != null) {
      photo = photo['data'];
    }

    // Ancienne structure Strapi
    if (photo is Map && photo['attributes'] != null) {
      photo = photo['attributes'];
    }

    // ============================================================
    // RÉCUPÉRATION DE L'URL
    // ============================================================

    if (photo is Map) {
      final url = photo['url']?.toString();

      if (url != null && url.isNotEmpty) {
        if (url.startsWith('http://localhost:1337')) {
          return url.replaceFirst(
            'http://localhost:1337',
            baseUrl,
          );
        }

        if (url.startsWith('http://127.0.0.1:1337')) {
          return url.replaceFirst(
            'http://127.0.0.1:1337',
            baseUrl,
          );
        }

        if (url.startsWith('http')) {
          return url;
        }

        return '$baseUrl$url';
      }
    }

    return null;
  }

  // ============================================================
  // UPLOAD PROFILE PICTURE
  // ============================================================

  static Future<String?> uploadProfilePicture(
      String imagePath,
      ) async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Utilisateur non connecté');
    }

    final userId = await getUserId();

    if (userId == null) {
      throw Exception('Utilisateur introuvable');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/api/upload'),
    );

    request.headers['Authorization'] =
    'Bearer $token';

    request.files.add(
      await http.MultipartFile.fromPath(
        'files',
        imagePath,
      ),
    );

    final response = await request.send();

    final responseBody =
    await response.stream.bytesToString();

    debugPrint(
      'UPLOAD PHOTO STATUS = ${response.statusCode}',
    );

    debugPrint(
      'UPLOAD PHOTO BODY = $responseBody',
    );

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw Exception(
        'Impossible d’envoyer la photo',
      );
    }

    final data = jsonDecode(responseBody);

    if (data is List && data.isNotEmpty) {
      final image = data.first;

      final imageUrl = image['url'];

      if (imageUrl != null) {
        final url = imageUrl.toString();

        return url.startsWith('http')
            ? url
            : '$baseUrl$url';
      }
    }

    return null;
  }

  // ============================================================
  // UPDATE PROFILE
  // ============================================================

  static Future<void> updateProfile({
    required String username,
    required String email,
    required String phone,
  }) async {
    final token = await getToken();
    final userId = await getUserId();

    if (token == null || token.isEmpty) {
      throw Exception('Utilisateur non connecté');
    }

    if (userId == null) {
      throw Exception('Utilisateur introuvable');
    }

    final response = await http.put(
      Uri.parse('$baseUrl/api/users/$userId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'username': username,
        'email': email,
        'phone': phone,
      }),
    );

    debugPrint(
      'UPDATE PROFILE STATUS = ${response.statusCode}',
    );

    debugPrint(
      'UPDATE PROFILE BODY = ${response.body}',
    );

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      try {
        final data = jsonDecode(response.body);

        throw Exception(
          data['error']?['message'] ??
              'Impossible de modifier le profil',
        );
      } catch (e) {
        throw Exception(
          'Erreur modification profil : $e',
        );
      }
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'username',
      username,
    );

    await prefs.setString(
      'email',
      email,
    );
  }

  // ============================================================
  // CHANGE PASSWORD
  // ============================================================

  static Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Utilisateur non connecté');
    }

    final response = await http.post(
      Uri.parse(
        '$baseUrl/api/auth/change-password',
      ),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'currentPassword': currentPassword,
        'password': newPassword,
        'passwordConfirmation': newPassword,
      }),
    );

    debugPrint(
      'CHANGE PASSWORD STATUS = ${response.statusCode}',
    );

    debugPrint(
      'CHANGE PASSWORD BODY = ${response.body}',
    );

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      try {
        final data = jsonDecode(response.body);

        throw Exception(
          data['error']?['message'] ??
              'Impossible de modifier le mot de passe',
        );
      } catch (e) {
        throw Exception(
          'Erreur mot de passe : $e',
        );
      }
    }
  }

  // ============================================================
  // GET TASKS
  // ============================================================

  static Future<List<Map<String, dynamic>>> getTasks() async {
    final token = await getToken();
    final userId = await getUserId();

    debugPrint(
      '========== AUTH GET TASKS ==========',
    );

    debugPrint(
      'USER ID = $userId',
    );

    if (token == null || token.isEmpty) {
      debugPrint(
        'TOKEN = NULL OU VIDE',
      );
    } else {
      final visibleLength =
      token.length > 20 ? 20 : token.length;

      debugPrint(
        'TOKEN = ${token.substring(0, visibleLength)}...',
      );

      debugPrint(
        'TOKEN LENGTH = ${token.length}',
      );
    }

    debugPrint(
      '====================================',
    );

    if (token == null ||
        token.isEmpty ||
        userId == null) {
      final cachedTasks =
      await DatabaseService.getTasks(
        userId ?? 0,
      );

      debugPrint(
        'CACHE SQLITE = ${cachedTasks.length} tâches',
      );

      return cachedTasks;
    }

    try {
      final uri = Uri.parse(
        '$baseUrl/api/tasks?filters[user][id][\$eq]=$userId',
      );

      debugPrint(
        'GET TASKS URL = $uri',
      );

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint(
        'GET TASKS STATUS = ${response.statusCode}',
      );

      debugPrint(
        'GET TASKS BODY = ${response.body}',
      );

      if (response.statusCode >= 200 &&
          response.statusCode < 300) {
        final data = jsonDecode(response.body);

        final List<dynamic> items =
            data['data'] ?? [];

        final tasks =
        items.map<Map<String, dynamic>>((item) {
          final attributes =
              item['attributes'] ?? item;

          return {
            'id': item['id'],
            'documentId':
            item['documentId'] ?? '',
            'userId': userId,
            'title':
            attributes['title'] ?? '',
            'description':
            attributes['description'] ?? '',
            'date':
            attributes['date'] ?? '',
            'priority':
            attributes['priority'] ??
                'Moyenne',
            'completed':
            attributes['completed'] ??
                false,
          };
        }).toList();

        debugPrint(
          'TASKS STRAPI = ${tasks.length} tâches',
        );

        await DatabaseService.saveTasks(
          tasks,
          userId,
        );

        final cachedTasks =
        await DatabaseService.getTasks(
          userId,
        );

        debugPrint(
          'CACHE SQLITE = ${cachedTasks.length} tâches',
        );

        return cachedTasks;
      }

      if (response.statusCode == 401) {
        debugPrint(
          '⚠️ TOKEN REFUSÉ PAR STRAPI (401)',
        );

        final cachedTasks =
        await DatabaseService.getTasks(
          userId,
        );

        debugPrint(
          'CACHE SQLITE = ${cachedTasks.length} tâches',
        );

        return cachedTasks;
      }

      final cachedTasks =
      await DatabaseService.getTasks(
        userId,
      );

      debugPrint(
        'CACHE SQLITE = ${cachedTasks.length} tâches',
      );

      return cachedTasks;
    } catch (e) {
      debugPrint(
        'ERREUR RÉSEAU GET TASKS = $e',
      );

      final cachedTasks =
      await DatabaseService.getTasks(
        userId,
      );

      debugPrint(
        'CACHE SQLITE = ${cachedTasks.length} tâches',
      );

      return cachedTasks;
    }
  }

  // ============================================================
  // CREATE TASK
  // ============================================================

  static Future<Map<String, dynamic>> createTask({
    required String title,
    String? description,
    String? date,
    required String priority,
  }) async {
    final token = await getToken();
    final userId = await getUserId();

    if (token == null || token.isEmpty) {
      throw Exception('Utilisateur non connecté');
    }

    if (userId == null) {
      throw Exception('Utilisateur introuvable');
    }

    debugPrint(
      '========== CREATE TASK ==========',
    );

    debugPrint(
      'TITLE = $title',
    );

    debugPrint(
      'DATE ENVOYÉE = $date',
    );

    debugPrint(
      'PRIORITY = $priority',
    );

    debugPrint(
      'USER ID = $userId',
    );

    debugPrint(
      '=================================',
    );

    final response = await http.post(
      Uri.parse('$baseUrl/api/tasks'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'data': {
          'title': title,
          'description': description,
          'date': date,
          'priority': priority,
          'completed': false,
          'user': userId,
        },
      }),
    );

    debugPrint(
      'CREATE TASK STATUS = ${response.statusCode}',
    );

    debugPrint(
      'CREATE TASK BODY = ${response.body}',
    );

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      try {
        final data = jsonDecode(response.body);

        throw Exception(
          data['error']?['message'] ??
              'Impossible de créer la tâche',
        );
      } catch (e) {
        throw Exception(
          'Erreur création tâche : $e',
        );
      }
    }

    final data = jsonDecode(response.body);

    final item = data['data'];

    if (item == null) {
      throw Exception(
        'Réponse création tâche invalide',
      );
    }

    final attributes =
        item['attributes'] ?? item;

    final task = <String, dynamic>{
      'id': item['id'],
      'documentId':
      item['documentId'] ?? '',
      'userId': userId,
      'title':
      attributes['title'] ?? title,
      'description':
      attributes['description'] ??
          description ??
          '',
      'date':
      attributes['date'] ??
          date ??
          '',
      'priority':
      attributes['priority'] ??
          priority,
      'completed':
      attributes['completed'] ??
          false,
    };

    debugPrint(
      'DATE RETOURNÉE PAR STRAPI = ${task['date']}',
    );

    await DatabaseService.saveTask(
      task,
      userId,
    );

    debugPrint(
      'TÂCHE ENREGISTRÉE DANS SQLITE',
    );

    return task;
  }

  // ============================================================
  // UPDATE TASK
  // ============================================================

  static Future<void> updateTask({
    required String documentId,
    required String title,
    required String description,
    required String date,
    required String priority,
    required bool completed,
  }) async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Utilisateur non connecté');
    }

    debugPrint(
      '========== UPDATE TASK ==========',
    );

    debugPrint(
      'DOCUMENT ID = $documentId',
    );

    debugPrint(
      'DATE = $date',
    );

    debugPrint(
      'COMPLETED = $completed',
    );

    final response = await http.put(
      Uri.parse(
        '$baseUrl/api/tasks/$documentId',
      ),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'data': {
          'title': title,
          'description': description,
          'date': date,
          'priority': priority,
          'completed': completed,
        },
      }),
    );

    debugPrint(
      'UPDATE TASK STATUS = ${response.statusCode}',
    );

    debugPrint(
      'UPDATE TASK BODY = ${response.body}',
    );

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      try {
        final data = jsonDecode(response.body);

        throw Exception(
          data['error']?['message'] ??
              'Impossible de modifier la tâche',
        );
      } catch (e) {
        throw Exception(
          'Erreur modification tâche : $e',
        );
      }
    }
  }

  // ============================================================
  // DELETE TASK
  // ============================================================

  static Future<void> deleteTask(
      String documentId,
      ) async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Utilisateur non connecté');
    }

    debugPrint(
      '========== DELETE TASK ==========',
    );

    debugPrint(
      'DOCUMENT ID = $documentId',
    );

    final response = await http.delete(
      Uri.parse(
        '$baseUrl/api/tasks/$documentId',
      ),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    debugPrint(
      'DELETE TASK STATUS = ${response.statusCode}',
    );

    debugPrint(
      'DELETE TASK BODY = ${response.body}',
    );

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      try {
        final data = jsonDecode(response.body);

        throw Exception(
          data['error']?['message'] ??
              'Impossible de supprimer la tâche',
        );
      } catch (e) {
        throw Exception(
          'Erreur suppression tâche : $e',
        );
      }
    }
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  static Future<void> logout() async {
    final prefs =
    await SharedPreferences.getInstance();

    await prefs.remove('jwt');
    await prefs.remove('user_id');
    await prefs.remove('username');
    await prefs.remove('email');

    debugPrint(
      'UTILISATEUR DÉCONNECTÉ',
    );
  }

  // ============================================================
  // DELETE ACCOUNT
  // ============================================================

  static Future<void> deleteAccount() async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Utilisateur non connecté',
      );
    }

    final response = await http.delete(
      Uri.parse(
        '$baseUrl/api/account/delete',
      ),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    debugPrint(
      'DELETE ACCOUNT STATUS = ${response.statusCode}',
    );

    debugPrint(
      'DELETE ACCOUNT BODY = ${response.body}',
    );

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      await logout();
      return;
    }

    try {
      final data = jsonDecode(response.body);

      throw Exception(
        data['error']?['message'] ??
            'Impossible de supprimer le compte',
      );
    } catch (e) {
      throw Exception(
        'Impossible de supprimer le compte : $e',
      );
    }
  }
}