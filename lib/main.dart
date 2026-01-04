import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/ascendia_theme.dart';
import 'features/onboarding/presentation/screens/onboarding_screen.dart';
import 'features/onboarding/presentation/screens/beta_info_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/signup_screen.dart';
import 'features/dashboard/presentation/screens/dashboard_screen.dart';
import 'features/goals/presentation/screens/create_goal_screen.dart';
import 'features/goals/presentation/screens/goal_detail_screen.dart';
import 'features/goals/presentation/screens/deposit_screen.dart';
import 'features/goals/presentation/screens/withdraw_screen.dart';
import 'features/history/presentation/screens/history_screen.dart';
import 'features/admin/presentation/screens/admin_metrics_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    const ProviderScope(
      child: AscendiaApp(),
    ),
  );
}

class AscendiaApp extends StatelessWidget {
  const AscendiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Ascendia',
      debugShowCheckedModeBanner: false,
      
      theme: AscendiaTheme.lightTheme,
      
      routerConfig: _router,
    );
  }
}

// ============================================
// ROUTING
// ============================================
final _router = GoRouter(
  initialLocation: '/login',
  routes: [
    // Onboarding
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    
    // Beta Info
    GoRoute(
      path: '/beta-info',
      builder: (context, state) => const BetaInfoScreen(),
    ),
    
    // Auth
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupScreen(),
    ),
    
    // Dashboard
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const DashboardScreen(),
    ),
    
    // Goals
    GoRoute(
      path: '/goals/create',
      builder: (context, state) => const CreateGoalScreen(),
    ),
    
    GoRoute(
      path: '/goals/:id',
      builder: (context, state) {
        final goalId = state.pathParameters['id']!;
        return GoalDetailScreen(goalId: goalId);
      },
    ),
    
    // Deposit
    GoRoute(
      path: '/deposit',
      builder: (context, state) {
        final userId = state.uri.queryParameters['userId']!;
        final goalId = state.uri.queryParameters['goalId']!;
        return DepositScreen(userId: userId, goalId: goalId);
      },
    ),
    
    // Withdraw
    GoRoute(
      path: '/withdraw',
      builder: (context, state) {
        final userId = state.uri.queryParameters['userId']!;
        final goalId = state.uri.queryParameters['goalId']!;
        final availableBalance = int.parse(state.uri.queryParameters['availableBalance']!);
        return WithdrawScreen(
          userId: userId,
          goalId: goalId,
          availableBalance: availableBalance,
        );
      },
    ),
    
    // History
    GoRoute(
      path: '/history',
      builder: (context, state) => const HistoryScreen(),
    ),
    
    // Admin
    GoRoute(
      path: '/admin/metrics',
      builder: (context, state) => const AdminMetricsScreen(),
    ),
  ],
);
