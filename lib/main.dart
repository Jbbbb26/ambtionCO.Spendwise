import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:spendwise_trakcer/login.dart';
import 'package:spendwise_trakcer/profile.dart';
import 'package:spendwise_trakcer/overview_screen.dart';
import 'package:spendwise_trakcer/tasks_screen.dart';
import 'firebase_options.dart';
import 'package:spendwise_trakcer/budget_screen.dart';
import 'transaction_screen.dart';
import 'package:provider/provider.dart';
import 'package:spendwise_trakcer/utils/currency.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final bool useNativeAndroidConfig = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    if (useNativeAndroidConfig) {
      await Firebase.initializeApp();
    } else {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    debugPrint('Firebase initialized: appId=${Firebase.app().options.appId} projectId=${Firebase.app().options.projectId}');
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      debugPrint('Android Firebase appId=${Firebase.app().options.appId}');
    }
  } catch (e) {
    if (e is FirebaseException && e.code == 'duplicate-app') {
      // Already initialized by the platform or a previous invocation.
    } else {
      rethrow;
    }
  }
  runApp(const SpendWiseApp());
}

class SpendWiseApp extends StatelessWidget {
  const SpendWiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CurrencyProvider(),
      child: MaterialApp(
        title: 'SpendWise',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F3826)),
          useMaterial3: true,
        ),
        home: const _AuthRouter(),
        routes: {
          '/login': (context) => const SpendWiseLoginScreen(),
          '/profile': (context) => const SpendWiseProfileScreen(),
          '/overview': (context) => const SpendWiseOverviewScreen(),
          '/tasks': (context) => const SpendWiseTasksScreen(),
          '/budgets': (context) => const SpendWiseBudgetScreen(),
          '/transactions': (context) => const SpendWiseTransactionsScreen(),
        },
      ),
    );
  }
}

class _AuthRouter extends StatelessWidget {
  const _AuthRouter({super.key});

  @override
  Widget build(BuildContext context) {
    final currencyProvider = Provider.of<CurrencyProvider>(context, listen: false);

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF0F3826)),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const SpendWiseLoginScreen();
        }
        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(snapshot.data!.uid)
              .snapshots(),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(color: Color(0xFF0F3826)),
                ),
              );
            }
            final userData = userSnapshot.data?.data() as Map<String, dynamic>?;
            final storedCurrency = userData?['currency'] as String?;
            if (storedCurrency != null && storedCurrency != currencyProvider.code) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                currencyProvider.setCurrency(storedCurrency);
              });
            }
            return const SpendWiseOverviewScreen();
          },
        );
      },
    );
  }
}