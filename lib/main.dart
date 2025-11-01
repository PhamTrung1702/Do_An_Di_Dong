// lib/main.dart

import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

// Screens
import './screens/products_overview_screen.dart';
import './screens/product_detail_screen.dart';
import './screens/cart_screen.dart';
import './screens/checkout_screen.dart' as checkout;
import './screens/orders_screen.dart';
import './screens/user_products_screen.dart';
import './screens/edit_product_screen.dart';
import './screens/auth_screen.dart';
import './screens/splash_screen.dart';
import './screens/add_review_screen.dart';
import './screens/profile_screen.dart';
import './screens/admin_orders_screen.dart';
import './screens/admin_dashboard_screen.dart';
import './screens/address_book_screen.dart';
import './screens/edit_address_screen.dart';
import './screens/payment_methods_screen.dart';
import './screens/edit_card_screen.dart';
import './screens/viet_qr_screen.dart'; // Đảm bảo bạn có file này
import './screens/admin_reports_screen.dart'; // <-- 1. IMPORT MỚI

// Providers
import './providers/products_provider.dart';
import './providers/cart_provider.dart';
import './providers/orders_provider.dart';
import './providers/auth_provider.dart' as app_auth;
import './providers/theme_provider.dart';

// Firebase
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (ctx) => ThemeProvider()),
        ChangeNotifierProvider(create: (ctx) => app_auth.AuthProvider()),
        ChangeNotifierProxyProvider<app_auth.AuthProvider, ProductsProvider>(
          create: (ctx) => ProductsProvider(null, []),
          update: (ctx, auth, previous) =>
              ProductsProvider(auth.userId, previous?.items ?? []),
        ),
        ChangeNotifierProxyProvider<app_auth.AuthProvider, OrdersProvider>(
          create: (ctx) => OrdersProvider(null, []),
          update: (ctx, auth, previous) =>
              OrdersProvider(auth.userId, previous?.orders ?? []),
        ),
        ChangeNotifierProvider(create: (ctx) => CartProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (ctx, themeProvider, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Di Động Đồng Hồ',
          
          theme: themeProvider.themeData,
          darkTheme: themeProvider.themeData,
          themeMode: themeProvider.themeMode,

          routes: {
            '/': (ctx) => StreamBuilder<User?>(
                  stream: FirebaseAuth.instance.authStateChanges(),
                  builder: (ctx, userSnapshot) {
                    if (userSnapshot.connectionState == ConnectionState.waiting) {
                      return const SplashScreen();
                    }
                    if (userSnapshot.hasData) {
                      return const ProductsOverviewScreen();
                    }
                    return const AuthScreen();
                  },
                ),
            ProductDetailScreen.routeName: (ctx) => const ProductDetailScreen(),
            CartScreen.routeName: (ctx) => const CartScreen(), 
            OrdersScreen.routeName: (ctx) => const OrdersScreen(),
            UserProductsScreen.routeName: (ctx) => const UserProductsScreen(),
            EditProductScreen.routeName: (ctx) => const EditProductScreen(),
            AuthScreen.routeName: (ctx) => const AuthScreen(),
            SplashScreen.routeName: (ctx) => const SplashScreen(),
            checkout.CheckoutScreen.routeName: (ctx) => const checkout.CheckoutScreen(), 
            AddReviewScreen.routeName: (ctx) => const AddReviewScreen(),
            ProfileScreen.routeName: (ctx) => const ProfileScreen(),
            AdminOrdersScreen.routeName: (ctx) => const AdminOrdersScreen(),
            AdminDashboardScreen.routeName: (ctx) => const AdminDashboardScreen(),
            AddressBookScreen.routeName: (ctx) => const AddressBookScreen(),
            EditAddressScreen.routeName: (ctx) => const EditAddressScreen(),
            PaymentMethodsScreen.routeName: (ctx) => const PaymentMethodsScreen(),
            EditCardScreen.routeName: (ctx) => const EditCardScreen(),
            
            // +++ 2. THÊM ROUTE MỚI +++
            AdminReportsScreen.routeName: (ctx) => const AdminReportsScreen(),
            // --- HẾT PHẦN THÊM ---
          },
        ),
      ),
    );
  }
}