import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobileapp/controller/auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  bool _obscurePassword = true;
  bool _isLoading = false;

  final AuthController _authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final success = await _authController.login(
        identifier: _emailController.text.trim(),
        password: _passwordController.text,
      );

      setState(() => _isLoading = false);

      if (success) {
        Get.offAllNamed('/dashboard');
      } else {
        Get.snackbar(
          'Login Failed',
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
                    
                    // Login Panel (Centered Card)
                    _buildLoginPanel(),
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
        // Blob 1 - Top right (Pink)
        Positioned(
          top: -100,
          right: -80,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFF2ABAF).withOpacity(0.3),
                  const Color(0xFFF2ABAF).withOpacity(0.1),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        
        // Blob 2 - Middle left (Blue)
        Positioned(
          top: 300,
          left: -100,
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFB8C9E7).withOpacity(0.3),
                  const Color(0xFFB8C9E7).withOpacity(0.1),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        
        // Blob 3 - Bottom right (Peach)
        Positioned(
          bottom: -60,
          right: -50,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFFEDAC7).withOpacity(0.35),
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

  // ========== LOGIN PANEL ==========
  
  /// Main centered panel with form
  Widget _buildLoginPanel() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 440),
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
          
          const SizedBox(height: 36),
          
          // Form
          _buildForm(),
          
          const SizedBox(height: 28),
          
          // Submit Button
          _buildSubmitButton(),
          
          const SizedBox(height: 24),
          
          // Sign Up Link
          _buildSignUpLink(),
          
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
            Icons.auto_graph,
            color: Color(0xFFFBF2E9),
            size: 36,
          ),
        ),
        
        const SizedBox(height: 20),
        
        // Title
        Text(
          'Welcome Back!',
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
          'Sign in to manage your shared expenses',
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
          // Email Field
          _buildInputGroup(
            label: 'Email Address',
            child: TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: const Color(0xFF481535),
              ),
              decoration: InputDecoration(
                hintText: 'name@email.com',
                hintStyle: GoogleFonts.poppins(
                  color: const Color(0xFFC2B6B0),
                  fontSize: 14,
                ),
                prefixIcon: Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFB8C9E7), Color(0xFFDDE7F2)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.email_outlined, size: 20, color: Color(0xFF481535)),
                ),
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
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              ),
              validator: (value) => 
                GetUtils.isEmail(value ?? '') ? null : 'Please enter a valid email',
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Password Field
          _buildInputGroup(
            label: 'Password',
            child: TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: const Color(0xFF481535),
              ),
              decoration: InputDecoration(
                hintText: '••••••••',
                hintStyle: GoogleFonts.poppins(
                  color: const Color(0xFFC2B6B0),
                  fontSize: 18,
                  letterSpacing: 2,
                ),
                prefixIcon: Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF2ABAF), Color(0xFFFEDAC7)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.lock_outline, size: 20, color: Color(0xFF481535)),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: const Color(0xFFA89CA3),
                    size: 22,
                  ),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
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
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              ),
              validator: (value) => 
                (value == null || value.isEmpty) ? 'Please enter your password' : null,
            ),
          ),
        ],
      ),
    );
  }

  /// Input group with label
  Widget _buildInputGroup({required String label, required Widget child}) {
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
        child,
      ],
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
        onPressed: _isLoading ? null : _handleLogin,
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
                    'Please wait...',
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
                  const Icon(Icons.lock_open, color: Color(0xFFFBF2E9), size: 22),
                  const SizedBox(width: 10),
                  Text(
                    'Log In',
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

  // ========== SIGN UP LINK ==========
  
  Widget _buildSignUpLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account? ",
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: const Color(0xFFA89CA3),
          ),
        ),
        GestureDetector(
          onTap: () => Get.toNamed('/signup'),
          child: Text(
            'Sign Up',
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
          const Icon(Icons.shield_outlined, size: 16, color: Color(0xFF6A1F3B)),
          const SizedBox(width: 8),
          Text(
            'Your data is secure and encrypted',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: const Color(0xFF6A1F3B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}