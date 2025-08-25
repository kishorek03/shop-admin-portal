import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:shop_admin_portal/screens/dashboard_screen.dart';
import 'package:shop_admin_portal/screens/login_screen.dart';
import 'package:shop_admin_portal/services/auth_service.dart';
import 'package:shop_admin_portal/services/sale_service.dart';
import 'package:shop_admin_portal/services/expense_service.dart';
import 'package:shop_admin_portal/services/order_service.dart';
import 'package:shop_admin_portal/services/user_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => const FlutterSecureStorage()),
        ChangeNotifierProvider(create: (context) => AuthService()),
        ProxyProvider<AuthService, SaleService>(
          update: (context, authService, previous) => SaleService(authService),
        ),
        ProxyProvider<AuthService, ExpenseService>(
          update: (context, authService, previous) => ExpenseService(authService),
        ),
        ProxyProvider<AuthService, OrderService>(
          update: (context, authService, previous) => OrderService(authService),
        ),
        ProxyProvider<AuthService, UserService>(
          update: (context, authService, previous) => UserService(authService),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shop Admin Portal',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const AuthWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    // Wait a bit for the AuthService to initialize
    await Future.delayed(const Duration(milliseconds: 100));
    if (mounted) {
      setState(() {
        _isInitialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text(
                'Initializing...',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return Consumer<AuthService>(
      builder: (context, authService, child) {
        if (authService.isLoggedIn) {
          return const DashboardScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}