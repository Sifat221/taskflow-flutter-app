import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';

class SignInPage extends StatefulWidget {

  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {

  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();

  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  bool _isGoogleLoading = false;


  @override
  void dispose() {

    _emailController.dispose();

    _passwordController.dispose();

    super.dispose();
  }


  Future<void> _handleSignIn() async {

    if (!_formKey.currentState!.validate()) return;

    await context.read<AuthProvider>().signIn(
      _emailController.text,
      _passwordController.text,
    );
  }


  Future<void> _handleGoogleSignIn() async {

    setState(() {
      _isGoogleLoading = true;
    });

    await context.read<AuthProvider>().signInWithGoogle();

    if (mounted) {

      setState(() {
        _isGoogleLoading = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {

    final authProvider = context.watch<AuthProvider>();

    return Scaffold(

      backgroundColor: AppTheme.background,

      body: SafeArea(

        child: Center(

          child: SingleChildScrollView(

            padding: const EdgeInsets.symmetric(
              horizontal: 28,
              vertical: 24,
            ),

            child: ConstrainedBox(

              constraints: const BoxConstraints(
                maxWidth: 420,
              ),

              child: Form(

                key: _formKey,

                child: Column(

                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [

                    const SizedBox(height: 18),

                    const Icon(
                      Icons.task_alt_rounded,
                      size: 64,
                      color: AppTheme.primaryPurple,
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'TaskFlow',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Manage tasks & stay notified',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 34),


                    if (authProvider.errorMessage != null) ...[

                      Text(
                        authProvider.errorMessage!,
                        style: const TextStyle(
                          color: Colors.red,
                        ),
                      ),

                      const SizedBox(height: 16),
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
                          return 'Please enter your password';
                        }

                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 22),


                    ElevatedButton(

                      onPressed: authProvider.isLoading || _isGoogleLoading
                          ? null
                          : _handleSignIn,

                      child: authProvider.isLoading && !_isGoogleLoading

                          ? const SizedBox(
                        height: 21,
                        width: 21,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )

                          : const Text('Sign In'),
                    ),

                    const SizedBox(height: 18),


                    const Row(

                      children: [

                        Expanded(
                          child: Divider(),
                        ),

                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14),
                          child: Text(
                            'OR',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ),

                        Expanded(
                          child: Divider(),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),


                    OutlinedButton.icon(

                      onPressed: authProvider.isLoading || _isGoogleLoading
                          ? null
                          : _handleGoogleSignIn,

                      icon: _isGoogleLoading

                          ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )

                          : const Icon(
                        Icons.g_mobiledata,
                        size: 28,
                      ),

                      label: const Text('Continue with Google'),

                      style: OutlinedButton.styleFrom(

                        foregroundColor: AppTheme.textPrimary,

                        minimumSize: const Size.fromHeight(48),

                        side: const BorderSide(
                          color: AppTheme.dividerColor,
                        ),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),


                    Row(

                      mainAxisAlignment: MainAxisAlignment.center,

                      children: [

                        const Text(
                          "Don't have an account? ",
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                          ),
                        ),

                        GestureDetector(

                          onTap: () {

                            authProvider.clearError();

                            context.push('/signup');
                          },

                          child: const Text(
                            'Sign Up',
                            style: TextStyle(
                              color: AppTheme.primaryPurple,
                              fontWeight: FontWeight.w600,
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
        ),
      ),
    );
  }
}
