import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Soft lavender background
      backgroundColor: const Color(0xFFE8D9E6),
      
      body: SafeArea(
        child: Stack(
          children: [
            // ========== FLOATING DECORATIVE CIRCLES ==========
            _buildFloatingDecorations(),
            
            // ========== MAIN CONTENT ==========
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  
                  // Hero Section - App Icon & Welcome
                  _buildHeroSection(),
                  
                  const Spacer(flex: 1),
                  
                  // Feature Pills
                  _buildFeaturePills(),
                  
                  const Spacer(flex: 3),
                  
                  // Bottom Action Buttons
                  _buildActionButtons(),
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========== FLOATING DECORATIONS ==========
  
  /// Beautiful floating circles with gradients
  Widget _buildFloatingDecorations() {
    return Stack(
      children: [
        // Top right - Pink gradient circle
        Positioned(
          top: -80,
          right: -60,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFF2ABAF).withOpacity(0.4),
                  const Color(0xFFF2ABAF).withOpacity(0.1),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
            ),
          ),
        ),
        
        // Middle left - Blue gradient circle
        Positioned(
          top: 200,
          left: -100,
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFB8C9E7).withOpacity(0.35),
                  const Color(0xFFB8C9E7).withOpacity(0.1),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
        ),
        
        // Bottom right - Peach gradient circle
        Positioned(
          bottom: 100,
          right: -50,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFFEDAC7).withOpacity(0.4),
                  const Color(0xFFFEDAC7).withOpacity(0.1),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
            ),
          ),
        ),
        
        // Bottom left small - Lavender
        Positioned(
          bottom: -60,
          left: 40,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFE8D9E6).withOpacity(0.5),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        
        // Small accent circle - top left
        Positioned(
          top: 120,
          left: 60,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFF5E1DA).withOpacity(0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ========== HERO SECTION ==========
  
  /// App emblem, title, and tagline
  Widget _buildHeroSection() {
    return Column(
      children: [
        // Tilted emblem with layers (like DailyThoughts)
        Stack(
          alignment: Alignment.center,
          children: [
            // Outer glow layer
            Transform.rotate(
              angle: -0.12,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF6A1F3B).withOpacity(0.2),
                      const Color(0xFF481535).withOpacity(0.1),
                    ],
                  ),
                ),
              ),
            ),
            
            // Main emblem
            Transform.rotate(
              angle: -0.12,
              child: Container(
                width: 90,
                height: 90,
                padding: const EdgeInsets.all(18),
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
                child: Transform.rotate(
                  angle: 0.12,
                  child: const Icon(
                    Icons.auto_graph,
                    color: Color(0xFFFBF2E9),
                    size: 48,
                  ),
                ),
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 32),
        
        // App Name with gradient
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF481535), Color(0xFF6A1F3B)],
          ).createShader(bounds),
          child: Text(
            'SmartSplit',
            style: GoogleFonts.poppins(
              fontSize: 44,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -1,
              height: 1,
            ),
          ),
        ),
        
        const SizedBox(height: 20),
        
        // Main Tagline - Big and bold
        Text(
          'Split bills,\nnot friendships.',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF481535),
            height: 1.3,
            letterSpacing: -0.5,
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Subtitle
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Split expenses and settle debts with your friends, smartly and effortlessly.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 15,
              color: const Color(0xFFA89CA3),
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }

  // ========== FEATURE PILLS ==========
  
  /// Three feature highlight pills
  Widget _buildFeaturePills() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildFeaturePill(
          icon: Icons.group_outlined,
          label: 'Groups',
          gradient: const LinearGradient(
            colors: [Color(0xFFF2ABAF), Color(0xFFFEDAC7)],
          ),
        ),
        const SizedBox(width: 12),
        _buildFeaturePill(
          icon: Icons.receipt_long_outlined,
          label: 'Expenses',
          gradient: const LinearGradient(
            colors: [Color(0xFFB8C9E7), Color(0xFFDDE7F2)],
          ),
        ),
        const SizedBox(width: 12),
        _buildFeaturePill(
          icon: Icons.check_circle_outline,
          label: 'Settle',
          gradient: const LinearGradient(
            colors: [Color(0xFFE8D9E6), Color(0xFFF5E1DA)],
          ),
        ),
      ],
    );
  }

  /// Individual feature pill
  Widget _buildFeaturePill({
    required IconData icon,
    required String label,
    required Gradient gradient,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.5),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: const Color(0xFF481535)),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF481535),
            ),
          ),
        ],
      ),
    );
  }

  // ========== ACTION BUTTONS ==========
  
  /// Get Started & Login buttons
  Widget _buildActionButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Primary Button - Get Started
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [Color(0xFF6A1F3B), Color(0xFF481535)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6A1F3B).withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: () => Get.toNamed('/signup'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: const Color(0xFFFBF2E9),
              shadowColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.rocket_launch_outlined, size: 22),
                const SizedBox(width: 10),
                Text(
                  'Get Started',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Secondary Button - Login
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: const Color(0xFFFBF2E9),
            border: Border.all(
              color: const Color(0xFF6A1F3B).withOpacity(0.3),
              width: 2,
            ),
          ),
          child: OutlinedButton(
            onPressed: () => Get.toNamed('/login'),
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: const Color(0xFF6A1F3B),
              side: BorderSide.none,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.login_outlined, size: 20),
                const SizedBox(width: 10),
                Text(
                  'Already have an account?',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        
        const SizedBox(height: 20),
        
        // Footer text
        Text(
          'Join thousands splitting smarter',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: const Color(0xFFC2B6B0),
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}