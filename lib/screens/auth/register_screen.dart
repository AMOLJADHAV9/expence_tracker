import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import '../../navigation/bottom_nav.dart';
import '../../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _acceptTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      if (!_acceptTerms) {
        ScaffoldMessenger.of(context).showSnackBar(
         const SnackBar(
           content: Text('Please accept the terms and conditions'),
           backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final error = await authProvider.signUp(
        _nameController.text.trim(),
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
                       image: AssetImage('lib/assets/exp4.jpg'),
                       fit: BoxFit.contain,
                     ),
                   ),
                 ),
               ),
               
            const SizedBox(height: 24),
               
               // Title
             const Text(
                 'Create Account',
                 style: TextStyle(
                   fontSize: 32,
                   fontWeight: FontWeight.bold,
                 color: AppColors.textPrimary,
                 ),
               ),
               
            const SizedBox(height: 8),
               
             const Text(
                 'Sign up to get started',
                 style: TextStyle(
                   fontSize: 15,
                 color: AppColors.textSecondary,
                 ),
               ),
               
            const SizedBox(height: 32),
               
               // Name field
               CustomTextField(
                hint: 'Full Name',
                icon: Icons.person_outline,
              controller: _nameController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
               
            const SizedBox(height: 20),
               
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
                    return 'Please enter a password';
                  }
                  if (value.length < 8) {
                    return 'Password must be at least 8 characters';
                  }
                  return null;
                },
              ),
               
            const SizedBox(height: 20),
               
               // Confirm Password field
               CustomTextField(
                hint: 'Confirm Password',
                icon: Icons.lock_outline,
                isPassword: true,
              controller: _confirmPasswordController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please confirm your password';
                  }
                  if (value != _passwordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
               
            const SizedBox(height: 20),
               
               // Terms and conditions checkbox
               Row(
                 children: [
                   Checkbox(
                     value: _acceptTerms,
                     onChanged: (value) {
                       setState(() {
                         _acceptTerms = value ?? false;
                       });
                     },
                    activeColor: AppColors.primary,
                   ),
                   Expanded(
                     child: GestureDetector(
                       onTap: () {
                         setState(() {
                           _acceptTerms = !_acceptTerms;
                         });
                       },
                       child: RichText(
                         text: const TextSpan(
                           text: 'I agree to the ',
                          style: TextStyle(color: AppColors.textSecondary),
                           children: [
                             TextSpan(
                               text: 'Terms & Conditions',
                              style: TextStyle(color: AppColors.primary),
                             ),
                           ],
                         ),
                       ),
                     ),
                   ),
                 ],
               ),
               
            const SizedBox(height: 30),
               
               // Register button
               CustomButton(
                text: 'Create Account',
                onPressed: _handleRegister,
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
               
               // Social register buttons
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
               
               // Login link
               Row(
                 mainAxisAlignment: MainAxisAlignment.center,
                 children: [
                const Text(
                     "Already have an account? ",
                     style: TextStyle(color: AppColors.textSecondary),
                   ),
                   TextButton(
                     onPressed: () {
                       Navigator.pop(context);
                     },
                     child: const Text(
                       'Sign In',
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
