import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../widgets/bottom_nav_bar.dart';
import '../../controller/auth_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _currentIndex = 3;
  final AuthController _authController = Get.find<AuthController>();
  
  // Privacy Settings
  String _privacyMode = 'group-only'; // 'private', 'group-only', 'public'
  bool _showProfilePicture = true;
  bool _showPhoneNumber = false;
  bool _allowGroupInvites = true;
  
  // Notification Settings
  bool _expenseNotifications = true;
  bool _settlementReminders = true;
  bool _groupUpdates = true;
  
  // App Settings
  String _currency = 'NPR';
  String _language = 'English';
  bool _darkMode = false;
  
  // Export Settings
  DateTime _exportStartDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _exportEndDate = DateTime.now();
  String _exportFormat = 'PDF'; // 'PDF' or 'CSV'
  List<String> _selectedExportCategories = ['All'];

  @override
  Widget build(BuildContext context) {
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
              colors: [Color(0xFFE8D9E6), Color(0xFFF5E1DA)],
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
              child: const Icon(Icons.settings_outlined, color: Color(0xFF481535), size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              'Settings',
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
          // Floating blobs
          _buildBackdropBlobs(),
          
          // Main content
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Card
                  _buildProfileCard(),
                  
                  const SizedBox(height: 24),
                  
                  // Privacy Controls Section
                  _buildSectionHeader('Privacy & Security', Icons.privacy_tip_outlined),
                  const SizedBox(height: 12),
                  _buildPrivacyControlsCard(),
                  
                  const SizedBox(height: 24),
                  
                  // Export Functionality Section
                  _buildSectionHeader('Export & Reports', Icons.download_outlined),
                  const SizedBox(height: 12),
                  _buildExportCard(),
                  
                  const SizedBox(height: 24),
                  
                  // Notifications
                  _buildSectionHeader('Notifications', Icons.notifications_outlined),
                  const SizedBox(height: 12),
                  _buildNotificationsCard(),
                  
                  const SizedBox(height: 24),
                  
                  // App Preferences
                  _buildSectionHeader('Preferences', Icons.tune_outlined),
                  const SizedBox(height: 12),
                  _buildPreferencesCard(),
                  
                  const SizedBox(height: 24),
                  
                  // Account Actions
                  _buildSectionHeader('Account', Icons.person_outline),
                  const SizedBox(height: 12),
                  _buildAccountActionsCard(),
                  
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
          if (index == 2) Get.toNamed('/analytics');
        },
      ),
    );
  }

  // ========== BACKDROP BLOBS ==========
  
  Widget _buildBackdropBlobs() {
    return Stack(
      children: [
        Positioned(
          top: -60,
          right: -80,
          child: Container(
            width: 200,
            height: 200,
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
          left: -70,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFB8C9E7).withOpacity(0.25),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ========== PROFILE CARD ==========
  
  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6A1F3B), Color(0xFF481535)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6A1F3B).withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: const CircleAvatar(
              radius: 32,
              backgroundColor: Color(0xFFFBF2E9),
              child: Icon(Icons.person, size: 36, color: Color(0xFF6A1F3B)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Obx(() {
              final user = _authController.user.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.fullname ?? user?.username ?? 'User',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? '',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                  if (user?.phoneNumber != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      user!.phoneNumber.toString(),
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                  ],
                ],
              );
            }),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.white),
            onPressed: () {
              // Edit profile
              Get.snackbar(
                'Edit Profile',
                'Profile editing coming soon!',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: const Color(0xFFFBF2E9),
                colorText: const Color(0xFF481535),
                margin: const EdgeInsets.all(16),
                borderRadius: 16,
              );
            },
          ),
        ],
      ),
    );
  }

  // ========== SECTION HEADER ==========
  
  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6A1F3B), Color(0xFF481535)],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFFFBF2E9), size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF481535),
          ),
        ),
      ],
    );
  }

  // ========== PRIVACY CONTROLS CARD ==========
  
  Widget _buildPrivacyControlsCard() {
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
          // Privacy Mode Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF2ABAF), Color(0xFFFEDAC7)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.visibility_outlined, color: Color(0xFF481535), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Expense Visibility',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF481535),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Control who can view your expenses',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: const Color(0xFF6A1F3B),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Privacy Options
                _buildPrivacyOption(
                  'Private',
                  'Only you can see your expenses',
                  Icons.lock_outline,
                  'private',
                ),
                const SizedBox(height: 8),
                _buildPrivacyOption(
                  'Group Only',
                  'Only group members can see shared expenses',
                  Icons.group_outlined,
                  'group-only',
                ),
                const SizedBox(height: 8),
                _buildPrivacyOption(
                  'Public',
                  'Anyone with link can view your expenses',
                  Icons.public_outlined,
                  'public',
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Additional Privacy Settings
          _buildToggleSetting(
            'Show Profile Picture',
            'Display your photo in groups',
            _showProfilePicture,
            (value) => setState(() => _showProfilePicture = value),
          ),
          
          _buildDivider(),
          
          _buildToggleSetting(
            'Show Phone Number',
            'Let group members see your number',
            _showPhoneNumber,
            (value) => setState(() => _showPhoneNumber = value),
          ),
          
          _buildDivider(),
          
          _buildToggleSetting(
            'Allow Group Invites',
            'Others can invite you to groups',
            _allowGroupInvites,
            (value) => setState(() => _allowGroupInvites = value),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyOption(String title, String subtitle, IconData icon, String value) {
    final isSelected = _privacyMode == value;
    
    return GestureDetector(
      onTap: () => setState(() => _privacyMode = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF6A1F3B) : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF6A1F3B)
                    : const Color(0xFFE8D9E6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : const Color(0xFF481535),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF481535),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFFA89CA3),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: Color(0xFF6A1F3B), size: 24),
          ],
        ),
      ),
    );
  }

  // ========== EXPORT CARD ==========
  
  Widget _buildExportCard() {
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
          // Export Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFB8C9E7), Color(0xFFDDE7F2)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.file_download_outlined, color: Color(0xFF481535), size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Export Reports',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF481535),
                        ),
                      ),
                      Text(
                        'Download expense data for records',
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
          ),
          
          const SizedBox(height: 20),
          
          // Date Range Selection
          Text(
            'Date Range',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF6A1F3B),
            ),
          ),
          const SizedBox(height: 10),
          
          Row(
            children: [
              Expanded(
                child: _buildDateButton(
                  'From',
                  _exportStartDate,
                  () => _selectExportDate(true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDateButton(
                  'To',
                  _exportEndDate,
                  () => _selectExportDate(false),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Format Selection
          Text(
            'Export Format',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF6A1F3B),
            ),
          ),
          const SizedBox(height: 10),
          
          Row(
            children: [
              Expanded(
                child: _buildFormatOption('PDF', Icons.picture_as_pdf_outlined),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildFormatOption('CSV', Icons.table_chart_outlined),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Category Filter
          Text(
            'Include Categories',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF6A1F3B),
            ),
          ),
          const SizedBox(height: 10),
          
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['All', 'Food', 'Transport', 'Bills', 'Shopping', 'Other'].map((category) {
              final isSelected = _selectedExportCategories.contains(category);
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (category == 'All') {
                      _selectedExportCategories = ['All'];
                    } else {
                      _selectedExportCategories.remove('All');
                      if (isSelected) {
                        _selectedExportCategories.remove(category);
                      } else {
                        _selectedExportCategories.add(category);
                      }
                      if (_selectedExportCategories.isEmpty) {
                        _selectedExportCategories = ['All'];
                      }
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? const LinearGradient(colors: [Color(0xFF6A1F3B), Color(0xFF481535)])
                        : null,
                    color: isSelected ? null : const Color(0xFFE8D9E6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    category,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : const Color(0xFF481535),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          
          const SizedBox(height: 24),
          
          // Export Buttons
          Row(
            children: [
              Expanded(
                child: _buildExportActionButton(
                  'Expense Report',
                  Icons.receipt_long_outlined,
                  () => _exportReport('expense'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildExportActionButton(
                  'Settlement Summary',
                  Icons.account_balance_wallet_outlined,
                  () => _exportReport('settlement'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateButton(String label, DateTime date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE8D9E6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: const Color(0xFFA89CA3),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 14, color: Color(0xFF6A1F3B)),
                const SizedBox(width: 6),
                Text(
                  DateFormat('MMM dd, yyyy').format(date),
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF481535),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormatOption(String format, IconData icon) {
    final isSelected = _exportFormat == format;
    
    return GestureDetector(
      onTap: () => setState(() => _exportFormat = format),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(colors: [Color(0xFF6A1F3B), Color(0xFF481535)])
              : null,
          color: isSelected ? null : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.transparent : const Color(0xFFE8D9E6),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : const Color(0xFF481535),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              format,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF481535),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExportActionButton(String label, IconData icon, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6A1F3B), Color(0xFF481535)],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6A1F3B).withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========== NOTIFICATIONS CARD ==========
  
  Widget _buildNotificationsCard() {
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
        children: [
          _buildToggleSetting(
            'Expense Notifications',
            'Get notified when expenses are added',
            _expenseNotifications,
            (value) => setState(() => _expenseNotifications = value),
          ),
          _buildDivider(),
          _buildToggleSetting(
            'Settlement Reminders',
            'Remind you about pending settlements',
            _settlementReminders,
            (value) => setState(() => _settlementReminders = value),
          ),
          _buildDivider(),
          _buildToggleSetting(
            'Group Updates',
            'Stay updated on group activity',
            _groupUpdates,
            (value) => setState(() => _groupUpdates = value),
          ),
        ],
      ),
    );
  }

  // ========== PREFERENCES CARD ==========
  
  Widget _buildPreferencesCard() {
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
        children: [
          _buildSelectSetting(
            'Currency',
            'Default currency for expenses',
            Icons.currency_exchange_outlined,
            _currency,
            ['NPR', 'USD', 'EUR', 'INR'],
            (value) => setState(() => _currency = value),
          ),
          _buildDivider(),
          _buildSelectSetting(
            'Language',
            'App display language',
            Icons.language_outlined,
            _language,
            ['English', 'Nepali', 'Hindi'],
            (value) => setState(() => _language = value),
          ),
          _buildDivider(),
          _buildToggleSetting(
            'Dark Mode',
            'Switch to dark theme (coming soon)',
            _darkMode,
            (value) => setState(() => _darkMode = value),
          ),
        ],
      ),
    );
  }

  // ========== ACCOUNT ACTIONS CARD ==========
  
  Widget _buildAccountActionsCard() {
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
        children: [
          _buildActionTile(
            'Change Password',
            'Update your account password',
            Icons.lock_outline,
            () => _showChangePasswordDialog(),
          ),
          _buildDivider(),
          _buildActionTile(
            'Help & Support',
            'Get help or contact support',
            Icons.help_outline,
            () {},
          ),
          _buildDivider(),
          _buildActionTile(
            'About SmartSplit',
            'Version 1.0.0',
            Icons.info_outline,
            () {},
          ),
          _buildDivider(),
          _buildActionTile(
            'Log Out',
            'Sign out of your account',
            Icons.logout,
            () => _showLogoutDialog(),
            isDestructive: true,
          ),
        ],
      ),
    );
  }

  // ========== HELPER WIDGETS ==========
  
  Widget _buildToggleSetting(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF481535),
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: const Color(0xFFA89CA3),
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: const Color(0xFF6A1F3B),
          activeTrackColor: const Color(0xFF6A1F3B).withOpacity(0.5),
        ),
      ],
    );
  }

  Widget _buildSelectSetting(
    String title,
    String subtitle,
    IconData icon,
    String value,
    List<String> options,
    Function(String) onChanged,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFE8D9E6), Color(0xFFF5E1DA)],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF481535), size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF481535),
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: const Color(0xFFA89CA3),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFE8D9E6),
            borderRadius: BorderRadius.circular(20),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF6A1F3B), size: 20),
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF481535),
              ),
              dropdownColor: const Color(0xFFFBF2E9),
              items: options.map((option) {
                return DropdownMenuItem(
                  value: option,
                  child: Text(option),
                );
              }).toList(),
              onChanged: (newValue) => onChanged(newValue!),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionTile(String title, String subtitle, IconData icon, VoidCallback onTap, {bool isDestructive = false}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDestructive
                      ? [const Color(0xFF9E182B), const Color(0xFF6A1F3B)]
                      : [const Color(0xFFB8C9E7), const Color(0xFFDDE7F2)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDestructive ? const Color(0xFF9E182B) : const Color(0xFF481535),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFFA89CA3),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: const Color(0xFFA89CA3),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Divider(
        color: const Color(0xFFE8D9E6).withOpacity(0.5),
        height: 1,
      ),
    );
  }

  // ========== DIALOGS & ACTIONS ==========
  
  Future<void> _selectExportDate(bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _exportStartDate : _exportEndDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF6A1F3B),
              onPrimary: Color(0xFFFBF2E9),
              surface: Color(0xFFFBF2E9),
              onSurface: Color(0xFF481535),
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _exportStartDate = picked;
        } else {
          _exportEndDate = picked;
        }
      });
    }
  }

  void _exportReport(String type) {
    final dateRange = '${DateFormat('MMM dd').format(_exportStartDate)} - ${DateFormat('MMM dd, yyyy').format(_exportEndDate)}';
    final categories = _selectedExportCategories.join(', ');
    
    Get.snackbar(
      'Export Started',
      'Generating ${type == 'expense' ? 'Expense Report' : 'Settlement Summary'}\n$dateRange • $_exportFormat • $categories',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF6A1F3B),
      colorText: const Color(0xFFFBF2E9),
      icon: const Icon(Icons.download_outlined, color: Color(0xFFFBF2E9)),
      margin: const EdgeInsets.all(16),
      borderRadius: 16,
      duration: const Duration(seconds: 4),
    );
  }

  void _showChangePasswordDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: const Color(0xFFFBF2E9),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6A1F3B), Color(0xFF481535)],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock_outline, color: Colors.white, size: 32),
              ),
              const SizedBox(height: 16),
              Text(
                'Change Password',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF481535),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Password change functionality coming soon!',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFFA89CA3),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6A1F3B),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'OK',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: const Color(0xFFFBF2E9),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF9E182B).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.logout, color: Color(0xFF9E182B), size: 32),
              ),
              const SizedBox(height: 16),
              Text(
                'Log Out?',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF481535),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Are you sure you want to log out of your account?',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFFA89CA3),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFE8D9E6), width: 2),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF481535),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        _authController.logout();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9E182B),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Log Out',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}