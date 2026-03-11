import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import '../../navigation/bottom_nav.dart';
import '../../providers/auth_provider.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final error = await authProvider.signIn(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );

      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: AppColors.error,
          ),
        );
      } else {
        // Navigate to dashboard on success
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const BottomNav()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    return Scaffold(
      body: SafeArea(
       child: SingleChildScrollView(
         padding: const EdgeInsets.all(24.0),
         child: Form(
           key: _formKey,
           child: Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
             const SizedBox(height: 40),
               
               // Back button
               // Back button
               IconButton(
                 icon: const Icon(Icons.arrow_back_ios_new),
                 onPressed: () => Navigator.pop(context),
                 padding: EdgeInsets.zero,
               constraints: const BoxConstraints(),
               ),
               
            const SizedBox(height: 24),
            
               // Banner Image
               Center(
                 child: Container(
                   height: 200,
                   width: 280,
                   decoration: BoxDecoration(
                     image: const DecorationImage(
                       image: AssetImage('lib/assets/exp3.png'),
                       fit: BoxFit.contain,
                     ),
                   ),
                 ),
               ),
               
            const SizedBox(height: 24),
               
               // Welcome text
             const Text(
                 'Welcome Back!',
                 style: TextStyle(
                   fontSize: 32,
                   fontWeight: FontWeight.bold,
                 color: AppColors.textPrimary,
                 ),
               ),
               
            const SizedBox(height: 8),
               
             const Text(
                 'Sign in to continue',
                 style: TextStyle(
                   fontSize: 15,
                 color: AppColors.textSecondary,
                 ),
               ),
               
            const SizedBox(height: 32),
               
               // Email field
               CustomTextField(
                hint: 'Email',
                icon: Icons.email_outlined,
              controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  if (!value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
               
            const SizedBox(height: 20),
               
               // Password field
               CustomTextField(
                hint: 'Password',
                icon: Icons.lock_outline,
                isPassword: true,
              controller: _passwordController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
               
            const SizedBox(height: 12),
               
               // Forgot password
               Align(
                alignment: Alignment.centerRight,
                 child: TextButton(
                   onPressed: () {
                     Navigator.push(
                       context,
                       MaterialPageRoute(
                         builder: (_) => const ForgotPasswordScreen(),
                       ),
                     );
                   },
                   child: const Text(
                     'Forgot Password?',
                     style: TextStyle(
                     color: AppColors.primary,
                       fontWeight: FontWeight.w600,
                     ),
                   ),
                 ),
               ),
               
            const SizedBox(height: 30),
               
               // Login button
               CustomButton(
                text: 'Sign In',
                onPressed: _handleLogin,
                isLoading: authProvider.isLoading,
              ),
               
            const SizedBox(height: 30),
               
               // Divider
               Row(
                 children: [
                 const Expanded(child: Divider()),
                   Padding(
                     padding: const EdgeInsets.symmetric(horizontal: 16),
                     child: Text(
                       'OR',
                       style: TextStyle(
                       color: AppColors.textLight,
                         fontWeight: FontWeight.w500,
                       ),
                     ),
                   ),
                 const Expanded(child: Divider()),
                 ],
               ),
               
            const SizedBox(height: 30),
               
               // Social login buttons
               Row(
                 mainAxisAlignment: MainAxisAlignment.center,
                 children: [
                   _buildSocialButton(
                     icon: Icons.g_mobiledata,
                   color: Colors.red,
                     label: 'Google',
                   ),
                const SizedBox(width: 16),
                   _buildSocialButton(
                     icon: Icons.facebook,
                   color: Colors.blue,
                     label: 'Facebook',
                   ),
                 ],
               ),
               
            const SizedBox(height: 40),
               
               // Register link
               Row(
                 mainAxisAlignment: MainAxisAlignment.center,
                 children: [
                 const Text(
                     "Don't have an account? ",
                     style: TextStyle(color: AppColors.textSecondary),
                   ),
                   TextButton(
                     onPressed: () {
                       Navigator.push(
                         context,
                         MaterialPageRoute(builder: (_) => const RegisterScreen()),
                       );
                     },
                     child: const Text(
                       'Sign Up',
                       style: TextStyle(
                       color: AppColors.primary,
                         fontWeight: FontWeight.bold,
                       ),
                     ),
                   ),
                 ],
               ),
             ],
           ),
         ),
       ),
      ),
    );
  }

  Widget _buildSocialButton({
    required IconData icon,
    required Color color,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
       const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
            color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
