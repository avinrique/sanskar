import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFBF2E9),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF481535).withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(28),
        ),
        child: SizedBox(
          height: 70,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  index: 0,
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  label: 'Home',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6A1F3B), Color(0xFF481535)],
                  ),
                ),
                _buildNavItem(
                  index: 1,
                  icon: Icons.group_outlined,
                  activeIcon: Icons.group,
                  label: 'Groups',
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF2ABAF), Color(0xFFFEDAC7)],
                  ),
                ),
                _buildNavItem(
                  index: 2,
                  icon: Icons.history_outlined,
                  activeIcon: Icons.history,
                  label: 'Activity',
                  gradient: const LinearGradient(
                    colors: [Color(0xFFB8C9E7), Color(0xFFDDE7F2)],
                  ),
                ),
                _buildNavItem(
                  index: 3,
                  icon: Icons.person_outline,
                  activeIcon: Icons.person,
                  label: 'Profile',
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE8D9E6), Color(0xFFF5E1DA)],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build individual nav item with animation
  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required Gradient gradient,
  }) {
    final isActive = currentIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          // Update state
          onTap(index);

          // Navigate based on index
          switch (index) {
            case 0:
              if (currentIndex != 0) Get.offAllNamed('/dashboard');
              break;
            case 1:
              if (currentIndex != 1) Get.toNamed('/groups');
              break;
            case 2:
              if (currentIndex != 2) Get.toNamed('/analytics');
              break;
            case 3:
              if (currentIndex != 3) Get.toNamed('/settings');
              break;
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon with gradient background when active
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                padding: EdgeInsets.all(isActive ? 8 : 6),
                decoration: BoxDecoration(
                  gradient: isActive ? gradient : null,
                  color: isActive ? null : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: const Color(0xFF6A1F3B).withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  isActive ? activeIcon : icon,
                  color: isActive
                      ? const Color(0xFFFBF2E9)
                      : const Color(0xFFA89CA3),
                  size: isActive ? 22 : 20,
                ),
              ),

              const SizedBox(height: 2),

              // Label
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                style: GoogleFonts.poppins(
                  fontSize: isActive ? 10 : 9,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: isActive
                      ? const Color(0xFF481535)
                      : const Color(0xFFA89CA3),
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}