// ignore_for_file: deprecated_member_use

import 'package:expenses_manager/auth/signin.dart';
import 'package:expenses_manager/core/utils/theme/theme.dart';
import 'package:expenses_manager/view_model/theme_provider.dart';
import 'package:expenses_manager/splash/splash_screen.dart';
import 'package:expenses_manager/view/dashboard.dart';
import 'package:expenses_manager/view/setting/setting.dart';
import 'package:expenses_manager/view_model/account.dart';
import 'package:expenses_manager/view_model/transaction.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TransactionProvider()),

        ChangeNotifierProvider(create: (_) => AccountProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child:  SpendlyApp(),
    ),
  );
}

class SpendlyApp extends StatelessWidget {
  const SpendlyApp({super.key});

  @override
  Widget build(BuildContext context) {

     final themeProvider = context.watch<ThemeProvider>();
    return MaterialApp(
      title: 'Spendly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
themeMode: themeProvider.themeMode,
        
      
      // AuthGate decides whether to show login or dashboard
      home: const APPSpendlySplash(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const APPSpendlySplash();
        }

        // Not logged in
        if (!snapshot.hasData || snapshot.data == null) {
          return const LoginPage();
        }

        // Logged in — kick off Firestore listener
        return _DashboardWithListener(user: snapshot.data!);
      },
    );
  }
}

class _DashboardWithListener extends StatefulWidget {
  final User user;
  const _DashboardWithListener({required this.user});

  @override
  State<_DashboardWithListener> createState() => _DashboardWithListenerState();
}

class _DashboardWithListenerState extends State<_DashboardWithListener> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<TransactionProvider>().listenToTransactions();
        context.read<AccountProvider>().listenToAccounts();
      }
    });
  }

  @override
  Widget build(BuildContext context) => const DashboardScreen();
}
