import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../widgets/bottom_nav_bar.dart';
import '../../controller/expense_controller.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _currentIndex = 2;
  int _selectedDays = 30;
  bool _isLoading = true;
  int _touchedPieIndex = -1;
  int _touchedBarIndex = -1;

  final ExpenseController _expenseController = Get.put(ExpenseController());

  Map<String, double> get _categorySpending => _expenseController.categoryBreakdown;
  Map<String, double> get _participantSpending => _expenseController.participantBreakdown;

  List<Map<String, dynamic>> get _monthlyTrends {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final raw = _expenseController.monthlyTrends;
    if (raw.isEmpty) return [];
    final sorted = raw.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    return sorted.map((e) {
      final parts = e.key.split('-');
      final monthIdx = int.tryParse(parts.length > 1 ? parts[1] : '1') ?? 1;
      return {'month': months[monthIdx - 1], 'amount': e.value};
    }).toList();
  }

  List<Map<String, dynamic>> get _topExpenses => _expenseController.topExpenses;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    await _expenseController.fetchAnalytics(days: _selectedDays == 0 ? null : _selectedDays);
    setState(() => _isLoading = false);
  }

  void _changePeriod(int days) {
    setState(() => _selectedDays = days);
    _loadData();
  }

  double get _totalSpending => _expenseController.totalSpent.value;
  int get _totalExpenses => _expenseController.totalExpenses.value;
  int get _activeGroups => _expenseController.activeGroups.value;
  double get _avgPerExpense => _totalExpenses > 0 ? _totalSpending / _totalExpenses : 0;

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingState();
    }

    return Scaffold(
      backgroundColor: const Color(0xFFE8D9E6),
      
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 70,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFB8C9E7), Color(0xFFDDE7F2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.analytics_outlined, color: Color(0xFF481535), size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              'Analytics',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF481535),
              ),
            ),
          ],
        ),
      ),

      body: Stack(
        children: [
          _buildBackdropBlobs(),
          
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPeriodBanner(),
                  const SizedBox(height: 20),
                  _buildHighlightTiles(),
                  const SizedBox(height: 24),
                  
                  // PIE CHART - Spending Overview
                  _buildPieChartCard(),
                  const SizedBox(height: 20),
                  
                  // LINE CHART - Spending Trends
                  _buildLineChartCard(),
                  const SizedBox(height: 20),
                  
                  // BAR CHART - Category Breakdown
                  _buildBarChartCard(),
                  const SizedBox(height: 20),
                  
                  // Original cards
                  _buildParticipantAnalysisCard(),
                  const SizedBox(height: 20),
                  _buildTopExpensesCard(),
                  const SizedBox(height: 20),
                  _buildInsightsCard(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),

      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (index == 0) Get.offAllNamed('/dashboard');
          if (index == 1) Get.toNamed('/groups');
        },
      ),
    );
  }

  // ========== LOADING STATE ==========
  
  Widget _buildLoadingState() {
    return Scaffold(
      backgroundColor: const Color(0xFFE8D9E6),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE8D9E6), width: 3),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const SizedBox(
                    width: 80,
                    height: 80,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6A1F3B)),
                    ),
                  ),
                  const Icon(Icons.analytics_outlined, color: Color(0xFF6A1F3B), size: 32),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Analyzing your spending...',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF481535),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========== BACKDROP BLOBS ==========
  
  Widget _buildBackdropBlobs() {
    return Stack(
      children: [
        Positioned(
          top: -60,
          left: -80,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFFEDAC7).withOpacity(0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 300,
          right: -60,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFF2ABAF).withOpacity(0.25),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 300,
          left: -50,
          child: Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFB8C9E7).withOpacity(0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ========== PERIOD BANNER ==========
  
  Widget _buildPeriodBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE8D9E6), Color(0xFFF5E1DA), Color(0xFFDDE7F2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6A1F3B), Color(0xFF481535)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.insights, color: Color(0xFFFBF2E9), size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Spending Insights',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF481535),
                    ),
                  ),
                  Text(
                    'Discover your financial patterns',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: const Color(0xFF6A1F3B),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFFBF2E9),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                _buildPeriodTab(7, 'Week'),
                _buildPeriodTab(30, 'Month'),
                _buildPeriodTab(90, 'Quarter'),
                _buildPeriodTab(365, 'Year'),
                _buildPeriodTab(0, 'All'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodTab(int days, String label) {
    final isActive = _selectedDays == days;
    return Expanded(
      child: GestureDetector(
        onTap: () => _changePeriod(days),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: isActive
                ? const LinearGradient(
                    colors: [Color(0xFF6A1F3B), Color(0xFF481535)],
                  )
                : null,
            color: isActive ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isActive ? const Color(0xFFFBF2E9) : const Color(0xFF6A1F3B),
            ),
          ),
        ),
      ),
    );
  }

  // ========== HIGHLIGHT TILES ==========
  
  Widget _buildHighlightTiles() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: [
        _buildTile(
          'Total Spent',
          'Rs. ${_totalSpending.toStringAsFixed(0)}',
          '${_totalExpenses} expenses',
          Icons.payments_outlined,
          const LinearGradient(colors: [Color(0xFF6A1F3B), Color(0xFF481535)]),
        ),
        _buildTile(
          'Avg per Expense',
          'Rs. ${_avgPerExpense.toStringAsFixed(0)}',
          'Across all groups',
          Icons.receipt_long_outlined,
          const LinearGradient(colors: [Color(0xFFF2ABAF), Color(0xFFFEDAC7)]),
        ),
        _buildTile(
          'Active Groups',
          '$_activeGroups',
          'With expenses',
          Icons.group_outlined,
          const LinearGradient(colors: [Color(0xFFB8C9E7), Color(0xFFDDE7F2)]),
        ),
        _buildTile(
          'Top Category',
          _categorySpending.isNotEmpty
              ? (_categorySpending.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key
              : '-',
          _categorySpending.isNotEmpty
              ? 'Rs. ${(_categorySpending.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.value.toStringAsFixed(0)}'
              : 'Rs. 0',
          Icons.restaurant_outlined,
          const LinearGradient(colors: [Color(0xFFE8D9E6), Color(0xFFF5E1DA)]),
        ),
      ],
    );
  }

  Widget _buildTile(String label, String value, String extra, IconData icon, Gradient gradient) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF2E9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8D9E6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFFFBF2E9), size: 24),
          ),
          const Spacer(),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: const Color(0xFF6A1F3B),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF481535),
            ),
          ),
          Text(
            extra,
            style: GoogleFonts.poppins(
              fontSize: 10,
              color: const Color(0xFFA89CA3),
            ),
          ),
        ],
      ),
    );
  }

  // ========== EMPTY CHART PLACEHOLDER ==========

  Widget _buildEmptyChartCard(String title, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF2E9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8D9E6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFFA89CA3), size: 48),
          const SizedBox(height: 12),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF481535),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No data yet. Add some expenses to see analytics.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFFA89CA3),
            ),
          ),
        ],
      ),
    );
  }

  // ========== PIE CHART - SPENDING OVERVIEW ==========

  Widget _buildPieChartCard() {
    final sortedCategories = _categorySpending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (sortedCategories.isEmpty) {
      return _buildEmptyChartCard('Spending Overview', Icons.donut_large_outlined);
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF2E9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8D9E6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF2ABAF), Color(0xFFFEDAC7)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.donut_large_outlined, color: Color(0xFF481535), size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'Spending Overview',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF481535),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Donut Chart
          SizedBox(
            height: 260,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    pieTouchData: PieTouchData(
                      touchCallback: (FlTouchEvent event, pieTouchResponse) {
                        setState(() {
                          if (!event.isInterestedForInteractions ||
                              pieTouchResponse == null ||
                              pieTouchResponse.touchedSection == null) {
                            _touchedPieIndex = -1;
                            return;
                          }
                          _touchedPieIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                        });
                      },
                    ),
                    borderData: FlBorderData(show: false),
                    sectionsSpace: 3,
                    centerSpaceRadius: 70,
                    sections: _getPieChartSections(sortedCategories),
                  ),
                ),
                // Center Text
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Total',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: const Color(0xFFA89CA3),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Rs. ${_totalSpending.toStringAsFixed(0)}',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF481535),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Legend
          ...sortedCategories.map((entry) {
            final percentage = (entry.value / _totalSpending) * 100;
            final color = _getCategoryColor(entry.key);
            
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: color),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    _getCategoryIcon(entry.key),
                    size: 18,
                    color: const Color(0xFF481535),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry.key,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: const Color(0xFF481535),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Text(
                    '${percentage.toStringAsFixed(0)}%',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFA89CA3),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Rs. ${entry.value.toStringAsFixed(0)}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF6A1F3B),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  List<PieChartSectionData> _getPieChartSections(List<MapEntry<String, double>> categories) {
    return categories.asMap().entries.map((entry) {
      final index = entry.key;
      final isTouched = index == _touchedPieIndex;
      final fontSize = isTouched ? 18.0 : 14.0;
      final radius = isTouched ? 100.0 : 90.0;
      final category = entry.value;
      final percentage = (category.value / _totalSpending) * 100;
      final colors = _getCategoryColor(category.key);
      
      return PieChartSectionData(
        color: colors[0],
        value: category.value,
        title: '${percentage.toStringAsFixed(0)}%',
        radius: radius,
        titleStyle: GoogleFonts.poppins(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: [
            const Shadow(
              color: Colors.black26,
              blurRadius: 3,
            ),
          ],
        ),
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      );
    }).toList();
  }

  // ========== LINE CHART - SPENDING TRENDS ==========
  
  Widget _buildLineChartCard() {
    if (_monthlyTrends.isEmpty) {
      return _buildEmptyChartCard('Spending Trends', Icons.show_chart);
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF2E9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8D9E6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFB8C9E7), Color(0xFFDDE7F2)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.show_chart, color: Color(0xFF481535), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Spending Trends',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF481535),
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () {},
                child: Text(
                  'Compare',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF6A1F3B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 500,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: const Color(0xFFE8D9E6),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        if (value.toInt() >= 0 && value.toInt() < _monthlyTrends.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              _monthlyTrends[value.toInt()]['month'],
                              style: GoogleFonts.poppins(
                                color: const Color(0xFFA89CA3),
                                fontWeight: FontWeight.w500,
                                fontSize: 11,
                              ),
                            ),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 500,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        return Text(
                          'Rs.${(value.toInt() / 1000).toStringAsFixed(0)}k',
                          style: GoogleFonts.poppins(
                            color: const Color(0xFFA89CA3),
                            fontWeight: FontWeight.w500,
                            fontSize: 10,
                          ),
                        );
                      },
                      reservedSize: 42,
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (_monthlyTrends.length > 1 ? _monthlyTrends.length - 1 : 1).toDouble(),
                minY: 0,
                maxY: _monthlyTrends.isNotEmpty
                    ? (_monthlyTrends.map((e) => (e['amount'] as double)).reduce((a, b) => a > b ? a : b) * 1.3)
                    : 2000,
                lineBarsData: [
                  LineChartBarData(
                    spots: _monthlyTrends.asMap().entries.map((entry) {
                      return FlSpot(
                        entry.key.toDouble(),
                        entry.value['amount'].toDouble(),
                      );
                    }).toList(),
                    isCurved: true,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6A1F3B), Color(0xFF9e182b)],
                    ),
                    barWidth: 4,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 5,
                          color: const Color(0xFF6A1F3B),
                          strokeWidth: 2,
                          strokeColor: const Color(0xFFFBF2E9),
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF6A1F3B).withOpacity(0.3),
                          const Color(0xFF6A1F3B).withOpacity(0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                     getTooltipColor: (touchedSpot) => const Color(0xFF481535), 
                    tooltipRoundedRadius: 12,
                    getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                      return touchedBarSpots.map((barSpot) {
                        return LineTooltipItem(
                          'Rs. ${barSpot.y.toStringAsFixed(0)}',
                          GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ========== BAR CHART - CATEGORY BREAKDOWN ==========
  
  Widget _buildBarChartCard() {
    final sortedCategories = _categorySpending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (sortedCategories.isEmpty) {
      return _buildEmptyChartCard('Category Breakdown', Icons.bar_chart_outlined);
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF2E9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8D9E6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE8D9E6), Color(0xFFF5E1DA)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.bar_chart, color: Color(0xFF481535), size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'Category Breakdown',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF481535),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: _categorySpending.values.reduce((a, b) => a > b ? a : b) * 1.2,
                barTouchData: BarTouchData(
                  touchCallback: (FlTouchEvent event, barTouchResponse) {
                    setState(() {
                      if (!event.isInterestedForInteractions ||
                          barTouchResponse == null ||
                          barTouchResponse.spot == null) {
                        _touchedBarIndex = -1;
                        return;
                      }
                      _touchedBarIndex = barTouchResponse.spot!.touchedBarGroupIndex;
                    });
                  },
                  touchTooltipData: BarTouchTooltipData(
                     getTooltipColor: (group) => const Color(0xFF481535), 
                    tooltipRoundedRadius: 12,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        'Rs. ${rod.toY.toStringAsFixed(0)}',
                        GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        if (value.toInt() >= 0 && value.toInt() < sortedCategories.length) {
                          final category = sortedCategories[value.toInt()].key;
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Icon(
                              _getCategoryIcon(category),
                              size: 20,
                              color: const Color(0xFF481535),
                            ),
                          );
                        }
                        return const Text('');
                      },
                      reservedSize: 30,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 42,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        return Text(
                          'Rs.${(value.toInt() / 1000).toStringAsFixed(0)}k',
                          style: GoogleFonts.poppins(
                            color: const Color(0xFFA89CA3),
                            fontWeight: FontWeight.w500,
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1000,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: const Color(0xFFE8D9E6),
                      strokeWidth: 1,
                    );
                  },
                ),
                borderData: FlBorderData(show: false),
                barGroups: sortedCategories.asMap().entries.map((entry) {
                  final index = entry.key;
                  final isTouched = index == _touchedBarIndex;
                  final colors = _getCategoryColor(entry.value.key);
                  
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: entry.value.value,
                        gradient: LinearGradient(
                          colors: colors,
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                        width: isTouched ? 28 : 24,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: _categorySpending.values.reduce((a, b) => a > b ? a : b) * 1.2,
                          color: const Color(0xFFE8D9E6).withOpacity(0.3),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Category labels
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: sortedCategories.map((entry) {
              final colors = _getCategoryColor(entry.key);
              final percentage = (entry.value / _totalSpending) * 100;
              
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: colors),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getCategoryIcon(entry.key),
                      size: 14,
                      color: const Color(0xFF481535),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${entry.key} ${percentage.toStringAsFixed(0)}%',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF481535),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ========== PARTICIPANT ANALYSIS ==========
  
  Widget _buildParticipantAnalysisCard() {
    final sortedParticipants = _participantSpending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final totalParticipantSpending = _participantSpending.values.fold(0.0, (sum, value) => sum + value);

    if (sortedParticipants.isEmpty) {
      return _buildEmptyChartCard('Participant Analysis', Icons.people_outline);
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF2E9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8D9E6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE8D9E6), Color(0xFFF5E1DA)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.people_outline, color: Color(0xFF481535), size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'Spending by Participant',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF481535),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...sortedParticipants.map((entry) {
            final percentage = (entry.value / totalParticipantSpending) * 100;
            final isYou = entry.key == 'You';
            
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isYou ? const Color(0xFFF5E1DA) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isYou
                      ? const Color(0xFF6A1F3B).withOpacity(0.3)
                      : const Color(0xFFE8D9E6),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: isYou
                          ? const LinearGradient(colors: [Color(0xFF6A1F3B), Color(0xFF481535)])
                          : const LinearGradient(colors: [Color(0xFFB8C9E7), Color(0xFFDDE7F2)]),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      entry.key[0],
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.key,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF481535),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${percentage.toStringAsFixed(1)}% of total',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: const Color(0xFFA89CA3),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Rs. ${entry.value.toStringAsFixed(0)}',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF6A1F3B),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  // ========== TOP EXPENSES ==========
  
  Widget _buildTopExpensesCard() {
    if (_topExpenses.isEmpty) {
      return _buildEmptyChartCard('Top Expenses', Icons.trending_up_outlined);
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF2E9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8D9E6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6A1F3B), Color(0xFF481535)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.workspace_premium_outlined, color: Color(0xFFFBF2E9), size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'Largest Expenses',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF481535),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._topExpenses.asMap().entries.map((entry) {
            final index = entry.key;
            final expense = entry.value;
            
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE8D9E6)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: index == 0
                            ? [const Color(0xFF9E182B), const Color(0xFF6A1F3B)]
                            : [const Color(0xFFB8C9E7), const Color(0xFFDDE7F2)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          expense['title'],
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF481535),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${expense['category'] ?? 'Other'} • ${expense['date'] is String ? (() { try { return DateFormat('MMM dd').format(DateTime.parse(expense['date'])); } catch (_) { return expense['date']; } })() : expense['date'] ?? ''}',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: const Color(0xFFA89CA3),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Rs. ${expense['amount']}',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF6A1F3B),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  // ========== INSIGHTS CARD ==========
  
  Widget _buildInsightsCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFEDAC7), Color(0xFFF2ABAF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF2ABAF).withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lightbulb_outline, color: Color(0xFF481535), size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Smart Insight',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF481535),
                      ),
                    ),
                    Text(
                      'Based on your spending patterns',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF6A1F3B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.trending_up, color: Color(0xFF6A1F3B), size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _categorySpending.isNotEmpty
                        ? 'You spend most on ${(_categorySpending.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key} (${(_totalSpending > 0 ? ((_categorySpending.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.value / _totalSpending * 100).toStringAsFixed(0) : '0')}%). Consider tracking your spending!'
                        : 'Add some expenses to see spending insights!',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: const Color(0xFF481535),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ========== HELPER METHODS ==========
  
  List<Color> _getCategoryColor(String category) {
    switch (category) {
      case 'Food':
        return [const Color(0xFFF2ABAF), const Color(0xFFFEDAC7)];
      case 'Transport':
        return [const Color(0xFFB8C9E7), const Color(0xFFDDE7F2)];
      case 'Bills':
        return [const Color(0xFFFEDAC7), const Color(0xFFF5E1DA)];
      case 'Shopping':
        return [const Color(0xFFE8D9E6), const Color(0xFFF5E1DA)];
      default:
        return [const Color(0xFFC2B6B0), const Color(0xFFA89CA3)];
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Food':
        return Icons.restaurant_outlined;
      case 'Transport':
        return Icons.directions_car_outlined;
      case 'Bills':
        return Icons.flash_on_outlined;
      case 'Shopping':
        return Icons.shopping_bag_outlined;
      default:
        return Icons.more_horiz;
    }
  }
}