import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

import '../../../features/auth/pages/sign_in_page.dart';

import 'task_list_page.dart';

class AuthGatePage extends StatelessWidget {

  const AuthGatePage({super.key});

  @override
  Widget build(BuildContext context) {

    return StreamBuilder<User?>(

      stream: FirebaseAuth.instance.authStateChanges(),

      builder: (context, snapshot) {

        if (snapshot.connectionState == ConnectionState.waiting) {

          return const Scaffold(

            body: Center(

              child: CircularProgressIndicator(
                color: AppTheme.primaryPurple,
              ),
            ),
          );
        }

        final user = snapshot.data;

        if (user == null) {

          return const SignInPage();
        }

        return TaskListPage(

          key: ValueKey(user.uid),

          userId: user.uid,
        );
      },
    );
  }
}
