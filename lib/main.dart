import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/receptionist/receptionist_home.dart';
import 'screens/nurse/nurse_home.dart';
import 'screens/doctor/doctor_home.dart';
import 'screens/pharmacy/pharmacy_home.dart';
import 'screens/cashier/cashier_home.dart';
import 'screens/admin/admin_home.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KlinikRomanaApp());
}

class KlinikRomanaApp extends StatelessWidget {
  const KlinikRomanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return MaterialApp.router(
            title: 'Klinik Romana',
            theme: AppTheme.lightTheme,
            debugShowCheckedModeBanner: false,
            routerConfig: _router(auth),
          );
        },
      ),
    );
  }

  GoRouter _router(AuthProvider auth) {
    return GoRouter(
      initialLocation: '/login',
      redirect: (context, state) {
        final isLoggedIn = auth.isAuthenticated;
        final isLogin = state.matchedLocation == '/login';

        if (!isLoggedIn && !isLogin) return '/login';
        if (isLoggedIn && isLogin) {
          return _homeForRole(auth.currentUser!.role);
        }
        return null;
      },
      routes: [
        GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
        GoRoute(path: '/receptionist', builder: (context, state) => const ReceptionistHome()),
        GoRoute(path: '/nurse', builder: (context, state) => const NurseHome()),
        GoRoute(path: '/doctor', builder: (context, state) => const DoctorHome()),
        GoRoute(path: '/pharmacy', builder: (context, state) => const PharmacyHome()),
        GoRoute(path: '/cashier', builder: (context, state) => const CashierHome()),
        GoRoute(path: '/admin', builder: (context, state) => const AdminHome()),
      ],
    );
  }

  String _homeForRole(String role) {
    switch (role) {
      case 'receptionist':
        return '/receptionist';
      case 'nurse':
        return '/nurse';
      case 'doctor':
        return '/doctor';
      case 'pharmacy':
        return '/pharmacy';
      case 'cashier':
        return '/cashier';
      case 'admin':
        return '/admin';
      default:
        return '/login';
    }
  }
}
