import 'package:flutter/material.dart';

import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/home_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/login_screen.dart';
import 'screens/order_detail_screen.dart';
import 'screens/order_history_screen.dart';
import 'screens/order_success_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/product_list_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/wishlist_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String login = '/';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String productList = '/products';
  static const String productDetail = '/product';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String profile = '/profile';
  static const String wishlist = '/wishlist';
  static const String orderHistory = '/orders';
  static const String orderDetail = '/order-detail';
  static const String orderSuccess = '/order-success';

  static Map<String, WidgetBuilder> get routes => {
        login: (_) => const LoginScreen(),
        register: (_) => const RegisterScreen(),
        forgotPassword: (_) => const ForgotPasswordScreen(),
        home: (_) => const HomeScreen(),
        productList: (_) => const ProductListScreen(),
        productDetail: (_) => const ProductDetailScreen(),
        cart: (_) => const CartScreen(),
        checkout: (_) => const CheckoutScreen(),
        profile: (_) => const ProfileScreen(),
        wishlist: (_) => const WishlistScreen(),
        orderHistory: (_) => const OrderHistoryScreen(),
        orderDetail: (_) => const OrderDetailScreen(),
        orderSuccess: (_) => const OrderSuccessScreen(),
      };
}
