import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/core/router/app_router.dart';
import 'app/core/services/auth_service.dart';
import 'app/core/notifications/notification_service.dart';
import 'app/core/theme/app_theme.dart';

import 'app/features/auth/providers/auth_provider.dart';
import 'app/features/tasks/data/task_repository.dart';
import 'app/features/tasks/providers/task_provider.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService.instance.handleInitialNotification();
    });
  }

  @override
  Widget build(BuildContext context) {

    return MultiProvider(
      providers: [

        // Firebase Firestore
        Provider<FirebaseFirestore>(
          create: (_) => FirebaseFirestore.instance,
        ),

        // Authentication Service
        Provider<AuthService>(
          create: (_) => AuthService(),
        ),

        // Task Repository
        ProxyProvider<FirebaseFirestore, TaskRepository>(
          update: (_, firestore, _) {
            return TaskRepository(firestore: firestore);
          },
        ),

        // Authentication Provider
        ChangeNotifierProxyProvider<AuthService, AuthProvider>(
          create: (context) {
            return AuthProvider(
              authService: context.read<AuthService>(),
            );
          },
          update: (_, authService, previous) {
            return previous ??
                AuthProvider(authService: authService);
          },
        ),

        // Task Provider
        ChangeNotifierProxyProvider<TaskRepository, TaskProvider>(
          create: (context) {
            return TaskProvider(
              repository: context.read<TaskRepository>(),
            );
          },
          update: (_, repository, previous) {
            return previous ??
                TaskProvider(repository: repository);
          },
        ),
      ],

      child: MaterialApp.router(
        title: 'TaskFlow',

        debugShowCheckedModeBanner: false,

        theme: AppTheme.lightTheme,

        routerConfig: AppRouter.router,
      ),
    );
  }
}
