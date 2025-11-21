import 'package:flutter/material.dart';
import 'api/auth_service.dart';
import 'api/api_service.dart';
import 'screens/login_screen.dart';
import 'screens/user_home.dart';
import 'screens/guide_home.dart';

void main() {
  runApp(ZoolitoApp());
}

class ZoolitoApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Zoolito',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const SplashGate(),
    );
  }
}

class SplashGate extends StatefulWidget {
  const SplashGate({super.key});
  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  @override
  void initState() {
    super.initState();
    _decide();
  }

  Future<void> _decide() async {
    final token = await AuthService.getToken();
    if (token == null) {
      _go(const LoginScreen());
      return;
    }
    final me = await ApiService.getCurrentUser();
    final role = (me != null && me['profile'] != null) ? (me['profile']['role'] as String?) : null;
    if (role == 'guide') {
      _go(const GuideHome());
    } else {
      _go(const UserHome());
    }
  }

  void _go(Widget page) {
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
