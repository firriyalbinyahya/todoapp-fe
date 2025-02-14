import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:todo_app_frontend/colors.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<RegisterScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<RegisterScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool isLoading = false;
  bool _obscureText = true;
  bool _obscureConfirmText = true;
  bool isFormValid = false;

  @override
  void initState() {
    super.initState();
    usernameController.addListener(validateForm);
    passwordController.addListener(validateForm);
    confirmPasswordController.addListener(validateForm);
  }

  void validateForm() {
    setState(() {
      isFormValid = usernameController.text.isNotEmpty &&
          passwordController.text.isNotEmpty &&
          confirmPasswordController.text.isNotEmpty &&
          passwordController.text == confirmPasswordController.text;
    });
  }

  void handleRegister() async {
    setState(() {
      isLoading = true;
    });

    bool success = await ref
        .read(authProvider.notifier)
        .register(usernameController.text, passwordController.text);

    setState(() {
      isLoading = false;
    });

    if (success) {
      Fluttertoast.showToast(
        msg: "Registrasi Berhasil!",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.green,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      //  Beri delay 2 detik sebelum pindah halaman
      await Future.delayed(Duration(seconds: 2));

      Navigator.pop(context);
    } else {
      Fluttertoast.showToast(
        msg: "Registrasi Gagal! Coba lagi.",
        toastLength: Toast.LENGTH_LONG,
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
            Text(
              "Sign Up",
              style: Theme.of(context).textTheme.displaySmall,
            ),
            SizedBox(height: 10),
            Text(
              "Come on, be a part of the todo app member",
              style: Theme.of(context).textTheme.bodySmall,
            ),
            SizedBox(height: 20),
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
            SizedBox(height: 20),
            CustomTextField(
              controller: confirmPasswordController,
              label: "Confirm Password",
              obscureText: _obscureConfirmText,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirmText ? Icons.visibility : Icons.visibility_off, // Toggle icon
                  color: AppColors.darkGrey,
                ),
                onPressed: () {
                  setState(() {
                    _obscureConfirmText = !_obscureConfirmText; // Toggle state
                  });
                },
              ),
            ),
            SizedBox(height: 30),
            isLoading
                ? Center(child: CircularProgressIndicator(
              strokeWidth: 5, // Ketebalan garis loading
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),)
                : CustomButton(
              text: "Sign Up Now",
              onPressed: isFormValid ? handleRegister : null,
              color: isFormValid ? AppColors.primary : Colors.grey,
              textColor: isFormValid ? AppColors.background : AppColors.background,
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Already Have an account? "),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text(
                    "Sign In",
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