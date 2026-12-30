import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'services/firebase_auth_service.dart';
import 'services/local_storage_service.dart';

class AuthController extends GetxController {
  final FirebaseAuthService authService = FirebaseAuthService();

  final RxBool isLoading = false.obs;
  final Rxn<User> currentUser = Rxn<User>();

  @override
  void onInit() {
    super.onInit();
    currentUser.bindStream(authService.authStateChanges);
  }

  // REGISTER
  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String bloodGroup,
    required String city,
  }) async {
    try {
      isLoading.value = true;

      await authService.register(email, password);

      final user = authService.currentUser;

      if (user != null) {
        await user.updateDisplayName(name);

        await LocalStorageService.saveUserData(
          name: name,
          email: email,
          phone: phone,
          bloodGroup: bloodGroup,
          city: city,
        );

        await authService.sendVerificationEmail();
      }

      Get.snackbar(
        'Success',
        'Account created. Please verify your email.',
      );
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Registration Error', e.message ?? 'Registration failed');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // LOGIN
  Future<void> login({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;

      await authService.login(email, password);

      final verified = await authService.checkEmailVerification();

      if (verified) {
        Get.offAllNamed('/home');
      } else {
        await authService.logout();

        Get.snackbar(
          'Email Verification',
          'Please verify your email first.',
        );
      }
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Login Error', e.message ?? 'Login failed');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // FORGOT PASSWORD
  Future<void> forgotPassword(String email) async {
    try {
      isLoading.value = true;

      await authService.resetPassword(email);

      Get.snackbar(
        'Success',
        'Password reset link sent to your email.',
      );
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Error', e.message ?? 'Reset failed');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // LOGOUT
  Future<void> logout() async {
    try {
      await authService.logout();

      await LocalStorageService.clearUserData();

      Get.offAllNamed('/login');
    } catch (e) {
      Get.snackbar('Logout Error', e.toString());
    }
  }

  Future<Object?> registerUser({required String name, required String email, required String phone, required String password, required String bloodGroup}) async {}

  Future<Object?> loginUser({required String email, required String password}) async {}
}