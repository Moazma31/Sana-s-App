import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import 'firebase_options.dart';

// ================= THEME COLORS =================

const Color red = Color(0xFFE32645);
const Color darkRed = Color(0xFF801B2C);
const Color bg = Color(0xFF100B0D);
const Color cardBg = Color(0xFF211518);

// ================= FIREBASE =================

final FirebaseAuth auth = FirebaseAuth.instance;
final FirebaseFirestore db = FirebaseFirestore.instance;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const LifeLinkApp());
}

// ================= APP =================

class LifeLinkApp extends StatelessWidget {
  const LifeLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LifeLink',

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,

        colorScheme: const ColorScheme.dark(
          primary: red,
          secondary: Color(0xFFFF536B),
          surface: cardBg,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: darkRed,
          foregroundColor: Colors.white,
          elevation: 0,
        ),

        cardTheme: const CardThemeData(
          color: cardBg,
          elevation: 3,
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: cardBg,
          labelStyle: const TextStyle(color: Colors.white70),
          prefixIconColor: red,

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: darkRed),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: red, width: 2),
          ),
        ),

        bottomNavigationBarTheme:
        const BottomNavigationBarThemeData(
          backgroundColor: cardBg,
          selectedItemColor: red,
          unselectedItemColor: Colors.white54,
        ),
      ),

      home: const SplashScreen(),
    );
  }
}

// ================= AUTH SERVICE =================

class AuthService {
  Future<void> signup({
    required String name,
    required String email,
    required String phone,
    required String city,
    required String bloodGroup,
    required String password,
  }) async {
    final result = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = result.user!;

    await user.updateDisplayName(name.trim());

    await db.collection('donors').doc(user.uid).set({
      'userId': user.uid,
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'phone': phone.trim(),
      'city': city.trim(),
      'cityLower': city.trim().toLowerCase(),
      'bloodGroup': bloodGroup,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await user.sendEmailVerification();
  }

  Future<bool> login(String email, String password) async {
    final result = await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await result.user!.reload();

    return auth.currentUser?.emailVerified ?? false;
  }

  Future<void> resendVerification() async {
    final user = auth.currentUser;

    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  Future<bool> checkVerification() async {
    await auth.currentUser?.reload();
    return auth.currentUser?.emailVerified ?? false;
  }

  Future<void> forgotPassword(String email) async {
    await auth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }

  Future<void> logout() async {
    await auth.signOut();
  }
}

final AuthService authService = AuthService();

// ================= HELPERS =================

void showMessage(String text) {
  Get.snackbar(
    'LifeLink',
    text,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: cardBg,
    colorText: Colors.white,
    margin: const EdgeInsets.all(12),
  );
}

Widget titleText(String title) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Text(
      title,
      style: const TextStyle(
        fontSize: 23,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    ),
  );
}

Widget inputField(
    TextEditingController controller,
    String label, {
      bool password = false,
      TextInputType keyboard = TextInputType.text,
    }) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 13),
    child: TextField(
      controller: controller,
      obscureText: password,
      keyboardType: keyboard,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.edit, color: red),
        filled: true,
        fillColor: cardBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  );
}

Widget actionButton(String text, VoidCallback onPressed) {
  return SizedBox(
    width: double.infinity,
    height: 48,
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: red,
        foregroundColor: Colors.white,
      ),
      child: Text(text),
    ),
  );
}

// ================= SPLASH =================

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    startApp();
  }

  Future<void> startApp() async {
    await Future.delayed(const Duration(seconds: 3));

    final user = auth.currentUser;

    if (user != null) {
      await user.reload();

      if (auth.currentUser?.emailVerified == true) {
        Get.offAll(() => const HomeScreen());
        return;
      }

      Get.offAll(() => const VerificationScreen());
      return;
    }

    Get.offAll(() => const LoginScreen());
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: darkRed,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.water_drop, size: 90, color: Colors.white),
            SizedBox(height: 15),
            Text(
              'LifeLink',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Donate Blood, Save Lives',
              style: TextStyle(color: Colors.white),
            ),
            SizedBox(height: 25),
            CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}

// ================= LOGIN =================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool loading = false;

  Future<void> loginUser() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      showMessage('Enter email and password');
      return;
    }

    setState(() => loading = true);

    try {
      final verified = await authService.login(
        email.text,
        password.text,
      );

      if (verified) {
        Get.offAll(() => const HomeScreen());
      } else {
        Get.offAll(() => const VerificationScreen());
        showMessage('Please verify your email first');
      }
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? 'Login failed');
    } catch (e) {
      showMessage('Login failed: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            const SizedBox(height: 35),
            const Icon(Icons.water_drop, size: 75, color: red),
            const Center(
              child: Text(
                'LifeLink',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            titleText('Login'),
            inputField(
              email,
              'Email',
              keyboard: TextInputType.emailAddress,
            ),
            inputField(password, 'Password', password: true),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Get.to(() => const ForgotPasswordScreen());
                },
                child: const Text('Forgot Password?'),
              ),
            ),
            actionButton(
              loading ? 'Please wait...' : 'Login',
              loading ? () {} : loginUser,
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                Get.to(() => const SignupScreen());
              },
              child: const Text("Don't have an account? Sign Up"),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= SIGNUP =================

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final city = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();

  String bloodGroup = 'A+';
  bool loading = false;

  final groups = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];

  Future<void> register() async {
    if (name.text.trim().isEmpty ||
        email.text.trim().isEmpty ||
        phone.text.trim().isEmpty ||
        city.text.trim().isEmpty ||
        password.text.isEmpty ||
        confirmPassword.text.isEmpty) {
      showMessage('Please fill all fields');
      return;
    }

    if (password.text.length < 6) {
      showMessage('Password must be at least 6 characters');
      return;
    }

    if (password.text != confirmPassword.text) {
      showMessage('Passwords do not match');
      return;
    }

    setState(() => loading = true);

    try {
      await authService.signup(
        name: name.text,
        email: email.text,
        phone: phone.text,
        city: city.text,
        bloodGroup: bloodGroup,
        password: password.text,
      );

      Get.offAll(() => const VerificationScreen());
      showMessage('Verification link sent to your email');
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? 'Signup failed');
    } catch (e) {
      showMessage('Signup failed: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          titleText('Donor Registration'),
          inputField(name, 'Full Name'),
          inputField(
            email,
            'Email',
            keyboard: TextInputType.emailAddress,
          ),
          inputField(
            phone,
            'Phone Number',
            keyboard: TextInputType.phone,
          ),
          inputField(city, 'City'),
          DropdownButtonFormField<String>(
            value: bloodGroup,
            decoration: const InputDecoration(
              labelText: 'Blood Group',
            ),
            items: groups.map((g) {
              return DropdownMenuItem(value: g, child: Text(g));
            }).toList(),
            onChanged: (v) {
              if (v != null) setState(() => bloodGroup = v);
            },
          ),
          const SizedBox(height: 14),
          inputField(password, 'Password', password: true),
          inputField(
            confirmPassword,
            'Confirm Password',
            password: true,
          ),
          actionButton(
            loading ? 'Creating Account...' : 'Sign Up',
            loading ? () {} : register,
          ),
        ],
      ),
    );
  }
}

// ================= EMAIL VERIFICATION =================

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  bool loading = false;

  Future<void> checkEmail() async {
    setState(() => loading = true);

    try {
      final verified = await authService.checkVerification();

      if (verified) {
        Get.offAll(() => const HomeScreen());
      } else {
        showMessage('Email is not verified yet');
      }
    } catch (e) {
      showMessage('Could not check email verification');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> resendEmail() async {
    try {
      await authService.resendVerification();
      showMessage('Verification email sent');
    } catch (e) {
      showMessage('Could not resend email');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Email Verification')),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.mark_email_read,
              size: 75,
              color: red,
            ),
            titleText('Verify Your Email'),
            const Text(
              'Open the verification link sent to your email. '
                  'Then return here and check your status.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            actionButton(
              loading ? 'Checking...' : 'I Have Verified',
              loading ? () {} : checkEmail,
            ),
            TextButton(
              onPressed: resendEmail,
              child: const Text('Resend Verification Email'),
            ),
            TextButton(
              onPressed: () async {
                await auth.signOut();
                Get.offAll(() => const LoginScreen());
              },
              child: const Text('Back to Login'),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= FORGOT PASSWORD =================

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends State<ForgotPasswordScreen> {
  final email = TextEditingController();
  bool loading = false;

  Future<void> sendResetLink() async {
    if (email.text.trim().isEmpty) {
      showMessage('Enter your email');
      return;
    }

    setState(() => loading = true);

    try {
      await authService.forgotPassword(email.text);
      showMessage('Password reset link sent. Check your email.');
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? 'Could not send reset link');
    } catch (e) {
      showMessage('Something went wrong');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot Password')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            titleText('Reset Password'),
            const Text(
              'Enter your registered email to receive a password reset link.',
            ),
            const SizedBox(height: 18),
            inputField(
              email,
              'Email',
              keyboard: TextInputType.emailAddress,
            ),
            actionButton(
              loading ? 'Sending...' : 'Send Reset Link',
              loading ? () {} : sendResetLink,
            ),
          ],
        ),
      ),
    );
  }
}

// ================= HOME SCREEN =================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  final List<Widget> screens = const [
    RequestScreen(),
    MyRequestsScreen(),
    SearchDonorsScreen(),
    NotificationsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LifeLink'),
        actions: [
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            tooltip: 'Admin Panel',
            onPressed: () {
              Get.to(() => const AdminScreen());
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            color: cardBg,
            child: Text(
              'Welcome, ${auth.currentUser?.displayName ?? auth.currentUser?.email ?? 'User'}!\nDonate Blood, Save Lives',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          Expanded(child: screens[selectedIndex]),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: cardBg,
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: red,
        unselectedItemColor: Colors.white54,
        onTap: (value) {
          setState(() => selectedIndex = value);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            label: 'Request',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'My Requests',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search Donors',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'My Profile',
          ),
        ],
      ),
    );
  }
}

// ================= SEARCH DONORS =================

class SearchDonorsScreen extends StatefulWidget {
  const SearchDonorsScreen({super.key});

  @override
  State<SearchDonorsScreen> createState() =>
      _SearchDonorsScreenState();
}

class _SearchDonorsScreenState extends State<SearchDonorsScreen> {
  String selectedGroup = 'All';
  final city = TextEditingController();

  bool loading = false;
  List<Map<String, dynamic>> donors = [];

  final groups = [
    'All', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];

  Future<void> searchDonors() async {
    setState(() => loading = true);

    try {
      final snapshot = await db.collection('donors').get();

      final cityText = city.text.trim().toLowerCase();

      donors = snapshot.docs
          .map((doc) => doc.data())
          .where((donor) {
        final donorGroup =
        (donor['bloodGroup'] ?? '').toString().toUpperCase();

        final donorCity =
        (donor['city'] ?? '').toString().toLowerCase();

        final groupMatches =
            selectedGroup == 'All' || donorGroup == selectedGroup;

        final cityMatches =
            cityText.isEmpty || donorCity.contains(cityText);

        return groupMatches && cityMatches;
      }).toList();
    } catch (e) {
      showMessage('Donor search failed: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        titleText('Search Blood Donors'),
        DropdownButtonFormField<String>(
          value: selectedGroup,
          decoration: const InputDecoration(
            labelText: 'Select Blood Group',
          ),
          items: groups.map((g) {
            return DropdownMenuItem(value: g, child: Text(g));
          }).toList(),
          onChanged: (v) {
            if (v != null) setState(() => selectedGroup = v);
          },
        ),
        const SizedBox(height: 12),
        inputField(city, 'Enter City'),
        actionButton('Search Donors', searchDonors),
        const SizedBox(height: 15),
        if (loading)
          const Center(child: CircularProgressIndicator()),
        if (!loading && donors.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('No donors found. Try another search.'),
            ),
          ),
        ...donors.map((donor) {
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: red,
                child: Text(
                  donor['bloodGroup']?.toString() ?? '?',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              title: Text(donor['name']?.toString() ?? 'Donor'),
              subtitle: Text(
                'City: ${donor['city'] ?? 'N/A'}\n'
                    'Phone: ${donor['phone'] ?? 'N/A'}\n'
                    'Email: ${donor['email'] ?? 'N/A'}',
              ),
              isThreeLine: true,
            ),
          );
        }),
      ],
    );
  }
}

// ================= PROFILE SCREEN =================

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;

    if (user == null) {
      return const Center(
        child: Text(
          'Please login first',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: db.collection('donors').doc(user.uid).get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: red),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Profile error: ${snapshot.error}',
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          );
        }

        final data = snapshot.data?.data() ?? <String, dynamic>{};

        final String name =
        (data['name'] ?? user.displayName ?? 'N/A').toString();

        final String email =
        (data['email'] ?? user.email ?? 'N/A').toString();

        final String phone =
        (data['phone'] ?? 'N/A').toString();

        final String city =
        (data['city'] ?? 'N/A').toString();

        final String bloodGroup =
        (data['bloodGroup'] ?? 'N/A').toString();

        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            titleText('My Profile'),
            const SizedBox(height: 20),
            const Center(
              child: CircleAvatar(
                radius: 48,
                backgroundColor: darkRed,
                child: Icon(
                  Icons.person,
                  size: 55,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 25),
            profileItem(Icons.person_outline, 'Name', name),
            profileItem(Icons.email_outlined, 'Email', email),
            profileItem(Icons.phone_outlined, 'Phone', phone),
            profileItem(Icons.location_city, 'City', city),
            profileItem(Icons.bloodtype, 'Blood Group', bloodGroup),
            const SizedBox(height: 25),
            actionButton(
              'Logout',
                  () async {
                await authService.logout();
                Get.offAll(() => const LoginScreen());
              },
            ),
          ],
        );
      },
    );
  }

  Widget profileItem(
      IconData icon,
      String label,
      String value,
      ) {
    return Card(
      color: cardBg,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: darkRed.withValues(alpha: 0.6),
        ),
      ),
      child: ListTile(
        leading: Icon(icon, color: red, size: 25),
        title: Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// ================= BLOOD REQUEST =================

// ================= BLOOD REQUEST =================

class RequestScreen extends StatefulWidget {
  const RequestScreen({super.key});

  @override
  State<RequestScreen> createState() => _RequestScreenState();
}

class _RequestScreenState extends State<RequestScreen> {
  final patient = TextEditingController();
  final units = TextEditingController();
  final hospital = TextEditingController();
  final city = TextEditingController();
  final phone = TextEditingController();
  final details = TextEditingController();

  String group = 'A+';
  String urgency = 'Normal';
  bool loading = false;

  final groups = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];

  Future<void> submitRequest() async {
    final user = auth.currentUser;

    if (user == null) {
      showMessage('Please login first');
      return;
    }

    if (patient.text.trim().isEmpty ||
        units.text.trim().isEmpty ||
        hospital.text.trim().isEmpty ||
        city.text.trim().isEmpty ||
        phone.text.trim().isEmpty) {
      showMessage('Please fill all required fields');
      return;
    }

    final unitCount = int.tryParse(units.text.trim());

    if (unitCount == null || unitCount < 1) {
      showMessage('Enter valid units');
      return;
    }

    setState(() => loading = true);

    try {
      // Save request
      final request = await db.collection('requests').add({
        'userId': user.uid,
        'patient': patient.text.trim(),
        'bloodGroup': group,
        'units': unitCount,
        'hospital': hospital.text.trim(),
        'city': city.text.trim(),
        'phone': phone.text.trim(),
        'urgency': urgency,
        'details': details.text.trim(),
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Notify request owner
      try {
        await db.collection('notifications').add({
          'userId': user.uid,
          'title': 'Blood Request Submitted',
          'message': 'Your blood request has been submitted successfully.',
          'type': 'request_submitted',
          'requestId': request.id,
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        debugPrint('Notification error: $e');
      }

      // Emergency Priority Alerts
      // Emergency Priority Alerts
      if (urgency == 'Emergency') {
        try {
          final donorSnapshot = await db.collection('donors')
              .where('bloodGroup', isEqualTo: group)
              .get();

          final cityText = city.text.trim().toLowerCase();

          // Store matching donor IDs
          final List<String> matchedDonorIds = [];

          for (final donor in donorSnapshot.docs) {
            final donorCity =
            (donor.data()['city'] ?? '').toString().trim().toLowerCase();

            if (donor.id != user.uid && donorCity == cityText) {
              matchedDonorIds.add(donor.id);

              await db.collection('notifications').add({
                'userId': donor.id,
                'title': 'Emergency Blood Request',
                'message':
                'An emergency $group blood request is available in $cityText. Please check the request.',
                'type': 'emergency_request',
                'requestId': request.id,
                'isRead': false,
                'createdAt': FieldValue.serverTimestamp(),
              });
            }
          }

          // Save matched donors in request
          await request.update({
            'matchedDonorIds': matchedDonorIds,
          });

        } catch (e) {
          debugPrint('Emergency alert error: $e');
          showMessage('Request saved, but donor alerts could not be sent.');
        }
      }

      patient.clear();
      units.clear();
      hospital.clear();
      city.clear();
      phone.clear();
      details.clear();

      showMessage(
        urgency == 'Emergency'
            ? 'Emergency request submitted. Matching donors alerted.'
            : 'Blood request submitted successfully',
      );
    } catch (e) {
      showMessage('Request failed: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        titleText('Blood Request Form'),
        inputField(patient, 'Patient Name'),
        DropdownButtonFormField<String>(
          value: group,
          decoration: const InputDecoration(labelText: 'Blood Group'),
          items: groups.map((g) {
            return DropdownMenuItem(value: g, child: Text(g));
          }).toList(),
          onChanged: (v) {
            if (v != null) setState(() => group = v);
          },
        ),
        const SizedBox(height: 12),
        inputField(
          units,
          'Units Required',
          keyboard: TextInputType.number,
        ),
        inputField(hospital, 'Hospital'),
        inputField(city, 'City'),
        inputField(
          phone,
          'Contact Number',
          keyboard: TextInputType.phone,
        ),
        inputField(details, 'Additional Details'),
        DropdownButtonFormField<String>(
          value: urgency,
          decoration: const InputDecoration(labelText: 'Urgency'),
          items: ['Normal', 'Urgent', 'Emergency'].map((v) {
            return DropdownMenuItem(value: v, child: Text(v));
          }).toList(),
          onChanged: (v) {
            if (v != null) setState(() => urgency = v);
          },
        ),
        const SizedBox(height: 16),
        actionButton(
          loading ? 'Submitting...' : 'Submit Request',
          loading ? () {} : submitRequest,
        ),
      ],
    );
  }
}

// ================= MY REQUESTS =================


class MyRequestsScreen extends StatelessWidget {
  const MyRequestsScreen({super.key});

  String formatTime(dynamic value) {
    if (value == null) return 'Pending';

    try {
      final date = value.toDate();
      return date.toString().substring(0, 16);
    } catch (e) {
      return 'Pending';
    }
  }

  Widget trackingStep(String title, bool completed, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            completed ? Icons.check_circle : Icons.radio_button_unchecked,
            color: completed ? Colors.green : Colors.grey,
            size: 27,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: completed ? Colors.green : Colors.grey,
                  ),
                ),
                Text(time, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;

    if (user == null) {
      return const Center(child: Text('Please login'));
    }

    final ownerStream = db.collection('requests')
        .where('userId', isEqualTo: user.uid)
        .snapshots();

    final donorStream = db.collection('requests')
        .where('matchedDonorIds', arrayContains: user.uid)
        .snapshots();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: ownerStream,
      builder: (context, ownerSnapshot) {
        if (ownerSnapshot.hasError) {
          return Center(child: Text('Error: ${ownerSnapshot.error}'));
        }

        if (!ownerSnapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: donorStream,
          builder: (context, donorSnapshot) {
            if (donorSnapshot.hasError) {
              return Center(child: Text('Error: ${donorSnapshot.error}'));
            }

            if (!donorSnapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final Map<String,
                QueryDocumentSnapshot<Map<String, dynamic>>> allRequests = {};

            for (final doc in ownerSnapshot.data!.docs) {
              allRequests[doc.id] = doc;
            }

            for (final doc in donorSnapshot.data!.docs) {
              allRequests[doc.id] = doc;
            }

            final docs = allRequests.values.toList();

            if (docs.isEmpty) {
              return const Center(child: Text('No requests yet'));
            }

            return ListView(
              padding: const EdgeInsets.all(12),
              children: [
                titleText('My Requests'),

                ...docs.map((doc) {
                  final data = doc.data();

                  final status = (data['status'] ?? 'Pending')
                      .toString().toLowerCase();

                  final stage = (data['trackingStage'] ?? '')
                      .toString().toLowerCase();

                  final submitted = data['createdAt'];

                  final hospitalDone =
                      data['hospitalVerified'] == true ||
                          [
                            'hospital verification',
                            'authenticity check',
                            'donor matched',
                            'completed',
                          ].contains(stage) ||
                          [
                            'approved',
                            'verified',
                            'donor matched',
                            'completed',
                          ].contains(status);

                  final authenticityDone =
                      data['authenticityVerified'] == true ||
                          [
                            'authenticity check',
                            'donor matched',
                            'completed',
                          ].contains(stage) ||
                          [
                            'authenticity checked',
                            'donor matched',
                            'completed',
                          ].contains(status);

                  final donorDone =
                      data['donorMatchedAt'] != null ||
                          [
                            'donor matched',
                            'completed',
                          ].contains(stage) ||
                          [
                            'donor matched',
                            'completed',
                          ].contains(status);

                  final completed =
                      stage == 'completed' ||
                          status == 'completed' ||
                          data['completedAt'] != null;

                  final isMatchedDonor = data['userId'] != user.uid;

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isMatchedDonor)
                            const Text(
                              'MATCHED DONOR REQUEST',
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                          Text(
                            data['patient'] ?? 'Patient',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text('Blood Group: ${data['bloodGroup'] ?? ''}'),
                          Text('Hospital: ${data['hospital'] ?? ''}'),
                          Text('City: ${data['city'] ?? ''}'),
                          Text('Units: ${data['units'] ?? ''}'),

                          const Divider(height: 25),

                          const Text(
                            'REQUEST TRACKING',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: red,
                            ),
                          ),

                          const SizedBox(height: 12),

                          trackingStep(
                            'Request Submitted',
                            true,
                            formatTime(submitted),
                          ),

                          trackingStep(
                            'Hospital Verification',
                            hospitalDone,
                            hospitalDone
                                ? formatTime(data['hospitalVerifiedAt'])
                                : 'Waiting for verification',
                          ),

                          trackingStep(
                            'Authenticity Check',
                            authenticityDone,
                            authenticityDone
                                ? formatTime(data['authenticityVerifiedAt'])
                                : 'Waiting for authenticity check',
                          ),

                          trackingStep(
                            'Donor Matched',
                            donorDone,
                            donorDone
                                ? formatTime(data['donorMatchedAt'])
                                : 'Waiting for donor matching',
                          ),

                          trackingStep(
                            'Request Completed',
                            completed,
                            completed
                                ? formatTime(data['completedAt'])
                                : 'Not completed yet',
                          ),

                          const Divider(height: 25),

                          Text(
                            'Current Status: ${data['status'] ?? 'Pending'}',
                            style: const TextStyle(
                              color: red,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            );
          },
        );
      },
    );
  }
}



// ================= NOTIFICATIONS =================

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;

    if (user == null) {
      return const Center(child: Text('Please login'));
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db.collection('notifications')
          .where('userId', isEqualTo: user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final docs = snapshot.data?.docs ?? [];

        if (docs.isEmpty) {
          return const Center(child: Text('No notifications yet'));
        }

        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            titleText('Notifications'),
            ...docs.map((doc) {
              final data = doc.data();

              return Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.notifications_active,
                    color: red,
                  ),
                  title: Text(data['title'] ?? 'Notification'),
                  subtitle: Text(data['message'] ?? ''),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      await doc.reference.delete();
                    },
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

// ================= ADMIN =================

// ================= ADMIN =================

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  // ================= ADMIN CHECK =================

  Future<bool> checkAdmin() async {
    final user = auth.currentUser;
    if (user == null) return false;

    final token = await user.getIdTokenResult(true);
    return token.claims?['admin'] == true;
  }

  // ================= DONOR MATCHING =================

  Future<List<String>> findMatchingDonors(
      Map<String, dynamic> data,
      ) async {
    final ownerId = (data['userId'] ?? '').toString();

    final group = (data['bloodGroup'] ?? '')
        .toString()
        .trim()
        .toUpperCase();

    final city = (data['city'] ?? '')
        .toString()
        .trim()
        .toLowerCase();

    final snapshot = await db
        .collection('donors')
        .where('bloodGroup', isEqualTo: group)
        .get();

    final List<String> donorIds = [];

    for (final donor in snapshot.docs) {
      final donorData = donor.data();

      final donorCity = (donorData['city'] ?? '')
          .toString()
          .trim()
          .toLowerCase();

      final cooldownValue = donorData['cooldownUntil'];

      bool onCooldown = false;

      if (cooldownValue is Timestamp) {
        onCooldown =
            cooldownValue.toDate().isAfter(DateTime.now());
      }

      if (donor.id != ownerId &&
          donorCity == city &&
          !onCooldown) {
        donorIds.add(donor.id);
      }
    }

    return donorIds;
  }

  // ================= HOSPITAL VERIFICATION =================

  Future<void> verifyHospital(
      DocumentReference<Map<String, dynamic>> requestRef,
      ) async {
    await requestRef.update({
      'hospitalVerified': true,
      'hospitalVerificationStatus': 'Verified',
      'hospitalVerifiedAt': FieldValue.serverTimestamp(),
      'hospitalRejectionReason': '',
    });
  }

  Future<void> rejectHospital(
      DocumentReference<Map<String, dynamic>> requestRef,
      String reason,
      ) async {
    await requestRef.update({
      'hospitalVerified': false,
      'hospitalVerificationStatus': 'Rejected',
      'hospitalRejectionReason': reason,
      'hospitalRejectedAt': FieldValue.serverTimestamp(),
    });
  }

  // ================= FAKE REQUEST REVIEW =================

  Future<void> markAsGenuine(
      DocumentReference<Map<String, dynamic>> requestRef,
      ) async {
    final user = auth.currentUser;

    if (user == null) {
      throw Exception('Please login first');
    }

    final token = await user.getIdTokenResult(true);

    if (token.claims?['admin'] != true) {
      throw Exception('Admin permission required');
    }

    await requestRef.update({
      'needsReview': false,
      'reviewStatus': 'Genuine',
      'reviewedBy': user.uid,
      'reviewedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> rejectFakeRequest(
      DocumentReference<Map<String, dynamic>> requestRef,
      ) async {
    final user = auth.currentUser;

    if (user == null) {
      throw Exception('Please login first');
    }

    final token = await user.getIdTokenResult(true);

    if (token.claims?['admin'] != true) {
      throw Exception('Admin permission required');
    }

    await requestRef.update({
      'needsReview': false,
      'reviewStatus': 'Rejected',
      'status': 'Rejected',
      'reviewedBy': user.uid,
      'reviewedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ================= DONOR COOLDOWN =================

  Future<void> markDonationCompleted(String donorId) async {
    final availableAgainDate =
    DateTime.now().add(const Duration(days: 90));

    await db.collection('donors').doc(donorId).update({
      'lastDonationDate': FieldValue.serverTimestamp(),
      'cooldownUntil': Timestamp.fromDate(availableAgainDate),
      'isOnCooldown': true,
    });

    await db.collection('notifications').add({
      'userId': donorId,
      'title': 'Donation Confirmed',
      'message':
      'Your blood donation has been confirmed. Your donor account is on a 90-day cooldown.',
      'type': 'donation_completed',
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ================= NOTIFICATIONS =================

  Future<void> sendNotifications(
      Map<String, dynamic> data,
      String requestId,
      String message,
      List<String> donorIds,
      ) async {
    final Set<String> recipients = {
      if (data['userId'] != null)
        data['userId'].toString(),
      ...donorIds,
    };

    for (final recipient in recipients) {
      await db.collection('notifications').add({
        'userId': recipient,
        'title': 'Request Status Updated',
        'message': message,
        'type': 'status',
        'requestId': requestId,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
      ),

      body: FutureBuilder<bool>(
        future: checkAdmin(),

        builder: (context, adminSnapshot) {
          if (adminSnapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (adminSnapshot.data != true) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Access Denied\nThis account is not an administrator.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
              ),
            );
          }

          return StreamBuilder<
              QuerySnapshot<Map<String, dynamic>>>(
            stream: db.collection('requests').snapshots(),

            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text('Error: ${snapshot.error}'),
                );
              }

              final docs = snapshot.data?.docs ?? [];

              final suspiciousCount = docs.where((doc) {
                return doc.data()['needsReview'] == true;
              }).length;

              return ListView(
                padding: const EdgeInsets.all(12),

                children: [
                  titleText('All Blood Requests'),

                  Text('Total Requests: ${docs.length}'),

                  Text(
                    'Suspicious Requests: $suspiciousCount',
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  ...docs.map((doc) {
                    final data = doc.data();

                    final donorIds =
                    (data['matchedDonorIds'] as List? ?? [])
                        .map((id) => id.toString())
                        .toList();

                    final needsReview =
                        data['needsReview'] == true;

                    final reviewStatus =
                    (data['reviewStatus'] ?? 'Not Required')
                        .toString();

                    final statuses = [
                      'Pending',
                      'Approved',
                      'Rejected',
                      'Cancelled',
                      'Completed',
                    ];

                    final currentStatus =
                    statuses.contains(data['status'])
                        ? data['status'].toString()
                        : 'Pending';

                    final trackingStages = [
                      'Request Submitted',
                      'Hospital Verification',
                      'Authenticity Check',
                      'Donor Matched',
                      'Completed',
                    ];

                    final currentStage =
                    trackingStages.contains(data['trackingStage'])
                        ? data['trackingStage'].toString()
                        : 'Request Submitted';

                    final verificationStatus =
                    (data['hospitalVerificationStatus'] ??
                        (data['hospitalVerified'] == true
                            ? 'Verified'
                            : 'Pending'))
                        .toString();

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),

                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [

                            // ================= REQUEST DETAILS =================

                            Text(
                              data['patient'] ?? 'Patient',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),

                            Text(
                              'Blood Group: ${data['bloodGroup'] ?? ''}',
                            ),

                            Text(
                              'Hospital: ${data['hospital'] ?? ''}',
                            ),

                            Text(
                              'City: ${data['city'] ?? ''}',
                            ),

                            Text(
                              'Phone: ${data['phone'] ?? ''}',
                            ),

                            const SizedBox(height: 12),

                            // ================= FAKE REQUEST DETECTION =================

                            if (needsReview) ...[
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),

                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  border: Border.all(
                                    color: Colors.red,
                                  ),
                                  borderRadius:
                                  BorderRadius.circular(10),
                                ),

                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,

                                  children: [
                                    const Text(
                                      '⚠ SUSPICIOUS REQUEST',
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),

                                    const SizedBox(height: 8),

                                    Text(
                                      'Detection Reason: ${data['reviewReason'] ?? 'Not available'}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),

                                    const SizedBox(height: 8),

                                    Text(
                                      'Review Status: $reviewStatus',
                                    ),

                                    const SizedBox(height: 12),

                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () async {
                                              try {
                                                await markAsGenuine(
                                                  doc.reference,
                                                );

                                                showMessage(
                                                  'Request marked as genuine.',
                                                );
                                              } catch (e) {
                                                showMessage(
                                                  'Error: $e',
                                                );
                                              }
                                            },

                                            child: const Text(
                                              'Mark as Genuine',
                                            ),
                                          ),
                                        ),

                                        const SizedBox(width: 8),

                                        Expanded(
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                              Colors.red,
                                              foregroundColor:
                                              Colors.white,
                                            ),

                                            onPressed: () async {
                                              try {
                                                await rejectFakeRequest(
                                                  doc.reference,
                                                );

                                                showMessage(
                                                  'Suspicious request rejected.',
                                                );
                                              } catch (e) {
                                                showMessage(
                                                  'Error: $e',
                                                );
                                              }
                                            },

                                            child: const Text(
                                              'Reject Request',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 12),
                            ],

                            if (reviewStatus == 'Genuine')
                              const Text(
                                '✓ Admin Reviewed: Genuine Request',
                                style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                            if (reviewStatus == 'Rejected')
                              const Text(
                                '✕ Admin Reviewed: Rejected Request',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                            const Divider(height: 30),

                            // ================= HOSPITAL VERIFICATION =================

                            const Text(
                              'HOSPITAL VERIFICATION',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: red,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              'Verification Status: $verificationStatus',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: verificationStatus == 'Verified'
                                    ? Colors.green
                                    : verificationStatus == 'Rejected'
                                    ? Colors.red
                                    : Colors.orange,
                              ),
                            ),

                            if (verificationStatus == 'Rejected')
                              Text(
                                'Reason: ${data['hospitalRejectionReason'] ?? 'Not provided'}',
                              ),

                            const SizedBox(height: 8),

                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed:
                                    verificationStatus == 'Verified'
                                        ? null
                                        : () async {
                                      try {
                                        await verifyHospital(
                                          doc.reference,
                                        );

                                        showMessage(
                                          'Hospital successfully verified.',
                                        );
                                      } catch (e) {
                                        showMessage(
                                          'Verification failed: $e',
                                        );
                                      }
                                    },

                                    child: const Text(
                                      'Verify Hospital',
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 8),

                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                    ),

                                    onPressed: () async {
                                      final controller =
                                      TextEditingController();

                                      final reason =
                                      await showDialog<String>(
                                        context: context,

                                        builder: (dialogContext) {
                                          return AlertDialog(
                                            title: const Text(
                                              'Reject Hospital',
                                            ),

                                            content: TextField(
                                              controller: controller,
                                              maxLines: 3,
                                              decoration:
                                              const InputDecoration(
                                                labelText:
                                                'Rejection Reason',
                                              ),
                                            ),

                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(
                                                      dialogContext,
                                                    ),
                                                child: const Text(
                                                  'Cancel',
                                                ),
                                              ),

                                              ElevatedButton(
                                                onPressed: () =>
                                                    Navigator.pop(
                                                      dialogContext,
                                                      controller.text.trim(),
                                                    ),
                                                child: const Text(
                                                  'Reject',
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      );

                                      if (reason == null ||
                                          reason.isEmpty) {
                                        return;
                                      }

                                      try {
                                        await rejectHospital(
                                          doc.reference,
                                          reason,
                                        );

                                        showMessage(
                                          'Hospital verification rejected.',
                                        );
                                      } catch (e) {
                                        showMessage(
                                          'Rejection failed: $e',
                                        );
                                      }
                                    },

                                    child: const Text(
                                      'Reject Hospital',
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const Divider(height: 30),

                            // ================= REQUEST APPROVAL =================

                            const Text(
                              'REQUEST APPROVAL',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            DropdownButtonFormField<String>(
                              initialValue: currentStatus,

                              items: statuses.map((value) {
                                return DropdownMenuItem(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),

                              onChanged: (value) async {
                                if (value == null) return;

                                if (needsReview &&
                                    value != 'Rejected') {
                                  showMessage(
                                    'Review suspicious request before approval.',
                                  );
                                  return;
                                }

                                try {
                                  await doc.reference.update({
                                    'status': value,
                                    'updatedAt':
                                    FieldValue.serverTimestamp(),
                                  });

                                  await sendNotifications(
                                    data,
                                    doc.id,
                                    'Blood request status is now $value.',
                                    donorIds,
                                  );

                                  showMessage(
                                    'Request status updated.',
                                  );
                                } catch (e) {
                                  showMessage(
                                    'Approval update failed: $e',
                                  );
                                }
                              },
                            ),

                            const Divider(height: 30),

                            // ================= REQUEST TRACKING =================

                            const Text(
                              'REQUEST TRACKING',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: red,
                              ),
                            ),

                            const SizedBox(height: 10),

                            DropdownButtonFormField<String>(
                              initialValue: currentStage,
                              isExpanded: true,

                              decoration: const InputDecoration(
                                labelText: 'Update Tracking Stage',
                              ),

                              items: trackingStages.map((stage) {
                                return DropdownMenuItem(
                                  value: stage,
                                  child: Text(stage),
                                );
                              }).toList(),

                              onChanged: (stage) async {
                                if (stage == null) return;

                                try {
                                  if (needsReview &&
                                      stage == 'Donor Matched') {
                                    showMessage(
                                      'Review suspicious request before matching donors.',
                                    );
                                    return;
                                  }

                                  if (stage == 'Donor Matched' &&
                                      data['hospitalVerified'] != true) {
                                    showMessage(
                                      'Verify hospital before matching donors.',
                                    );
                                    return;
                                  }

                                  if (stage == 'Authenticity Check' &&
                                      data['hospitalVerified'] != true) {
                                    showMessage(
                                      'Verify hospital first.',
                                    );
                                    return;
                                  }

                                  final Map<String, dynamic> updates = {
                                    'trackingStage': stage,
                                  };

                                  if (stage == 'Authenticity Check') {
                                    updates['authenticityVerified'] = true;

                                    updates['authenticityVerifiedAt'] =
                                        FieldValue.serverTimestamp();
                                  }

                                  List<String> finalDonorIds = donorIds;

                                  if (stage == 'Donor Matched') {
                                    if (finalDonorIds.isEmpty) {
                                      finalDonorIds =
                                      await findMatchingDonors(data);
                                    }

                                    updates['matchedDonorIds'] =
                                        finalDonorIds;

                                    updates['donorMatchedAt'] =
                                        FieldValue.serverTimestamp();
                                  }

                                  if (stage == 'Completed') {
                                    updates['completedAt'] =
                                        FieldValue.serverTimestamp();

                                    updates['status'] = 'Completed';
                                  }

                                  await doc.reference.update(updates);

                                  await sendNotifications(
                                    data,
                                    doc.id,
                                    'Request tracking updated: $stage.',
                                    finalDonorIds,
                                  );

                                  showMessage(
                                    'Tracking updated: $stage',
                                  );
                                } catch (e) {
                                  showMessage(
                                    'Tracking update failed: $e',
                                  );
                                }
                              },
                            ),

                            const SizedBox(height: 12),

                            Text(
                              'Matched Donors: ${donorIds.length}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const Divider(height: 25),

                            // ================= DONOR COOLDOWN MANAGEMENT =================

                            const Text(
                              'DONOR COOLDOWN MANAGEMENT',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: red,
                              ),
                            ),

                            const SizedBox(height: 8),

                            if (donorIds.isEmpty)
                              const Text(
                                'No matched donors available.',
                              ),

                            ...donorIds.map((donorId) {
                              return StreamBuilder<
                                  DocumentSnapshot<Map<String, dynamic>>>(
                                stream: db
                                    .collection('donors')
                                    .doc(donorId)
                                    .snapshots(),

                                builder: (context, donorSnapshot) {
                                  if (!donorSnapshot.hasData ||
                                      !donorSnapshot.data!.exists) {
                                    return const SizedBox.shrink();
                                  }

                                  final donorData =
                                  donorSnapshot.data!.data()!;

                                  final cooldownValue =
                                  donorData['cooldownUntil'];

                                  final isOnCooldown =
                                      cooldownValue is Timestamp &&
                                          cooldownValue
                                              .toDate()
                                              .isAfter(DateTime.now());

                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,

                                    title: Text(
                                      donorData['name'] ?? 'Donor',
                                    ),

                                    subtitle: Text(
                                      isOnCooldown
                                          ? 'On 90-day cooldown'
                                          : 'Available for donation',
                                    ),

                                    trailing: ElevatedButton(
                                      onPressed: isOnCooldown
                                          ? null
                                          : () async {
                                        try {
                                          await markDonationCompleted(
                                            donorId,
                                          );

                                          showMessage(
                                            'Donation confirmed. Donor is now on cooldown.',
                                          );
                                        } catch (e) {
                                          showMessage(
                                            'Donation update failed: $e',
                                          );
                                        }
                                      },

                                      child: Text(
                                        isOnCooldown
                                            ? 'On Cooldown'
                                            : 'Confirm Donation',
                                      ),
                                    ),
                                  );
                                },
                              );
                            }),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              );
            },
          );
        },
      ),
    );
  }
}