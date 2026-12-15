import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/signup_screen.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/auth/verify_email_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/home/item_detail_screen.dart';
import '../../features/assistant/assistant_screen.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/cart/checkout_screen.dart';
import '../../features/cart/order_success_screen.dart';
import '../../features/orders/my_orders_screen.dart';
import '../../features/orders/order_tracking_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/profile/notifications_screen.dart';
import '../../features/profile/help_support_screen.dart';
import '../../features/admin/live_orders_screen.dart';
import '../../features/admin/order_detail_screen.dart';
import '../../features/admin/menu_list_screen.dart';
import '../../features/admin/add_edit_item_screen.dart';
import '../../features/admin/categories_screen.dart';
import '../../features/admin/settings_screen.dart';
import '../../features/admin/seed_menu_screen.dart';

class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const signup = '/signup';
  static const forgotPassword = '/forgot-password';
  static const verifyEmail = '/verify-email';
  static const home = '/home';
  static const assistant = '/assistant';
  static const cart = '/cart';
  static const checkout = '/checkout';
  static const myOrders = '/orders';
  static const profile = '/profile';
  static const notifications = '/notifications';
  static const help = '/help';
  static const adminLiveOrders = '/admin/orders';
  static const adminMenu = '/admin/menu';
  static const adminCategories = '/admin/categories';
  static const adminSettings = '/admin/settings';
  static const adminSeed = '/admin/seed';
  static const orderSuccess = '/order-success';
}

class AppRouter {
  /// Pages that anyone can open without a verified email.
  static const _openPages = {
    AppRoutes.splash,
    AppRoutes.onboarding,
    AppRoutes.login,
    AppRoutes.signup,
    AppRoutes.forgotPassword,
    AppRoutes.verifyEmail,
  };

  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    // A signed-in user with an unverified email can only see the verify screen.
    redirect: (context, state) {
      final user = FirebaseAuth.instance.currentUser;
      final path = state.matchedLocation;
      if (user != null && !user.emailVerified && !_openPages.contains(path)) {
        return AppRoutes.verifyEmail;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (context, state) => const VerifyEmailScreen(),
      ),

      // Customer
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/item/:id',
        builder: (context, state) =>
            ItemDetailScreen(itemId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.assistant,
        builder: (context, state) => const AssistantScreen(),
      ),
      GoRoute(
        path: AppRoutes.cart,
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/order-success/:id',
        builder: (context, state) =>
            OrderSuccessScreen(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.myOrders,
        builder: (context, state) => const MyOrdersScreen(),
      ),
      GoRoute(
        path: '${AppRoutes.myOrders}/:id',
        builder: (context, state) =>
            OrderTrackingScreen(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.help,
        builder: (context, state) => const HelpSupportScreen(),
      ),

      // Restaurant admin
      GoRoute(
        path: AppRoutes.adminLiveOrders,
        builder: (context, state) => const LiveOrdersScreen(),
      ),
      GoRoute(
        path: '${AppRoutes.adminLiveOrders}/:id',
        builder: (context, state) =>
            OrderDetailScreen(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.adminMenu,
        builder: (context, state) => const MenuListScreen(),
      ),
      GoRoute(
        path: '${AppRoutes.adminMenu}/add',
        builder: (context, state) => const AddEditItemScreen(),
      ),
      GoRoute(
        path: '${AppRoutes.adminMenu}/edit/:id',
        builder: (context, state) =>
            AddEditItemScreen(itemId: state.pathParameters['id']),
      ),
      GoRoute(
        path: AppRoutes.adminCategories,
        builder: (context, state) => const CategoriesScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminSettings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminSeed,
        builder: (context, state) => const SeedMenuScreen(),
      ),
    ],
  );
}