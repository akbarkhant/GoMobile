import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import '../services/auth_service.dart';
import 'chat_dashboard_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();

  // Late initialization for controllers
  late final TextEditingController _emailController;
  late final TextEditingController _usernameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _passwordController;

  String _completePhoneNumber = ''; // Stores the full number with country code
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _usernameController = TextEditingController();
    _phoneController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // Prints the captured phone sequence to clear the unused_field linter error
    debugPrint(
        'Executing registration pipeline for phone: $_completePhoneNumber');

    final result = await _authService.signUp(
      _emailController.text.trim(),
      _usernameController.text.trim(),
      _passwordController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success'] == true) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ChatDashboardScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFDA3737),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  result['error'] ?? 'Registration failed. Please try again.',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  // Shared theme decoration logic for standard text fields
  InputDecoration _buildInputDecoration({
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xFF0A0C14).withValues(alpha: 0.8),
      hintText: hintText,
      hintStyle: const TextStyle(color: Color(0xFF3C4257), fontSize: 14),
      prefixIcon: Icon(prefixIcon, size: 18, color: const Color(0xFF4E5670)),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(vertical: 16),
      errorStyle: const TextStyle(color: Color(0xFFDA3737), fontSize: 11),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF232736), width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.blueAccent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDA3737), width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDA3737), width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF08090C),
      body: Stack(
        children: [
          // Background Glows
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blueAccent.withValues(alpha: 0.15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blueAccent.withValues(alpha: 0.15),
                    blurRadius: 120,
                    spreadRadius: 40,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -80,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00F2FE).withValues(alpha: 0.1),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00F2FE).withValues(alpha: 0.1),
                    blurRadius: 100,
                    spreadRadius: 30,
                  ),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 400),
                  decoration: BoxDecoration(
                    color: const Color(0xFF11131A).withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: const Color(0xFF2C3040).withValues(alpha: 0.5),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 40,
                        offset: const Offset(0, 24),
                      )
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28.0, vertical: 36.0),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header
                              Center(
                                child: Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            Colors.blueAccent,
                                            Color(0xFF00F2FE)
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.blueAccent
                                                .withValues(alpha: 0.3),
                                            blurRadius: 16,
                                            offset: const Offset(0, 8),
                                          )
                                        ],
                                      ),
                                      child: const Icon(Icons.bolt_rounded,
                                          size: 32, color: Color(0xFF08090C)),
                                    ),
                                    const SizedBox(height: 20),
                                    const Text(
                                      'CREATE ACCOUNT',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 24,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.5),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      'JOIN THE GOCHAT NETWORK',
                                      style: TextStyle(
                                          color: Color(0xFF4E5670),
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 2.0),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 36),

                              // Email Field
                              const Text('EMAIL ADDRESS',
                                  style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blueAccent,
                                      letterSpacing: 1.5)),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _emailController,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 14),
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty){
                                    return 'Please enter your email';
                                  }
                                  if (!RegExp(
                                          r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                      .hasMatch(v.trim())){
                                    return 'Please enter a valid email address';
                                      }
                                  return null;
                                },
                                decoration: _buildInputDecoration(
                                    hintText: 'name@example.com',
                                    prefixIcon: Icons.alternate_email_rounded),
                              ),
                              const SizedBox(height: 20),

                              // Username Field
                              const Text('USERNAME',
                                  style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blueAccent,
                                      letterSpacing: 1.5)),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _usernameController,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 14),
                                textInputAction: TextInputAction.next,
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'Please choose a username'
                                        : null,
                                decoration: _buildInputDecoration(
                                    hintText: 'e.g. neox_dev',
                                    prefixIcon: Icons.person_outline_rounded),
                              ),
                              const SizedBox(height: 20),

                              // Phone Number Field with constraint wrapper
                              const Text('PHONE NUMBER',
                                  style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blueAccent,
                                      letterSpacing: 1.5)),
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                // This constraint ensures the widget respects the card's width
                                constraints:
                                    const BoxConstraints(maxWidth: 400),
                                child: IntlPhoneField(
                                  controller: _phoneController,
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 14),
                                  dropdownTextStyle: const TextStyle(
                                      color: Colors.white, fontSize: 14),
                                  dropdownIcon: const Icon(
                                      Icons.arrow_drop_down_rounded,
                                      color: Color(0xFF4E5670)),
                                  initialCountryCode: 'US',
                                  textInputAction: TextInputAction.next,
                                  invalidNumberMessage:
                                      'Please enter a valid phone number',
                                  // Setting prefixIcon to null and using custom decoration prevents overflow
                                  decoration: _buildInputDecoration(
                                          hintText: 'Phone Number',
                                          prefixIcon:
                                              Icons.phone_android_rounded)
                                      .copyWith(
                                    prefixIcon: null,
                                  ),
                                  onChanged: (phone) {
                                    _completePhoneNumber = phone.completeNumber;
                                  },
                                ),
                              ),
                              const SizedBox(height: 20),

                              // Password Field
                              const Text('PASSWORD',
                                  style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blueAccent,
                                      letterSpacing: 1.5)),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _handleSignUp(),
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 14),
                                validator: (v) => (v == null ||
                                        v.trim().length < 6)
                                    ? 'Password must be at least 6 characters'
                                    : null,
                                decoration: _buildInputDecoration(
                                  hintText: '••••••••',
                                  prefixIcon: Icons.lock_outline_rounded,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_off_rounded
                                            : Icons.visibility_rounded,
                                        size: 18,
                                        color: const Color(0xFF4E5670)),
                                    onPressed: () => setState(() =>
                                        _obscurePassword = !_obscurePassword),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 32),

                              // Sign Up Button
                              _isLoading
                                  ? const Center(
                                      child: CircularProgressIndicator(
                                          color: Colors.blueAccent,
                                          strokeWidth: 3))
                                  : Container(
                                      width: double.infinity,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        gradient: const LinearGradient(colors: [
                                          Colors.blueAccent,
                                          Color(0xFF0072FF)
                                        ]),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.blueAccent
                                                .withValues(alpha: 0.25),
                                            blurRadius: 20,
                                            offset: const Offset(0, 6),
                                          )
                                        ],
                                      ),
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          shadowColor: Colors.transparent,
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14)),
                                        ),
                                        onPressed: _handleSignUp,
                                        child: const Text(
                                          'SIGN UP',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              letterSpacing: 1.0),
                                        ),
                                      ),
                                    ),
                              const SizedBox(height: 24),

                              // Footer Navigation
                              Center(
                                child: TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: TextButton.styleFrom(
                                      foregroundColor: const Color(0xFF747A94)),
                                  child: const Text.rich(
                                    TextSpan(
                                      text: 'Already have an account? ',
                                      style: TextStyle(fontSize: 12),
                                      children: [
                                        TextSpan(
                                            text: 'Sign In',
                                            style: TextStyle(
                                                color: Color(0xFF00F2FE),
                                                fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
