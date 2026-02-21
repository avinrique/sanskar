import 'package:get/get.dart';
import '../model/expense_model.dart';
import '../service/api_service.dart';

class ExpenseController extends GetxController {
  final ApiService _api = ApiService();

  final RxList<ExpenseModel> expenses = <ExpenseModel>[].obs;
  final RxBool isLoading = false.obs;

  // Analytics data
  final RxDouble totalSpent = 0.0.obs;
  final RxInt totalExpenses = 0.obs;
  final RxInt activeGroups = 0.obs;
  final RxMap<String, double> categoryBreakdown = <String, double>{}.obs;
  final RxMap<String, double> participantBreakdown = <String, double>{}.obs;
  final RxMap<String, double> monthlyTrends = <String, double>{}.obs;
  final RxList<Map<String, dynamic>> topExpenses = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchExpenses();
  }

  Future<void> fetchExpenses({String? groupId}) async {
    try {
      isLoading.value = true;
      final response = await _api.getExpenses(groupId: groupId);
      final list = response.data['expenses'] as List;
      expenses.value = list.map((e) => ExpenseModel.fromJson(e)).toList();
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createExpense(Map<String, dynamic> data) async {
    try {
      final response = await _api.createExpense(data);
      final expense = ExpenseModel.fromJson(response.data['expense']);
      expenses.insert(0, expense);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteExpense(String id) async {
    try {
      await _api.deleteExpense(id);
      expenses.removeWhere((e) => e.id == id);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> settleExpense(String expenseId, String splitUserId) async {
    try {
      await _api.settleExpense(expenseId, splitUserId);
      await fetchExpenses();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> fetchAnalytics({int? days}) async {
    try {
      isLoading.value = true;
      final response = await _api.getAnalytics(days: days);
      final data = response.data;

      totalSpent.value = (data['totalSpent'] ?? 0).toDouble();
      totalExpenses.value = data['totalExpenses'] ?? 0;
      activeGroups.value = data['activeGroups'] ?? 0;

      if (data['categoryBreakdown'] != null) {
        categoryBreakdown.value = Map<String, double>.from(
          (data['categoryBreakdown'] as Map).map(
            (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
          ),
        );
      }

      if (data['participantBreakdown'] != null) {
        participantBreakdown.value = Map<String, double>.from(
          (data['participantBreakdown'] as Map).map(
            (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
          ),
        );
      }

      if (data['monthlyTrends'] != null) {
        monthlyTrends.value = Map<String, double>.from(
          (data['monthlyTrends'] as Map).map(
            (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
          ),
        );
      }

      if (data['topExpenses'] != null) {
        topExpenses.value = List<Map<String, dynamic>>.from(data['topExpenses']);
      }
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }
}
