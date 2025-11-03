import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valuebuyin/services/auth_service.dart';
import 'package:valuebuyin/login%20credentials/forgot_password_page.dart';
import 'package:valuebuyin/components/my_textfield.dart' as components;
import 'package:valuebuyin/components/square_tile.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:cached_network_image/cached_network_image.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  final logger = Logger();

  @override
  void initState() {
    super.initState();
    // Check if user is already authenticated and redirect if needed
    _checkExistingAuth();
  }

  Future<void> _checkExistingAuth() async {
    try {
      final session = Supabase.instance.client.auth.currentSession;
      final user = Supabase.instance.client.auth.currentUser;

      if (session != null && user != null) {
        logger.d('User already authenticated, redirecting to store');
        if (mounted) {
          Get.offAllNamed('/store');
        }
      }
    } catch (e) {
      logger.e('Error checking existing auth: $e');
    }
  }


  Future<void> _signUserIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email or password is empty')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        final authService = Get.find<AuthService>();
        await authService.storeUserData(response.user!);
        logger.d('Email sign-in successful, navigating to store...');
        if (mounted) {
          Get.offAllNamed('/store');
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid email or password')),
        );
      }
    } catch (e) {
      String errorMessage =
          'An error occurred during sign-in. Please try again.';
      if (e.toString().contains('email_not_confirmed')) {
        errorMessage = 'Please verify your email before signing in.';
      } else if (e.toString().contains('invalid_credentials')) {
        errorMessage = 'Invalid email or password.';
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage)));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final authService = Get.find<AuthService>();
      final response = await authService.signInWithGoogle();

      if (response != null && response.user != null) {
        logger.d('Google sign-in successful, navigating to store...');
        if (mounted) {
          Get.offAllNamed('/store');
        }
      } else {
        logger.d('Google sign-in was cancelled');
      }
    } catch (e) {
      logger.e('Google Sign-In failed: $e');
      String errorMessage = 'An error occurred during Google Sign-In. Please try again.';
      if (e.toString().contains('network')) {
        errorMessage = 'Network error. Please check your internet connection.';
      } else if (e.toString().contains('popup_closed') || e.toString().contains('cancelled')) {
        errorMessage = 'Google Sign-In was cancelled.';
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage)));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double screenWidth = constraints.maxWidth;
        final double screenHeight = constraints.maxHeight;
        final double padding = screenWidth * 0.06;
        final double fieldSpacing = screenHeight * 0.025;
        final double buttonHeight = screenHeight * 0.07;
        final double logoSize = screenWidth * 0.45;
        final double fontSize = screenWidth * 0.045;
        final double titleFontSize = screenWidth * 0.06;
        final double buttonFontSize = screenWidth * 0.05;
        return Scaffold(
          backgroundColor: Colors.grey[300],
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.only(bottom: padding),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: screenHeight * 0.05),
                      SizedBox(
                        width: logoSize,
                        height: logoSize,
                        child: robustImage(
                          'lib/images/valuebuy.in.png',
                          width: logoSize,
                          height: logoSize,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.04),
                      Text(
                        'Welcome Back you\'ve been missed!',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: fieldSpacing),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: padding),
                        child: components.MyTextfield(
                          controller: _emailController,
                          hintText: 'Email',
                          obscureText: false,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your email';
                            }
                            return null;
                          },
                        ),
                      ),
                      SizedBox(height: fieldSpacing),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: padding),
                        child: components.MyTextfield(
                          controller: _passwordController,
                          hintText: 'Password',
                          obscureText: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password';
                            }
                            return null;
                          },
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: padding),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => const ForgotPasswordPage(),
                                  ),
                                );
                              },
                              child: Text(
                                'Forgot Password?',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: fontSize,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: fieldSpacing),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: padding),
                        child: SizedBox(
                          width: double.infinity,
                          height: buttonHeight,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child:
                                _isLoading
                                    ? const Center(
                                      child: CircularProgressIndicator(
                                        color: Colors.orangeAccent,
                                      ),
                                    )
                                    : ElevatedButton(
                                      key: const ValueKey('signInBtn'),
                                      onPressed: _signUserIn,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            Colors.orangeAccent[700],
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        'Sign In',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: buttonFontSize,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                          ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.04),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: padding),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Divider(
                                thickness: 0.5,
                                color: Colors.grey,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: screenWidth * 0.02,
                              ),
                              child: Text(
                                'Or continue with',
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontSize: fontSize,
                                ),
                              ),
                            ),
                            const Expanded(
                              child: Divider(
                                thickness: 0.5,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.03),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SquareTile(
                            onTap: _isLoading ? null : _signInWithGoogle,
                            imagePath: 'lib/images/google.png',
                          ),
                          SizedBox(width: screenWidth * 0.07),
                          SquareTile(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Apple Sign-In not implemented',
                                  ),
                                ),
                              );
                            },
                            imagePath: 'lib/images/apple.png',
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.05),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Not a member?',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: fontSize,
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.01),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SignUpPage(),
                                ),
                              );
                            },
                            child: Text(
                              'Register now',
                              style: TextStyle(
                                color: Colors.orangeAccent[700],
                                fontWeight: FontWeight.bold,
                                fontSize: fontSize,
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
        );
      },
    );
  }
}

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isLoading = false;
  final logger = Logger();

  Future<void> _storeUserData(User user, String name, String phone) async {
    try {
      final email = user.email ?? '';
      final now = DateTime.now().toIso8601String();

      logger.d('Storing user data for signup: $name, $email');

      await Supabase.instance.client.from('profiles').upsert({
        'id': user.id,
        'email': email,
        'full_name': name,
        'avatar_url': null,
        'updated_at': now,
      });

      await Supabase.instance.client.from('users').upsert({
        'id': user.id,
        'user_name': name,
        'email': email,
        'phone_number': phone,
        'created_at': now,
        'updated_at': now,
      });

      logger.d('User data stored successfully in both tables during signup');
    } catch (e) {
      logger.e('Error storing user data during signup: $e');
    }
  }

  Future<void> _signUp() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();

    if (email.isEmpty || password.isEmpty || name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': name},
      );

      if (response.user != null) {
        await _storeUserData(response.user!, name, phone);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Sign-Up Successful! Please check your email to verify your account.',
            ),
          ),
        );
        Get.offAll(() => const LoginPage());
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Sign-Up Failed')));
      }
    } catch (e) {
      logger.e('Signup error: $e');
      String errorMessage =
          'An error occurred during signup. Please try again.';
      if (e.toString().contains('already registered')) {
        errorMessage =
            'This email is already registered. Please try logging in instead.';
      } else if (e.toString().contains('password')) {
        errorMessage = 'Password must be at least 6 characters long.';
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage)));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign Up'),
        backgroundColor: Colors.orangeAccent[700],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 50),
              robustImage(
                'lib/images/valuebuy.in.png',
                width: 150,
                height: 150,
              ),
              const SizedBox(height: 30),
              Container(
                decoration: BoxDecoration(
                  color: Colors.orangeAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(
                        color: Colors.orangeAccent,
                        width: 2.0,
                      ),
                    ),
                    prefixIcon: const Icon(
                      Icons.person,
                      color: Colors.orangeAccent,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Container(
                decoration: BoxDecoration(
                  color: Colors.orangeAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(
                        color: Colors.orangeAccent,
                        width: 2.0,
                      ),
                    ),
                    prefixIcon: const Icon(
                      Icons.phone,
                      color: Colors.orangeAccent,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Container(
                decoration: BoxDecoration(
                  color: Colors.orangeAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(
                        color: Colors.orangeAccent,
                        width: 2.0,
                      ),
                    ),
                    prefixIcon: const Icon(
                      Icons.email,
                      color: Colors.orangeAccent,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Container(
                decoration: BoxDecoration(
                  color: Colors.orangeAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(
                        color: Colors.orangeAccent,
                        width: 2.0,
                      ),
                    ),
                    prefixIcon: const Icon(
                      Icons.lock,
                      color: Colors.orangeAccent,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 50),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _signUp,
                  style: ElevatedButton.styleFrom(
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      vertical: 15,
                      horizontal: 75,
                    ),
                    backgroundColor: Colors.orangeAccent[700],
                  ),
                  child:
                      _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                            'Sign Up',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20.0,
                            ),
                          ),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () => Get.offAll(() => const LoginPage()),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account? ',
                      style: TextStyle(color: Colors.grey[700], fontSize: 16),
                    ),
                    const Text(
                      'Login',
                      style: TextStyle(
                        color: Colors.blue,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget robustImage(String? urlOrAsset, {double? width, double? height}) {
  if (urlOrAsset == null || urlOrAsset.isEmpty) {
    return Image.asset('lib/images/placeholder.png', width: width, height: height, fit: BoxFit.cover);
  }
  if (urlOrAsset.startsWith('http')) {
    return CachedNetworkImage(
      imageUrl: urlOrAsset,
      width: width,
      height: height,
      fit: BoxFit.cover,
      placeholder: (context, url) => CircularProgressIndicator(),
      errorWidget: (context, url, error) => Image.asset('lib/images/placeholder.png', width: width, height: height, fit: BoxFit.cover),
    );
  }
  return Image.asset(
    urlOrAsset,
    width: width,
    height: height,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) => Image.asset('lib/images/placeholder.png', width: width, height: height, fit: BoxFit.cover),
  );
}
