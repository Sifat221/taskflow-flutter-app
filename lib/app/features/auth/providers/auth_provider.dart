import 'package:flutter/foundation.dart';

import '../../../core/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {

  final AuthService authService;

  bool _isLoading = false;

  String? _errorMessage;

  AuthProvider({
    required this.authService,
  });


  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;


  Future<bool> signIn(String email, String password) async {

    _setLoading(true);

    _clearError();

    try {

      await authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      _setLoading(false);

      return true;

    } catch (e) {

      _setError(_formatError(e));

      _setLoading(false);

      return false;
    }
  }


  Future<bool> signInWithGoogle() async {

    _setLoading(true);

    _clearError();

    try {

      await authService.signInWithGoogle();

      _setLoading(false);

      return true;

    } catch (e) {

      _setError(_formatError(e));

      _setLoading(false);

      return false;
    }
  }


  Future<bool> signUp(String email, String password) async {

    _setLoading(true);

    _clearError();

    try {

      await authService.signUpWithEmailAndPassword(
        email: email,
        password: password,
      );

      _setLoading(false);

      return true;

    } catch (e) {

      _setError(_formatError(e));

      _setLoading(false);

      return false;
    }
  }


  Future<void> signOut() async {

    _setLoading(true);

    try {

      await authService.signOut();

    } catch (e) {

      _setError(_formatError(e));

    } finally {

      _setLoading(false);
    }
  }


  void clearError() {

    _clearError();
  }


  void _setLoading(bool value) {

    _isLoading = value;

    notifyListeners();
  }


  void _setError(String message) {

    _errorMessage = message;

    notifyListeners();
  }


  void _clearError() {

    _errorMessage = null;

    notifyListeners();
  }


  String _formatError(dynamic error) {

    final message = error.toString();

    return message.startsWith('Exception: ')
        ? message.substring('Exception: '.length)
        : message;
  }
}
