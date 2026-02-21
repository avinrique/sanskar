import 'user_model.dart';

class ExpenseSplit {
  final UserModel user;
  final double amount;
  final bool settled;

  ExpenseSplit({
    required this.user,
    required this.amount,
    this.settled = false,
  });

  factory ExpenseSplit.fromJson(Map<String, dynamic> json) {
    return ExpenseSplit(
      user: json['user'] is Map<String, dynamic>
          ? UserModel.fromJson(json['user'])
          : UserModel(id: json['user'].toString(), email: '', username: ''),
      amount: (json['amount'] ?? 0).toDouble(),
      settled: json['settled'] ?? false,
    );
  }
}

class ExpenseModel {
  final String id;
  final String description;
  final double amount;
  final String category;
  final UserModel? paidBy;
  final String? groupId;
  final String? groupName;
  final String splitType;
  final List<ExpenseSplit> splits;
  final DateTime date;
  final DateTime? createdAt;

  ExpenseModel({
    required this.id,
    required this.description,
    required this.amount,
    this.category = 'Other',
    this.paidBy,
    this.groupId,
    this.groupName,
    this.splitType = 'equal',
    this.splits = const [],
    required this.date,
    this.createdAt,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['_id'] ?? '',
      description: json['description'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      category: json['category'] ?? 'Other',
      paidBy: json['paidBy'] is Map<String, dynamic>
          ? UserModel.fromJson(json['paidBy'])
          : null,
      groupId: json['group'] is Map<String, dynamic>
          ? json['group']['_id']
          : json['group']?.toString(),
      groupName: json['group'] is Map<String, dynamic>
          ? json['group']['name']
          : null,
      splitType: json['splitType'] ?? 'equal',
      splits: json['splits'] != null
          ? (json['splits'] as List).map((s) => ExpenseSplit.fromJson(s)).toList()
          : [],
      date: json['date'] != null
          ? DateTime.parse(json['date'])
          : DateTime.now(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
    );
  }
}
