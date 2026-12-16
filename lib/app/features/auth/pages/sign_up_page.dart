import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';

class SignUpPage extends StatefulWidget {

  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {

  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();

  final _passwordController = TextEditingController();

  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;

  bool _obscureConfirmPassword = true;


  @override
  void dispose() {

    _emailController.dispose();

    _passwordController.dispose();

    _confirmPasswordController.dispose();

    super.dispose();
  }


  Future<void> _handleSignUp() async {

    if (!_formKey.currentState!.validate()) return;

    final success = await context.read<AuthProvider>().signUp(
      _emailController.text,
      _passwordController.text,
    );

    if (success && mounted) {

      context.pop();
    }
  }


  @override
  Widget build(BuildContext context) {

    final authProvider = context.watch<AuthProvider>();

    return Scaffold(

      backgroundColor: AppTheme.background,

      appBar: AppBar(
        title: const Text('Sign Up'),
      ),

      body: SafeArea(

        child: Center(

          child: SingleChildScrollView(

            padding: const EdgeInsets.all(24),

            child: ConstrainedBox(

              constraints: const BoxConstraints(
                maxWidth: 420,
              ),

              child: Form(

                key: _formKey,

                child: Column(

                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [

                    const Icon(
                      Icons.task_alt_rounded,
                      size: 58,
                      color: AppTheme.primaryPurple,
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Create Account',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Sign up to manage your tasks with TaskFlow',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 28),


                    if (authProvider.errorMessage != null) ...[

                      Text(
                        authProvider.errorMessage!,
                        style: const TextStyle(
                          color: Colors.red,
                        ),
                      ),

                      const SizedBox(height: 12),
                    ],


                    TextFormField(

                      controller: _emailController,

                      keyboardType: TextInputType.emailAddress,

                      decoration: const InputDecoration(
                        hintText: 'Email Address',
                        prefixIcon: Icon(Icons.mail_outline),
                      ),

                      validator: (value) {

                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your email';
                        }

                        if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                            .hasMatch(value.trim())) {
                          return 'Enter a valid email address';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 14),


                    TextFormField(

                      controller: _passwordController,

                      obscureText: _obscurePassword,

                      decoration: InputDecoration(

                        hintText: 'Password',

                        prefixIcon: const Icon(Icons.lock_outline),

                        suffixIcon: IconButton(

                          onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                          ),

                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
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

                    const SizedBox(height: 14),


                    TextFormField(

                      controller: _confirmPasswordController,

                      obscureText: _obscureConfirmPassword,

                      decoration: InputDecoration(

                        hintText: 'Confirm Password',

                        prefixIcon: const Icon(Icons.lock_outline),

                        suffixIcon: IconButton(

                          onPressed: () => setState(
                                () => _obscureConfirmPassword =
                            !_obscureConfirmPassword,
                          ),

                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ),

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

                    const SizedBox(height: 24),

                    ElevatedButton(

                      onPressed: authProvider.isLoading
                          ? null
                          : _handleSignUp,

                      child: authProvider.isLoading

                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )

                          : const Text('Create Account'),
                    ),

                    const SizedBox(height: 18),


                    TextButton(

                      onPressed: () => context.pop(),

                      child: const Text(
                        'Already have an account? Sign In',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
