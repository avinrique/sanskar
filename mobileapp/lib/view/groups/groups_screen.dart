import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/bottom_nav_bar.dart';
import '../../controller/group_controller.dart';
import '../../controller/auth_controller.dart';
import '../../model/group_model.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  int _currentIndex = 1;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _newGroupNameController = TextEditingController();
  final TextEditingController _memberSearchController = TextEditingController();

  final GroupController _groupController = Get.put(GroupController());
  final AuthController _authController = Get.find<AuthController>();

  @override
  void dispose() {
    _searchController.dispose();
    _newGroupNameController.dispose();
    _memberSearchController.dispose();
    super.dispose();
  }

  // Delete Group
  void _deleteGroup(String groupId, String groupName) async {
    final success = await _groupController.deleteGroup(groupId);
    Get.back();

    Get.snackbar(
      success ? 'Group Deleted' : 'Error',
      success ? '$groupName has been removed' : 'Failed to delete group',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: success ? const Color(0xFF9E182B) : const Color(0xFF9E182B),
      colorText: const Color(0xFFFBF2E9),
      icon: const Icon(Icons.delete_outline, color: Color(0xFFFBF2E9)),
      margin: const EdgeInsets.all(16),
      borderRadius: 16,
    );
  }

  // Create New Group
  void _createNewGroup() async {
    if (_newGroupNameController.text.trim().isNotEmpty) {
      final success = await _groupController.createGroup(
        _newGroupNameController.text.trim(),
      );
      _newGroupNameController.clear();
      Get.back();

      if (success) {
        Get.snackbar(
          'Success',
          'Group created successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF6A1F3B),
          colorText: const Color(0xFFFBF2E9),
          icon: const Icon(Icons.check_circle_outline, color: Color(0xFFFBF2E9)),
          margin: const EdgeInsets.all(16),
          borderRadius: 16,
        );
      }
    }
  }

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
              colors: [Color(0xFFF2ABAF), Color(0xFFFEDAC7)],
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
              child: const Icon(Icons.groups, color: Color(0xFF481535), size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              'My Groups',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF481535),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.add_circle_outline, color: Color(0xFF481535), size: 26),
                onPressed: () => _showCreateGroupSheet(context),
                tooltip: 'Create new group',
              ),
            ),
          ),
        ],
      ),

      body: Stack(
        children: [
          // Floating decorative blobs
          _buildBackdropBlobs(),
          
          // Main content
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Overall Balance Card
                  _buildBalanceCard(),
                  
                  const SizedBox(height: 24),
                  
                  // Search Bar
                  _buildSearchBar(),
                  
                  const SizedBox(height: 28),
                  
                  // Section Header
                  Obx(() => _buildSectionHeader()),

                  const SizedBox(height: 16),

                  // Groups List
                  Obx(() {
                    final allGroups = _groupController.groups;
                    final searchText = _searchController.text.toLowerCase();
                    final filteredGroups = searchText.isEmpty
                        ? allGroups
                        : allGroups.where((g) =>
                            g.name.toLowerCase().contains(searchText)).toList();

                    if (filteredGroups.isEmpty) {
                      return _buildEmptyState();
                    }
                    return _buildGroupsList(filteredGroups);
                  }),
                  
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),

      floatingActionButton: _buildFloatingActionButton(),
      
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (index == 0) Get.offNamed('/dashboard');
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
          left: -80,
          child: Container(
            width: 200,
            height: 200,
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
          top: 300,
          right: -60,
          child: Container(
            width: 180,
            height: 180,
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
          bottom: 200,
          left: -50,
          child: Container(
            width: 150,
            height: 150,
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
      ],
    );
  }

  // ========== BALANCE CARD ==========
  
  Widget _buildBalanceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Color(0xFFFBF2E9),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Total Group Balance',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Rs. 10,500',
            style: GoogleFonts.poppins(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Across ${_groupController.groups.length} active groups',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  // ========== SEARCH BAR ==========
  
  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFBF2E9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8D9E6), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() {}),
        style: GoogleFonts.poppins(
          fontSize: 15,
          color: const Color(0xFF481535),
        ),
        decoration: InputDecoration(
          hintText: 'Search groups...',
          hintStyle: GoogleFonts.poppins(
            color: const Color(0xFFC2B6B0),
            fontSize: 14,
          ),
          prefixIcon: const Icon(Icons.search, color: Color(0xFF6A1F3B), size: 22),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Color(0xFFA89CA3), size: 20),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }

  // ========== SECTION HEADER ==========
  
  Widget _buildSectionHeader() {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: const Color(0xFF6A1F3B),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'Active Groups',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF481535),
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF6A1F3B).withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '${_groupController.groups.length} groups',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF6A1F3B),
            ),
          ),
        ),
      ],
    );
  }

  // ========== GROUPS LIST ==========
  
  Widget _buildGroupsList(List<GroupModel> groups) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: groups.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final group = groups[index];
        return _buildGroupCard(group);
      },
    );
  }

  static const _gradients = [
    LinearGradient(colors: [Color(0xFFF2ABAF), Color(0xFFFEDAC7)]),
    LinearGradient(colors: [Color(0xFFB8C9E7), Color(0xFFDDE7F2)]),
    LinearGradient(colors: [Color(0xFFE8D9E6), Color(0xFFF5E1DA)]),
    LinearGradient(colors: [Color(0xFFF5E1DA), Color(0xFFFEDAC7)]),
  ];

  Widget _buildGroupCard(GroupModel group) {
    final gradientIndex = group.name.length % _gradients.length;
    final gradient = _gradients[gradientIndex];

    return GestureDetector(
      onTap: () => _showMemberManagement(context, group),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFFBF2E9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFE8D9E6).withOpacity(0.5),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.group_outlined,
                color: Color(0xFF481535),
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group.name,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF481535),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.people_outline,
                        size: 14,
                        color: Color(0xFFA89CA3),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${group.members.length} members',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFFA89CA3),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFFA89CA3), size: 24),
          ],
        ),
      ),
    );
  }

  // ========== EMPTY STATE ==========
  
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFDDE7F2).withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off,
                size: 48,
                color: Color(0xFFA89CA3),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No groups found',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF481535),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: const Color(0xFFA89CA3),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========== FLOATING ACTION BUTTON ==========
  
  Widget _buildFloatingActionButton() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF6A1F3B), Color(0xFF481535)],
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
        onPressed: () => _showCreateGroupSheet(context),
        backgroundColor: Colors.transparent,
        elevation: 0,
        icon: const Icon(Icons.add_circle_outline, color: Colors.white),
        label: Text(
          'New Group',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ========== CREATE GROUP MODAL ==========
  
  void _showCreateGroupSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: const BoxDecoration(
            color: Color(0xFFFBF2E9),
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6A1F3B), Color(0xFF481535)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.group_add, color: Color(0xFFFBF2E9), size: 24),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Create New Group',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF481535),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Group Name Input
              Text(
                'Group Name',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF6A1F3B),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _newGroupNameController,
                autofocus: true,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  color: const Color(0xFF481535),
                ),
                decoration: InputDecoration(
                  hintText: 'e.g. Trip to Pokhara',
                  hintStyle: GoogleFonts.poppins(
                    color: const Color(0xFFC2B6B0),
                    fontSize: 14,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFE8D9E6), width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFF6A1F3B), width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Add Members Option
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFDDE7F2).withOpacity(0.4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFB8C9E7).withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFB8C9E7), Color(0xFFDDE7F2)],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.person_add_outlined, color: Color(0xFF481535), size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Add members later from contacts',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: const Color(0xFF6A1F3B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Create Button
              Container(
                width: double.infinity,
                height: 54,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6A1F3B), Color(0xFF481535)],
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
                child: ElevatedButton(
                  onPressed: _createNewGroup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle_outline, color: Colors.white),
                      const SizedBox(width: 10),
                      Text(
                        'Create Group',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // ========== MEMBER MANAGEMENT MODAL ==========

  void _showMemberManagement(BuildContext context, GroupModel group) {
    _groupController.fetchGroupDetails(group.id);
    final myId = _authController.user.value?.id ?? '';

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(28),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        decoration: const BoxDecoration(
          color: Color(0xFFFBF2E9),
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group.name,
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF481535),
                          ),
                        ),
                        Text(
                          'Group Members',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: const Color(0xFFA89CA3),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (group.createdBy?.id == myId)
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF9E182B).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Color(0xFF9E182B)),
                        onPressed: () {
                          Get.back();
                          _showDeleteConfirmation(group.id, group.name);
                        },
                        tooltip: 'Delete group',
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              ...group.members.map((member) {
                final isAdmin = member.role == 'admin';
                final isMe = member.user.id == myId;
                final displayName = isMe ? 'You' : (member.user.fullname ?? member.user.username);
                return _buildMemberTile(
                  displayName,
                  isAdmin ? 'Admin' : 'Member',
                  isAdmin,
                  isMe ? null : () async {
                    await _groupController.removeMember(group.id, member.user.id);
                    Get.back();
                  },
                );
              }),
              const SizedBox(height: 20),
              // Search and add member
              TextField(
                controller: _memberSearchController,
                onChanged: (val) => _groupController.searchUsers(val),
                style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF481535)),
                decoration: InputDecoration(
                  hintText: 'Search users by name or email...',
                  hintStyle: GoogleFonts.poppins(color: const Color(0xFFC2B6B0), fontSize: 13),
                  prefixIcon: const Icon(Icons.search, color: Color(0xFF6A1F3B)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE8D9E6), width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE8D9E6), width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
              Obx(() {
                final results = _groupController.searchResults;
                if (results.isEmpty) return const SizedBox.shrink();
                return Column(
                  children: results.map((u) {
                    final alreadyMember = group.members.any((m) => m.user.id == u.id);
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFB8C9E7),
                        child: Text(
                          (u.fullname ?? u.username).isNotEmpty
                              ? (u.fullname ?? u.username)[0].toUpperCase()
                              : '?',
                          style: const TextStyle(color: Color(0xFF481535)),
                        ),
                      ),
                      title: Text(
                        u.fullname ?? u.username,
                        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(u.email, style: GoogleFonts.poppins(fontSize: 11)),
                      trailing: alreadyMember
                          ? const Icon(Icons.check_circle, color: Color(0xFF6A1F3B))
                          : IconButton(
                              icon: const Icon(Icons.person_add, color: Color(0xFF6A1F3B)),
                              onPressed: () async {
                                await _groupController.addMember(group.id, u.id);
                                _memberSearchController.clear();
                                _groupController.searchResults.clear();
                                Get.back();
                              },
                            ),
                    );
                  }).toList(),
                );
              }),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMemberTile(String name, String role, bool isAdmin, VoidCallback? onRemove) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8D9E6)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isAdmin
                    ? [const Color(0xFF6A1F3B), const Color(0xFF481535)]
                    : [const Color(0xFFB8C9E7), const Color(0xFFDDE7F2)],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isAdmin ? Icons.star : Icons.person,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF481535),
                  ),
                ),
                Text(
                  role,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFFA89CA3),
                  ),
                ),
              ],
            ),
          ),
          if (onRemove != null)
            IconButton(
              icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF9E182B), size: 20),
              onPressed: onRemove,
              tooltip: 'Remove member',
            ),
        ],
      ),
    );
  }

  // ========== DELETE CONFIRMATION ==========
  
  void _showDeleteConfirmation(String groupId, String groupName) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: const Color(0xFFFBF2E9),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF9E182B).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.warning_amber_rounded, color: Color(0xFF9E182B), size: 40),
              ),
              const SizedBox(height: 20),
              Text(
                'Delete Group?',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF481535),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'This action cannot be undone. All group data will be permanently deleted.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFFA89CA3),
                  height: 1.5,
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
                        _deleteGroup(groupId, groupName);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9E182B),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Delete',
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