import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app_frontend/screens/add_task_screen.dart';
import 'package:todo_app_frontend/screens/edit_task_screen.dart';
import 'package:todo_app_frontend/screens/register_screen.dart';
import 'package:todo_app_frontend/screens/splash_screen.dart';
import 'package:todo_app_frontend/screens/task_detail_screen.dart';
import 'core/storage.dart';
import 'models/task.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Poppins',
        textTheme: TextTheme(
          displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
          displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
          displaySmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
          headlineLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
          headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
          headlineSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
          titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w400),
          bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
          bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w300),
        )
      ),
      debugShowCheckedModeBanner: false,
      home: FutureBuilder<bool>(
        future: checkLoginStatus(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(body: SplashScreen());
          }
          if (snapshot.hasData && snapshot.data == true) {
            return HomeScreen();
          }
          return LoginScreen();
        },
      ),
      onGenerateRoute: (settings) {
        if (settings.name == '/detail_task') {
          final int taskId = settings.arguments as int;
          return MaterialPageRoute(
            builder: (context) => TaskDetailScreen(taskId: taskId),
          );
        }else if(settings.name == "/edit_task"){
          final task = settings.arguments as Task;
          return MaterialPageRoute(
            builder: (context) => EditTaskScreen(task: task),
          );
        }

        return null; // Fallback jika route tidak dikenali
      },
      routes: {
        '/home': (context) => HomeScreen(),
        '/login': (context) => LoginScreen(),
        '/register': (context) => RegisterScreen(),
        '/add_task': (context) => AddTaskScreen(),
      },
    );
  }
  ///  Fungsi untuk mengecek apakah user sudah login
  Future<bool> checkLoginStatus() async {
    final token = await Storage.getToken();
    return token != null;
  }
}
