import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:todo_app_frontend/colors.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class LoginScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;
  bool _obscureText = true;
  bool isFormValid = false;

  @override
  void initState() {
    super.initState();
    usernameController.addListener(validateForm);
    passwordController.addListener(validateForm);
  }

  void validateForm() {
    setState(() {
      isFormValid = usernameController.text.isNotEmpty && passwordController.text.isNotEmpty;
    });
  }

  void handleLogin() async {
    setState(() {
      isLoading = true;
    });

    bool success = await ref
        .read(authProvider.notifier)
        .login(usernameController.text, passwordController.text);

    setState(() {
      isLoading = false;
    });

    if (success) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      Fluttertoast.showToast(
        msg: "Login Gagal! Periksa kembali username & password.",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/logo.png', // Gambar dari assets
                  width: 40, // Sesuaikan ukuran gambar
                  height: 40,
                  fit: BoxFit.contain,
                ),
                SizedBox(width: 10),
                Text(
                  "Sign In",
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ],
            ),

            SizedBox(height: 30),
            CustomTextField(
              controller: usernameController,
              label: "Username",
            ),
            SizedBox(height: 20),
            CustomTextField(
              controller: passwordController,
              label: "Password",
              obscureText: _obscureText,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureText ? Icons.visibility : Icons.visibility_off, // Toggle icon
                  color: AppColors.darkGrey,
                ),
                onPressed: () {
                  setState(() {
                    _obscureText = !_obscureText; // Toggle state
                  });
                },
              ),
            ),
            SizedBox(height: 30),
            isLoading
                ? Center(child: CircularProgressIndicator())
                : CustomButton(
              text: "Sign In Now",
              onPressed: isFormValid ? handleLogin : null,
              color: isFormValid ? AppColors.primary : Colors.grey,
              textColor: isFormValid ? AppColors.background : AppColors.background,
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Don't have an account? "),
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/register'),
                  child: Text(
                    "Sign Up",
                    style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w500,
                    fontFamily: 'Poppins'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}