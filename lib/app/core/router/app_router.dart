import 'package:go_router/go_router.dart';

import '../../features/auth/pages/sign_up_page.dart';

import '../../features/tasks/pages/add_edit_task_page.dart';

import '../../features/tasks/pages/auth_gate_page.dart';

import '../../features/tasks/pages/task_details_page.dart';

class AppRouter {

  static final GoRouter router = GoRouter(

    initialLocation: '/',

    routes: [


      GoRoute(
        path: '/',
        builder: (context, state) {
          return const AuthGatePage();
        },
      ),


      GoRoute(
        path: '/signup',
        builder: (context, state) {
          return const SignUpPage();
        },
      ),

      GoRoute(
        path: '/task/add',
        builder: (context, state) {
          return const AddEditTaskPage();
        },
      ),


      GoRoute(
        path: '/task/:id',
        builder: (context, state) {
          return TaskDetailsPage(
            taskId: state.pathParameters['id']!,
          );
        },
      ),

      GoRoute(
        path: '/task/:id/edit',
        builder: (context, state) {
          return AddEditTaskPage(
            taskId: state.pathParameters['id'],
          );
        },
      ),
    ],
  );
}
