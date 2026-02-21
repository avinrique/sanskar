import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../controller/group_controller.dart';
import '../../controller/expense_controller.dart';
import '../../controller/auth_controller.dart';
import '../../model/group_model.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  late TextEditingController _descriptionController;
  late TextEditingController _amountController;

  DateTime _selectedDate = DateTime.now();
  String _selectedCategory = 'Food';
  String? _selectedGroupId;

  final GroupController _groupController = Get.put(GroupController());
  final ExpenseController _expenseController = Get.put(ExpenseController());
  final AuthController _authController = Get.find<AuthController>();

  List<GroupMember> get _currentMembers {
    if (_selectedGroupId == null) return [];
    final group = _groupController.groups.firstWhereOrNull((g) => g.id == _selectedGroupId);
    return group?.members ?? [];
  }

  final List<Map<String, dynamic>> _categories = [
    {
      'name': 'Food',
      'icon': Icons.restaurant_outlined,
      'gradient': const LinearGradient(colors: [Color(0xFFF2ABAF), Color(0xFFFEDAC7)]),
    },
    {
      'name': 'Transport',
      'icon': Icons.directions_car_outlined,
      'gradient': const LinearGradient(colors: [Color(0xFFB8C9E7), Color(0xFFDDE7F2)]),
    },
    {
      'name': 'Bills',
      'icon': Icons.flash_on_outlined,
      'gradient': const LinearGradient(colors: [Color(0xFFFEDAC7), Color(0xFFF5E1DA)]),
    },
    {
      'name': 'Shopping',
      'icon': Icons.shopping_bag_outlined,
      'gradient': const LinearGradient(colors: [Color(0xFFE8D9E6), Color(0xFFF5E1DA)]),
    },
    {
      'name': 'Other',
      'icon': Icons.more_horiz,
      'gradient': const LinearGradient(colors: [Color(0xFFC2B6B0), Color(0xFFA89CA3)]),
    },
  ];

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController();
    _amountController = TextEditingController();
    _amountController.addListener(_onAmountChanged);
    // Set initial group if available
    if (_groupController.groups.isNotEmpty) {
      _selectedGroupId = _groupController.groups.first.id;
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _onAmountChanged() {
    setState(() {});
  }

  // Date Picker
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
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
            dialogBackgroundColor: const Color(0xFFFBF2E9),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  double _calculateSplitAmount() {
    double total = double.tryParse(_amountController.text) ?? 0.0;
    final members = _currentMembers;
    if (members.isEmpty) return 0;
    return total / members.length;
  }

  void _saveExpense() async {
    if (_amountController.text.isEmpty || _descriptionController.text.isEmpty) {
      Get.snackbar(
        'Missing Information',
        'Please fill in amount and description',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF9E182B),
        colorText: const Color(0xFFFBF2E9),
        icon: const Icon(Icons.warning_amber_rounded, color: Color(0xFFFBF2E9)),
        margin: const EdgeInsets.all(16),
        borderRadius: 16,
      );
      return;
    }

    if (_selectedGroupId == null) {
      Get.snackbar(
        'No Group Selected',
        'Please select a group first',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF9E182B),
        colorText: const Color(0xFFFBF2E9),
        margin: const EdgeInsets.all(16),
        borderRadius: 16,
      );
      return;
    }

    final success = await _expenseController.createExpense({
      'description': _descriptionController.text.trim(),
      'amount': double.parse(_amountController.text),
      'category': _selectedCategory,
      'group': _selectedGroupId,
      'splitType': 'equal',
      'date': _selectedDate.toIso8601String(),
    });

    if (success) {
      Get.back();
      Get.snackbar(
        'Expense Added!',
        'Successfully added',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF6A1F3B),
        colorText: const Color(0xFFFBF2E9),
        icon: const Icon(Icons.check_circle_outline, color: Color(0xFFFBF2E9)),
        margin: const EdgeInsets.all(16),
        borderRadius: 16,
        duration: const Duration(seconds: 3),
      );
    } else {
      Get.snackbar(
        'Error',
        'Failed to create expense',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF9E182B),
        colorText: const Color(0xFFFBF2E9),
        margin: const EdgeInsets.all(16),
        borderRadius: 16,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8D9E6),
      
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFB8C9E7), Color(0xFFDDE7F2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.close, color: Color(0xFF481535), size: 22),
            onPressed: () => Get.back(),
          ),
        ),
        title: Text(
          'Add Expense',
          style: GoogleFonts.poppins(
            color: const Color(0xFF481535),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),

      body: Stack(
        children: [
          // Floating backdrop blobs
          _buildBackdropBlobs(),
          
          // Main content
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Amount Card (Hero element)
                  _buildAmountCard(),
                  
                  const SizedBox(height: 24),
                  
                  // Group Selection
                  _buildGroupSelection(),
                  
                  const SizedBox(height: 20),
                  
                  // Description
                  _buildDescriptionField(),
                  
                  const SizedBox(height: 20),
                  
                  // Date Selector
                  _buildDateSelector(),
                  
                  const SizedBox(height: 24),
                  
                  // Category Section
                  _buildCategorySection(),
                  
                  const SizedBox(height: 28),
                  
                  // Split Summary
                  _buildSplitSection(),
                  
                  const SizedBox(height: 32),
                  
                  // Save Button
                  _buildSaveButton(),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ========== BACKDROP BLOBS ==========
  
  Widget _buildBackdropBlobs() {
    return Stack(
      children: [
        Positioned(
          top: -80,
          right: -60,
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
          top: 250,
          left: -70,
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
          bottom: 200,
          right: -50,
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
      ],
    );
  }

  // ========== AMOUNT CARD ==========
  
  Widget _buildAmountCard() {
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
                  Icons.currency_rupee,
                  color: Color(0xFFFBF2E9),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Amount (NPR)',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            style: GoogleFonts.poppins(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
            decoration: InputDecoration(
              hintText: '0.00',
              hintStyle: GoogleFonts.poppins(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.white.withOpacity(0.3),
              ),
              prefixText: 'Rs. ',
              prefixStyle: GoogleFonts.poppins(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _amountController.text.isNotEmpty
                ? 'Rs. ${_calculateSplitAmount().toStringAsFixed(2)} per person'
                : 'Enter the total amount',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  // ========== GROUP SELECTION ==========
  
  Widget _buildGroupSelection() {
    return Obx(() {
      final groups = _groupController.groups;
      if (groups.isEmpty) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('Select Group'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFBF2E9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE8D9E6), width: 2),
              ),
              child: Text(
                'No groups yet. Create a group first.',
                style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFFA89CA3)),
              ),
            ),
          ],
        );
      }

      // Ensure selected group is valid
      if (_selectedGroupId == null || !groups.any((g) => g.id == _selectedGroupId)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _selectedGroupId = groups.first.id);
        });
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel('Select Group'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFBF2E9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE8D9E6), width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedGroupId,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF6A1F3B)),
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  color: const Color(0xFF481535),
                  fontWeight: FontWeight.w600,
                ),
                dropdownColor: const Color(0xFFFBF2E9),
                items: groups.map((group) {
                  return DropdownMenuItem(
                    value: group.id,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFF2ABAF), Color(0xFFFEDAC7)],
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.group, size: 16, color: Color(0xFF481535)),
                        ),
                        const SizedBox(width: 10),
                        Flexible(child: Text(group.name, overflow: TextOverflow.ellipsis)),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedGroupId = value!);
                },
              ),
            ),
          ),
        ],
      );
    });
  }

  // ========== DESCRIPTION FIELD ==========
  
  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Description'),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFBF2E9),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE8D9E6), width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: _descriptionController,
            style: GoogleFonts.poppins(
              fontSize: 15,
              color: const Color(0xFF481535),
            ),
            decoration: InputDecoration(
              hintText: 'What was this for?',
              hintStyle: GoogleFonts.poppins(
                color: const Color(0xFFC2B6B0),
                fontSize: 14,
              ),
              prefixIcon: Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE8D9E6), Color(0xFFF5E1DA)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.notes, size: 20, color: Color(0xFF481535)),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            ),
          ),
        ),
      ],
    );
  }

  // ========== DATE SELECTOR ==========
  
  Widget _buildDateSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Date'),
        const SizedBox(height: 10),
        InkWell(
          onTap: () => _selectDate(context),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFFBF2E9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE8D9E6), width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFB8C9E7), Color(0xFFDDE7F2)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.calendar_today_outlined,
                    size: 20,
                    color: Color(0xFF481535),
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  DateFormat('EEEE, MMM dd, yyyy').format(_selectedDate),
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF481535),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ========== CATEGORY SECTION ==========
  
  Widget _buildCategorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Category'),
        const SizedBox(height: 14),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final category = _categories[index];
              final isSelected = _selectedCategory == category['name'];
              
              return GestureDetector(
                onTap: () => setState(() => _selectedCategory = category['name']),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  margin: const EdgeInsets.only(right: 12),
                  width: 85,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: isSelected ? category['gradient'] : null,
                    color: isSelected ? null : const Color(0xFFFBF2E9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? Colors.transparent
                          : const Color(0xFFE8D9E6),
                      width: 2,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: const Color(0xFF6A1F3B).withOpacity(0.2),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        category['icon'],
                        size: 32,
                        color: const Color(0xFF481535),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        category['name'],
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: const Color(0xFF481535),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ========== SPLIT SECTION ==========
  
  Widget _buildSplitSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildLabel('Split Summary'),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6A1F3B), Color(0xFF481535)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Equally',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFFBF2E9),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFFBF2E9),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE8D9E6), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: () {
              final members = _currentMembers;
              final myId = _authController.user.value?.id ?? '';
              final split = _calculateSplitAmount();

              if (members.isEmpty) {
                return [Text('Select a group to see split', style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFFA89CA3)))];
              }

              return members.asMap().entries.map((entry) {
                final index = entry.key;
                final member = entry.value;
                final isMe = member.user.id == myId;
                final displayName = isMe ? 'You' : (member.user.fullname ?? member.user.username);
                final isLast = index == members.length - 1;

                return Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isMe
                                  ? [const Color(0xFF6A1F3B), const Color(0xFF481535)]
                                  : [const Color(0xFFB8C9E7), const Color(0xFFDDE7F2)],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            displayName.isNotEmpty ? displayName[0].toUpperCase() : '?',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            displayName,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF481535),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          'Rs. ${split.toStringAsFixed(2)}',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF6A1F3B),
                          ),
                        ),
                      ],
                    ),
                    if (!isLast) ...[
                      const SizedBox(height: 12),
                      Divider(color: const Color(0xFFE8D9E6).withOpacity(0.5), height: 1),
                      const SizedBox(height: 12),
                    ],
                  ],
                );
              }).toList();
            }(),
          ),
        ),
      ],
    );
  }

  // ========== SAVE BUTTON ==========
  
  Widget _buildSaveButton() {
    return Container(
      width: double.infinity,
      height: 56,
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
      child: ElevatedButton(
        onPressed: _saveExpense,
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
            const Icon(Icons.check_circle_outline, color: Colors.white, size: 22),
            const SizedBox(width: 10),
            Text(
              'Save Expense',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========== LABEL HELPER ==========
  
  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF6A1F3B),
        letterSpacing: 0.3,
      ),
    );
  }
}