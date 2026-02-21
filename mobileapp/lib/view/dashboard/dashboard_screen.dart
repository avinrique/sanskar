import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/bottom_nav_bar.dart';
import '../../controller/auth_controller.dart';
import '../../controller/dashboard_controller.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  final AuthController _authController = Get.find<AuthController>();
  final DashboardController _dashController = Get.put(DashboardController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Soft lavender background
      backgroundColor: const Color(0xFFE8D9E6),
      
      // Minimal app bar
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 80,
        title: Row(
          children: [
            // Tilted emblem (like DailyThoughts)
            Transform.rotate(
              angle: -0.15, // Slight rotation
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6A1F3B), Color(0xFF481535)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6A1F3B).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Transform.rotate(
                  angle: 0.15,
                  child: const Icon(Icons.auto_graph, color: Color(0xFFFBF2E9), size: 28),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Text(
              'SmartSplit',
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF481535),
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        actions: [
          // Profile with border ring
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () => Get.toNamed('/profile'),
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF2ABAF), Color(0xFFFEDAC7)],
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFE8D9E6),
                  ),
                  child: const CircleAvatar(
                    radius: 22,
                    backgroundColor: Color(0xFF6A1F3B),
                    child: Icon(Icons.person, color: Colors.white, size: 24),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HERO BALANCE CARD - With floating decorations
              _buildHeroBalanceCard(),
              
              const SizedBox(height: 28),

              // 2. SECTION HEADER with icon
              _buildSectionHeader(
                icon: Icons.dashboard_outlined,
                title: 'Financial Overview',
              ),
              
              const SizedBox(height: 16),

              // 3. PILLAR CARDS (3 quick stats)
              Obx(() => _buildPillarCards()),
              
              const SizedBox(height: 36),

              // 4. MOTIVATIONAL BANNER
              _buildMotivationalBanner(),
              
              const SizedBox(height: 36),

              // 5. ACTIVITY SECTION HEADER
              _buildSectionHeader(
                icon: Icons.timeline,
                title: 'Recent Activity',
                action: TextButton(
                  onPressed: () => Get.toNamed('/analytics'),
                  child: Row(
                    children: [
                      Text(
                        'View All',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF6A1F3B),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFF6A1F3B)),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 20),

              // 6. JOURNEY TIMELINE (Activity items with connectors)
              _buildActivityTimeline(),
              
              const SizedBox(height: 100), // Space for FAB
            ],
          ),
        ),
      ),

      // Floating Action Button - Extended style
      floatingActionButton: _buildFloatingActionButton(),
      
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
      ),
    );
  }

  // ========== HELPER WIDGETS ==========

  /// Hero Balance Card with floating decorative circles
  Widget _buildHeroBalanceCard() {
    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        color: const Color(0xFFFBF2E9),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0xFFE8D9E6), width: 1),
      ),
      child: Stack(
        children: [
          // Floating decoration circles
          Positioned(
            top: -60,
            right: -40,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFF2ABAF).withOpacity(0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -30,
            child: Container(
              width: 150,
              height: 150,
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
          Positioned(
            top: 70,
            left: 80,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFE8D9E6).withOpacity(0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          
          // Content
          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6A1F3B), Color(0xFF481535)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_outlined,
                        color: Color(0xFFFBF2E9),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Total Balance',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        color: const Color(0xFF6A1F3B),
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Obx(() => Text(
                  'Rs. ${_dashController.balances.value.totalBalance.toStringAsFixed(0)}',
                  style: GoogleFonts.poppins(
                    fontSize: 48,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF481535),
                    letterSpacing: -1,
                    height: 1,
                  ),
                )),
                const SizedBox(height: 8),
                Text(
                  'Your current split balance',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFFA89CA3),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Section Header with Icon
  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    Widget? action,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: const Color(0xFF6A1F3B), size: 28),
            const SizedBox(width: 12),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF481535),
              ),
            ),
          ],
        ),
        if (action != null) action,
      ],
    );
  }

  /// Pillar Cards - 3 summary cards with ribbons and gradients
  Widget _buildPillarCards() {
    final bal = _dashController.balances.value;
    final pillars = [
      {
        'label': 'You owe',
        'amount': 'Rs. ${bal.youOwe.toStringAsFixed(0)}',
        'icon': Icons.arrow_upward_rounded,
        'gradient': const LinearGradient(
          colors: [Color(0xFFF2ABAF), Color(0xFFFEDAC7)],
        ),
        'ribbonColor': const Color(0xFF9E182B),
      },
      {
        'label': 'You are owed',
        'amount': 'Rs. ${bal.youAreOwed.toStringAsFixed(0)}',
        'icon': Icons.arrow_downward_rounded,
        'gradient': const LinearGradient(
          colors: [Color(0xFFB8C9E7), Color(0xFFDDE7F2)],
        ),
        'ribbonColor': const Color(0xFF6A1F3B),
      },
      {
        'label': 'Settled',
        'amount': 'Rs. ${bal.settled.toStringAsFixed(0)}',
        'icon': Icons.check_circle_outline,
        'gradient': const LinearGradient(
          colors: [Color(0xFFE8D9E6), Color(0xFFF5E1DA)],
        ),
        'ribbonColor': const Color(0xFF481535),
      },
    ];

    return Row(
      children: pillars.map((pillar) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: GestureDetector(
              onTap: () => Get.toNamed('/groups'),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFBF2E9),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE8D9E6)),
                ),
                child: Column(
                  children: [
                    // Ribbon at top
                    Container(
                      height: 4,
                      decoration: BoxDecoration(
                        gradient: pillar['gradient'] as Gradient,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          // Icon area
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: pillar['gradient'] as Gradient,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              pillar['icon'] as IconData,
                              color: const Color(0xFF481535),
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            pillar['label'] as String,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF481535),
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            pillar['amount'] as String,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF481535),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Motivational Banner (like Philosophy section)
  Widget _buildMotivationalBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFDDE7F2),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFB8C9E7)),
      ),
      child: Row(
        children: [
          // Visual with layered circles
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Layers
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFB8C9E7).withOpacity(0.3), width: 2),
                  ),
                ),
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFB8C9E7).withOpacity(0.5), width: 2),
                  ),
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFB8C9E7).withOpacity(0.7), width: 2),
                  ),
                ),
                // Center icon
                const Icon(
                  Icons.lightbulb_outline,
                  color: Color(0xFF6A1F3B),
                  size: 32,
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Smart Splitting Made Easy',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF481535),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Track, split, and settle expenses with friends effortlessly. Your financial peace of mind starts here.',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF6A1F3B),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Activity Timeline - Journey-style with connectors
  Widget _buildActivityTimeline() {
    return Obx(() {
      final recentExpenses = _dashController.recentExpenses;
      if (recentExpenses.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'No recent activity yet',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: const Color(0xFFA89CA3),
              ),
            ),
          ),
        );
      }

      return Column(
        children: recentExpenses.asMap().entries.map((entry) {
          final index = entry.key;
          final expense = entry.value;
          final isLast = index == recentExpenses.length - 1;
          final payer = expense.paidBy?.fullname ?? expense.paidBy?.username ?? 'Unknown';
          final myId = _authController.user.value?.id ?? '';
          final isPaidByMe = expense.paidBy?.id == myId;

          return _buildActivityTimelineItem(
            number: index + 1,
            name: isPaidByMe ? expense.description : payer,
            status: isPaidByMe ? 'You paid' : 'You owe',
            amount: 'Rs. ${expense.amount.toStringAsFixed(0)}',
            isOwing: !isPaidByMe,
            showConnector: !isLast,
          );
        }).toList(),
      );
    });
  }

  /// Activity Timeline Item with number badge and connector
  Widget _buildActivityTimelineItem({
    required int number,
    required String name,
    required String status,
    required String amount,
    required bool isOwing,
    required bool showConnector,
  }) {
    return GestureDetector(
      onTap: () => Get.toNamed('/expense-details'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left side - Number badge and connector
          Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isOwing 
                      ? [const Color(0xFFF2ABAF), const Color(0xFF9E182B)]
                      : [const Color(0xFF6A1F3B), const Color(0xFF481535)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: (isOwing ? const Color(0xFF9E182B) : const Color(0xFF6A1F3B)).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    number.toString().padLeft(2, '0'),
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFFBF2E9),
                    ),
                  ),
                ),
              ),
              if (showConnector)
                Container(
                  width: 2,
                  height: 40,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        isOwing ? const Color(0xFF9E182B) : const Color(0xFF6A1F3B),
                        const Color(0xFFE8D9E6),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          
          const SizedBox(width: 16),
          
          // Right side - Card content
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: showConnector ? 12 : 0),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFBF2E9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isOwing 
                    ? const Color(0xFFF2ABAF).withOpacity(0.5)
                    : const Color(0xFFB8C9E7).withOpacity(0.5),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  // Avatar
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isOwing
                          ? [const Color(0xFFF2ABAF), const Color(0xFFFEDAC7)]
                          : [const Color(0xFFB8C9E7), const Color(0xFFDDE7F2)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_outline,
                      color: Color(0xFF481535),
                      size: 22,
                    ),
                  ),
                  
                  const SizedBox(width: 14),
                  
                  // Name and status
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF481535),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(
                              isOwing ? Icons.arrow_upward : Icons.arrow_downward,
                              size: 12,
                              color: isOwing 
                                ? const Color(0xFF9E182B)
                                : const Color(0xFF6A1F3B),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              status,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: isOwing 
                                  ? const Color(0xFF9E182B)
                                  : const Color(0xFF6A1F3B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  // Amount badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isOwing
                        ? const Color(0xFFF2ABAF).withOpacity(0.2)
                        : const Color(0xFFB8C9E7).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      amount,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF481535),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Floating Action Button
  Widget _buildFloatingActionButton() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF6A1F3B), Color(0xFF481535)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6A1F3B).withOpacity(0.4),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: FloatingActionButton.extended(
        onPressed: () => Get.toNamed('/add-expense'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        icon: const Icon(Icons.add_circle_outline, color: Colors.white),
        label: Text(
          'Add Expense',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}