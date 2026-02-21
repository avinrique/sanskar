class BalanceModel {
  final double youOwe;
  final double youAreOwed;
  final double settled;
  final double totalBalance;

  BalanceModel({
    this.youOwe = 0,
    this.youAreOwed = 0,
    this.settled = 0,
    this.totalBalance = 0,
  });

  factory BalanceModel.fromJson(Map<String, dynamic> json) {
    return BalanceModel(
      youOwe: (json['youOwe'] ?? 0).toDouble(),
      youAreOwed: (json['youAreOwed'] ?? 0).toDouble(),
      settled: (json['settled'] ?? 0).toDouble(),
      totalBalance: (json['totalBalance'] ?? 0).toDouble(),
    );
  }
}
