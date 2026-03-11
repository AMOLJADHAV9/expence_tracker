import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/custom_button.dart';
import'login_screen.dart';
import'register_screen.dart';
import '../../navigation/bottom_nav.dart';
import '../../providers/auth_provider.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.8, curve: Curves.easeOutCubic),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 1.0, curve: Curves.elasticOut),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    // If user is already authenticated, navigate to dashboard
    if (authProvider.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const BottomNav()),
        );
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

   final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
           colors: [
              AppColors.background,
              AppColors.primary.withOpacity(0.05),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
               const Spacer(),

                // Animated Logo/Icon
               FadeTransition(
                 opacity: _scaleAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Container(
                     height: size.width * 0.4,
                      width: size.width * 0.4,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                           color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 80,
                       color: Colors.white,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: size.height * 0.05),

                // Title
               FadeTransition(
                 opacity: _fadeAnimation,
                  child: Transform.translate(
                    offset: Offset(0, _slideAnimation.value),
                    child: const Text(
                      'Expense Tracker',
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                       color: AppColors.textPrimary,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                ),

               const SizedBox(height: 12),

                // Subtitle
               FadeTransition(
                 opacity: _fadeAnimation,
                  child: Transform.translate(
                    offset: Offset(0, _slideAnimation.value),
                    child: const Text(
                      'Track your spending and manage\nyour money wisely',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                       color: AppColors.textSecondary,
                       height: 1.5,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: size.height * 0.08),

                // Login Button
               FadeTransition(
                 opacity: _fadeAnimation,
                  child: Transform.translate(
                    offset: Offset(0, _slideAnimation.value + 20),
                    child: CustomButton(
                      text: 'Get Started',
                      icon: Icons.arrow_forward,
                      onPressed: () {
                        Navigator.push(
                         context,
                          MaterialPageRoute(
                              builder: (_) => const LoginScreen()),
                        );
                      },
                    ),
                  ),
                ),

               const SizedBox(height: 16),

                // Create Account Button
               FadeTransition(
                 opacity: _fadeAnimation,
                  child: Transform.translate(
                    offset: Offset(0, _slideAnimation.value + 40),
                    child: CustomButton(
                      text: 'Create Account',
                      isOutlined: true,
                      onPressed: () {
                        Navigator.push(
                         context,
                          MaterialPageRoute(
                              builder: (_) => const RegisterScreen()),
                        );
                      },
                    ),
                  ),
                ),

               const Spacer(),

                // Version text
               FadeTransition(
                 opacity: _fadeAnimation,
                  child: const Text(
                    'Version 1.0.0',
                    style: TextStyle(
                     color: AppColors.textLight,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
