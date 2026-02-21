import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../model/user_model.dart';
import '../service/api_service.dart';

class AuthController extends GetxController {
  final ApiService _api = ApiService();
  final GetStorage _storage = GetStorage();

  final Rx<UserModel?> user = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;

  String? get token => _storage.read('token');
  bool get isLoggedIn => token != null;

  @override
  void onInit() {
    super.onInit();
    if (isLoggedIn) {
      fetchProfile();
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String fullname,
    int? phoneNumber,
  }) async {
    try {
      isLoading.value = true;
      error.value = '';

      final username = email.split('@').first.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '');

      final response = await _api.register(
        email: email,
        username: username,
        password: password,
        fullname: fullname,
        phoneNumber: phoneNumber,
      );

      final data = response.data;
      _storage.write('token', data['token']);
      user.value = UserModel.fromJson(data['userData']);
      return true;
    } catch (e) {
      error.value = _extractError(e);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      error.value = '';

      final response = await _api.login(
        identifier: identifier,
        password: password,
      );

      final data = response.data;
      _storage.write('token', data['token']);
      user.value = UserModel.fromJson(data['userData']);
      return true;
    } catch (e) {
      error.value = _extractError(e);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchProfile() async {
    try {
      final response = await _api.getProfile();
      user.value = UserModel.fromJson(response.data['user']);
    } catch (_) {
      // Token might be expired
      logout();
    }
  }

  void logout() {
    _storage.remove('token');
    user.value = null;
    Get.offAllNamed('/login');
  }

  String _extractError(dynamic e) {
    if (e is DioException && e.response?.data != null) {
      final data = e.response!.data;
      if (data is Map && data['message'] != null) return data['message'];
      if (data is String) return data;
    }
    return 'Something went wrong';
  }
}
