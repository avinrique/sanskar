import 'package:get/get.dart';
import '../model/balance_model.dart';
import '../model/expense_model.dart';
import '../service/api_service.dart';

class DashboardController extends GetxController {
  final ApiService _api = ApiService();

  final Rx<BalanceModel> balances = BalanceModel().obs;
  final RxList<ExpenseModel> recentExpenses = <ExpenseModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    try {
      isLoading.value = true;
      await Future.wait([
        _fetchBalances(),
        _fetchRecentExpenses(),
      ]);
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchBalances() async {
    try {
      final response = await _api.getBalances();
      balances.value = BalanceModel.fromJson(response.data);
    } catch (_) {}
  }

  Future<void> _fetchRecentExpenses() async {
    try {
      final response = await _api.getExpenses();
      final list = response.data['expenses'] as List;
      recentExpenses.value = list
          .take(5)
          .map((e) => ExpenseModel.fromJson(e))
          .toList();
    } catch (_) {}
  }
}
