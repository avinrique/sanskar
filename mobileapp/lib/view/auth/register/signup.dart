import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobileapp/controller/auth_controller.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({Key? key}) : super(key: key);

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _passwordController;
  bool _obscurePassword = true;
  bool _isLoading = false;

  final AuthController _authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSignup() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final phone = int.tryParse(_phoneController.text.trim());

      final success = await _authController.register(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        fullname: _nameController.text.trim(),
        phoneNumber: phone,
      );

      setState(() => _isLoading = false);

      if (success) {
        Get.snackbar(
          "Success",
          "Welcome to SmartSplit, ${_nameController.text}!",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF6A1F3B),
          colorText: const Color(0xFFFBF2E9),
          icon: const Icon(Icons.celebration, color: Color(0xFFFBF2E9)),
          margin: const EdgeInsets.all(16),
          borderRadius: 16,
          duration: const Duration(seconds: 3),
        );
        Get.offAllNamed('/dashboard');
      } else {
        Get.snackbar(
          'Signup Failed',
          _authController.error.value,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF9E182B),
          colorText: const Color(0xFFFBF2E9),
          margin: const EdgeInsets.all(16),
          borderRadius: 16,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF2E9),
      
      body: SafeArea(
        child: Stack(
          children: [
            // ========== FLOATING BACKDROP BLOBS ==========
            _buildBackdropBlobs(),
            
            // ========== MAIN CONTENT ==========
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Back Button
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _buildBackButton(),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Signup Panel (Centered Card)
                    _buildSignupPanel(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========== BACKDROP BLOBS ==========
  
  /// Floating decorative blobs in background
  Widget _buildBackdropBlobs() {
    return Stack(
      children: [
        // Blob 1 - Top right (Peach)
        Positioned(
          top: -120,
          right: -100,
          child: Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFFEDAC7).withOpacity(0.35),
                  const Color(0xFFFEDAC7).withOpacity(0.1),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        
        // Blob 2 - Left middle (Lavender)
        Positioned(
          top: 250,
          left: -80,
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFE8D9E6).withOpacity(0.4),
                  const Color(0xFFE8D9E6).withOpacity(0.1),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        
        // Blob 3 - Right middle (Blue)
        Positioned(
          top: 450,
          right: -60,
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
        
        // Blob 4 - Bottom left (Pink)
        Positioned(
          bottom: 50,
          left: 30,
          child: Container(
            width: 180,
            height: 180,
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
      ],
    );
  }

  // ========== BACK BUTTON ==========
  
  Widget _buildBackButton() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8D9E6)),
      ),
      child: IconButton(
        onPressed: () => Get.back(),
        icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF481535), size: 20),
        tooltip: 'Go back',
      ),
    );
  }

  // ========== SIGNUP PANEL ==========
  
  /// Main centered panel with form
  Widget _buildSignupPanel() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 460),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0xFFE8D9E6), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF481535).withOpacity(0.1),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Column(
        children: [
          // Brand Header
          _buildBrandHeader(),
          
          const SizedBox(height: 32),
          
          // Form
          _buildForm(),
          
          const SizedBox(height: 28),
          
          // Submit Button
          _buildSubmitButton(),
          
          const SizedBox(height: 20),
          
          // Login Link
          _buildLoginLink(),
          
          const SizedBox(height: 20),
          
          // Footer Hint
          _buildFooterHint(),
        ],
      ),
    );
  }

  // ========== BRAND HEADER ==========
  
  Widget _buildBrandHeader() {
    return Column(
      children: [
        // Emblem
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6A1F3B), Color(0xFF481535)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6A1F3B).withOpacity(0.3),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.rocket_launch_outlined,
            color: Color(0xFFFBF2E9),
            size: 36,
          ),
        ),
        
        const SizedBox(height: 20),
        
        // Title
        Text(
          'Create Account',
          style: GoogleFonts.poppins(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF481535),
            letterSpacing: -0.5,
          ),
        ),
        
        const SizedBox(height: 8),
        
        // Subtitle
        Text(
          'Start splitting expenses smartly with friends',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: const Color(0xFFA89CA3),
          ),
        ),
      ],
    );
  }

  // ========== FORM ==========
  
  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // Name Field
          _buildInputGroup(
            label: 'Full Name',
            gradient: const LinearGradient(
              colors: [Color(0xFFF2ABAF), Color(0xFFFEDAC7)],
            ),
            icon: Icons.person_outline,
            child: TextFormField(
              controller: _nameController,
              keyboardType: TextInputType.name,
              style: _inputTextStyle(),
              decoration: _inputDecoration(
                hintText: 'e.g. Dipshikha Basnet',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your name';
                }
                return null;
              },
            ),
          ),
          
          const SizedBox(height: 18),
          
          // Email Field
          _buildInputGroup(
            label: 'Email Address',
            gradient: const LinearGradient(
              colors: [Color(0xFFB8C9E7), Color(0xFFDDE7F2)],
            ),
            icon: Icons.email_outlined,
            child: TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              style: _inputTextStyle(),
              decoration: _inputDecoration(
                hintText: 'name@email.com',
              ),
              validator: (value) {
                if (value == null || !GetUtils.isEmail(value)) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
          ),
          
          const SizedBox(height: 18),
          
          // Phone Field
          _buildInputGroup(
            label: 'Phone Number',
            gradient: const LinearGradient(
              colors: [Color(0xFFF5E1DA), Color(0xFFFEDAC7)],
            ),
            icon: Icons.phone_outlined,
            child: TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              style: _inputTextStyle(),
              decoration: _inputDecoration(
                hintText: '98XXXXXXXX',
              ),
              validator: (value) {
                if (value == null || value.length < 10) {
                  return 'Enter a valid 10-digit number';
                }
                return null;
              },
            ),
          ),
          
          const SizedBox(height: 18),
          
          // Password Field
          _buildInputGroup(
            label: 'Password',
            gradient: const LinearGradient(
              colors: [Color(0xFFE8D9E6), Color(0xFFF5E1DA)],
            ),
            icon: Icons.lock_outline,
            child: TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              style: _inputTextStyle(),
              decoration: _inputDecoration(
                hintText: 'Create a strong password',
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: const Color(0xFFA89CA3),
                    size: 22,
                  ),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a password';
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Input group with label and gradient icon
  Widget _buildInputGroup({
    required String label,
    required Gradient gradient,
    required IconData icon,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF6A1F3B),
              letterSpacing: 0.3,
            ),
          ),
        ),
        Stack(
          children: [
            child,
            // Gradient icon positioned absolutely
            Positioned(
              left: 12,
              top: 0,
              bottom: 0,
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: const Color(0xFF481535)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Input text style
  TextStyle _inputTextStyle() {
    return GoogleFonts.poppins(
      fontSize: 15,
      color: const Color(0xFF481535),
    );
  }

  /// Input decoration
  InputDecoration _inputDecoration({
    required String hintText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: GoogleFonts.poppins(
        color: const Color(0xFFC2B6B0),
        fontSize: 14,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF5E1DA).withOpacity(0.3),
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
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF9E182B), width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF9E182B), width: 2),
      ),
      contentPadding: const EdgeInsets.only(left: 64, right: 20, top: 18, bottom: 18),
    );
  }

  // ========== SUBMIT BUTTON ==========
  
  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      height: 56,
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
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleSignup,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _isLoading
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFBF2E9)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Creating account...',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFFBF2E9),
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.rocket_launch, color: Color(0xFFFBF2E9), size: 22),
                  const SizedBox(width: 10),
                  Text(
                    'Sign Up',
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFFBF2E9),
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ========== LOGIN LINK ==========
  
  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account? ',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: const Color(0xFFA89CA3),
          ),
        ),
        GestureDetector(
          onTap: () => Get.toNamed('/login'),
          child: Text(
            'Log In',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF6A1F3B),
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  // ========== FOOTER HINT ==========
  
  Widget _buildFooterHint() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFDDE7F2).withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFB8C9E7).withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.verified_user_outlined, size: 16, color: Color(0xFF6A1F3B)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'By signing up, you agree to our terms',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: const Color(0xFF6A1F3B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}