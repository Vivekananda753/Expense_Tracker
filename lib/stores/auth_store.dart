import 'package:mobx/mobx.dart';
import '../models/models.dart';
import '../services/storage_service.dart';

part 'auth_store.g.dart';

/// MobX store for managing user authentication
/// Handles login, logout, and user session management
class AuthStore = _AuthStore with _$AuthStore;

abstract class _AuthStore with Store {
  final StorageService _storageService = StorageService();

  @observable
  User? currentUser;

  @observable
  bool isLoading = false;

  @observable
  bool isLoggedIn = false;

  @observable
  String? errorMessage;

  @observable
  String? successMessage;

  @computed
  String get userDisplayName {
    return currentUser?.name ?? 'Guest';
  }

  @computed
  String get userEmail {
    return currentUser?.email ?? '';
  }

  @action
  Future<bool> login(String email, String password, {bool rememberMe = false}) async {
    try {
      isLoading = true;
      errorMessage = null;
      successMessage = null;
      
      // Simple validation
      if (email.isEmpty || password.isEmpty) {
        errorMessage = 'Please enter both email and password';
        return false;
      }
      
      if (!_isValidEmail(email)) {
        errorMessage = 'Please enter a valid email address';
        return false;
      }
      
      if (password.length < 6) {
        errorMessage = 'Password must be at least 6 characters';
        return false;
      }
      
      // Validate user credentials using secure storage
      final user = await _storageService.validateUserCredentials(email, password);
      if (user == null) {
        errorMessage = 'Invalid email or password';
        return false;
      }
      
      // Update last login time
      final updatedUser = user.copyWith(lastLoginAt: DateTime.now());
      await _storageService.updateUser(updatedUser);
      
      // Set current user and session
      currentUser = updatedUser;
      isLoggedIn = true;
      await _storageService.setCurrentUser(updatedUser);
      
      // Handle remember me functionality
      if (rememberMe) {
        await _storageService.setRememberMe(true);
        await _storageService.storeUserCredentials(updatedUser.id, email, password);
      } else {
        await _storageService.setRememberMe(false);
      }
      
      successMessage = 'Login successful!';
      return true;
    } catch (e) {
      errorMessage = 'Login failed: ${e.toString()}';
      return false;
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<bool> signUp(String email, String password, String name, {bool rememberMe = false}) async {
    try {
      isLoading = true;
      errorMessage = null;
      successMessage = null;
      
      // Validation
      if (email.isEmpty || password.isEmpty || name.isEmpty) {
        errorMessage = 'Please fill in all fields';
        return false;
      }
      
      if (!_isValidEmail(email)) {
        errorMessage = 'Please enter a valid email address';
        return false;
      }
      
      if (password.length < 6) {
        errorMessage = 'Password must be at least 6 characters';
        return false;
      }
      
      if (name.length < 2) {
        errorMessage = 'Name must be at least 2 characters';
        return false;
      }
      
      // Check if user already exists
      final existingUser = await _storageService.getUserByEmail(email);
      if (existingUser != null && existingUser.id.isNotEmpty) {
        errorMessage = 'User with this email already exists';
        return false;
      }
      
      // Create new user
      final user = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        email: email,
        name: name,
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
      );
      
      // Save user with password to secure storage
      await _storageService.saveUserWithPassword(user, password);
      
      // Set current user and session
      currentUser = user;
      isLoggedIn = true;
      await _storageService.setCurrentUser(user);
      
      // Handle remember me functionality
      if (rememberMe) {
        await _storageService.setRememberMe(true);
        await _storageService.storeUserCredentials(user.id, email, password);
      } else {
        await _storageService.setRememberMe(false);
      }
      
      successMessage = 'Account created successfully!';
      return true;
    } catch (e) {
      errorMessage = 'Sign up failed: ${e.toString()}';
      return false;
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<void> logout() async {
    try {
      isLoading = true;
      errorMessage = null;
      successMessage = null;
      
      final userId = currentUser?.id;
      
      currentUser = null;
      isLoggedIn = false;
      
      // Clear session and secure data
      if (userId != null) {
        await _storageService.clearUserSession(userId);
      } else {
        await _storageService.clearSession();
      }
    } catch (e) {
      errorMessage = 'Logout failed: ${e.toString()}';
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<void> loadUserSession() async {
    try {
      isLoading = true;
      errorMessage = null;
      
      final user = await _storageService.getCurrentUser();
      if (user != null) {
        currentUser = user;
        isLoggedIn = true;
      }
    } catch (e) {
      errorMessage = 'Failed to load user session: ${e.toString()}';
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<void> updateProfile(String name) async {
    try {
      isLoading = true;
      errorMessage = null;
      successMessage = null;
      
      if (currentUser == null) {
        errorMessage = 'No user logged in';
        return;
      }
      
      if (name.isEmpty || name.length < 2) {
        errorMessage = 'Name must be at least 2 characters';
        return;
      }
      
      final updatedUser = currentUser!.copyWith(name: name);
      await _storageService.updateUser(updatedUser);
      
      currentUser = updatedUser;
      successMessage = 'Profile updated successfully!';
    } catch (e) {
      errorMessage = 'Failed to update profile: ${e.toString()}';
    } finally {
      isLoading = false;
    }
  }

  @action
  void clearMessages() {
    errorMessage = null;
    successMessage = null;
  }

  /// Validate email format
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  /// Check if user is authenticated
  bool get isAuthenticated => isLoggedIn && currentUser != null;

  /// Auto-login using stored credentials
  @action
  Future<bool> autoLogin() async {
    try {
      isLoading = true;
      errorMessage = null;
      
      final rememberMe = await _storageService.getRememberMe();
      if (!rememberMe) {
        return false;
      }
      
      final user = await _storageService.getCurrentUser();
      if (user == null) {
        return false;
      }
      
      final credentials = await _storageService.getStoredUserCredentials(user.id);
      if (credentials == null) {
        return false;
      }
      
      // Validate stored credentials
      final isValidUser = await _storageService.validateUserCredentials(
        credentials['email']!,
        credentials['password']!,
      );
      
      if (isValidUser != null) {
        currentUser = isValidUser;
        isLoggedIn = true;
        return true;
      }
      
      return false;
    } catch (e) {
      errorMessage = 'Auto-login failed: ${e.toString()}';
      return false;
    } finally {
      isLoading = false;
    }
  }

  /// Check if remember me is enabled
  Future<bool> isRememberMeEnabled() async {
    try {
      return await _storageService.getRememberMe();
    } catch (e) {
      return false;
    }
  }
}

