import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio dio;
  final GetStorage _storage = GetStorage();

  // Change this to your backend URL (use 10.0.2.2 for Android emulator)
  static const String baseUrl = 'http://localhost:3001/api';

  ApiService._internal() {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = _storage.read('token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
    ));
  }

  // ========== AUTH ==========

  Future<Response> register({
    required String email,
    required String username,
    required String password,
    String? fullname,
    int? phoneNumber,
  }) {
    return dio.post('/auth/register', data: {
      'email': email,
      'username': username,
      'password': password,
      if (fullname != null) 'fullname': fullname,
      if (phoneNumber != null) 'phoneNumber': phoneNumber,
    });
  }

  Future<Response> login({
    required String identifier,
    required String password,
  }) {
    return dio.post('/auth/login', data: {
      'identifier': identifier,
      'password': password,
    });
  }

  // ========== USER ==========

  Future<Response> getProfile() => dio.get('/user/profile');

  Future<Response> updateProfile(Map<String, dynamic> data) {
    return dio.put('/user/profile', data: data);
  }

  Future<Response> searchUsers(String query) {
    return dio.get('/user/search', queryParameters: {'q': query});
  }

  Future<Response> getBalances() => dio.get('/user/balances');

  // ========== GROUPS ==========

  Future<Response> getGroups() => dio.get('/groups');

  Future<Response> getGroupById(String id) => dio.get('/groups/$id');

  Future<Response> createGroup({
    required String name,
    String? description,
    String? icon,
  }) {
    return dio.post('/groups', data: {
      'name': name,
      if (description != null) 'description': description,
      if (icon != null) 'icon': icon,
    });
  }

  Future<Response> updateGroup(String id, Map<String, dynamic> data) {
    return dio.put('/groups/$id', data: data);
  }

  Future<Response> deleteGroup(String id) => dio.delete('/groups/$id');

  Future<Response> addMember(String groupId, String userId) {
    return dio.post('/groups/$groupId/members', data: {'userId': userId});
  }

  Future<Response> removeMember(String groupId, String userId) {
    return dio.delete('/groups/$groupId/members', data: {'userId': userId});
  }

  // ========== EXPENSES ==========

  Future<Response> getExpenses({String? groupId}) {
    return dio.get('/expenses', queryParameters: {
      if (groupId != null) 'groupId': groupId,
    });
  }

  Future<Response> getExpenseById(String id) => dio.get('/expenses/$id');

  Future<Response> createExpense(Map<String, dynamic> data) {
    return dio.post('/expenses', data: data);
  }

  Future<Response> updateExpense(String id, Map<String, dynamic> data) {
    return dio.put('/expenses/$id', data: data);
  }

  Future<Response> deleteExpense(String id) => dio.delete('/expenses/$id');

  Future<Response> settleExpense(String expenseId, String splitUserId) {
    return dio.post('/expenses/$expenseId/settle', data: {
      'splitUserId': splitUserId,
    });
  }

  // ========== ANALYTICS ==========

  Future<Response> getAnalytics({int? days}) {
    return dio.get('/expenses/analytics', queryParameters: {
      if (days != null && days > 0) 'days': days,
    });
  }
}
