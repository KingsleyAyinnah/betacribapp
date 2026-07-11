import 'package:betacrib_flutter/features/auth/kyc_setup_screen.dart';
import 'package:betacrib_flutter/features/auth/login_screen.dart';
import 'package:betacrib_flutter/features/auth/onboarding_screen.dart';
import 'package:betacrib_flutter/features/auth/pin_setup_screen.dart';
import 'package:betacrib_flutter/features/auth/role_selection_screen.dart';
import 'package:betacrib_flutter/features/wallet/wallet_dashboard_screen.dart';
import 'package:betacrib_flutter/features/tenant/discovery_screen.dart';
import 'package:betacrib_flutter/features/tenant/property_detail_screen.dart';
import 'package:betacrib_flutter/features/tenant/truth_feed_screen.dart';
import 'package:betacrib_flutter/features/tenant/checkout_screen.dart';
import 'package:betacrib_flutter/features/tenant/inspection_screen.dart';
import 'package:betacrib_flutter/features/tenant/my_crib_screen.dart';
import 'package:betacrib_flutter/features/agent/agent_dashboard_screen.dart';
import 'package:betacrib_flutter/features/agent/camera_upload_screen.dart';
import 'package:betacrib_flutter/features/agent/fee_config_screen.dart';
import 'package:betacrib_flutter/features/agent/pin_receiver_screen.dart';
import 'package:betacrib_flutter/features/agent/lead_crm_screen.dart';
import 'package:betacrib_flutter/features/agent/commission_ledger_screen.dart';
import 'package:betacrib_flutter/features/landlord/landlord_dashboard_screen.dart';
import 'package:betacrib_flutter/features/landlord/scoreboard_screen.dart';
import 'package:betacrib_flutter/features/landlord/leases_screen.dart';
import 'package:betacrib_flutter/features/landlord/disputes_screen.dart';
import 'package:betacrib_flutter/features/landlord/caution_resolution_screen.dart';
import 'package:betacrib_flutter/features/landlord/rate_tenant_screen.dart';
import 'package:betacrib_flutter/shared/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final loggedIn = authState.user != null;
      final isLoggingIn = state.matchedLocation == '/login' ||
          state.matchedLocation == '/' ||
          state.matchedLocation == '/role-gateway';

      if (!loggedIn && !isLoggingIn) return '/';
      return null;
    },
    routes: [
      // Shared / Auth
      GoRoute(
        path: '/',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/role-gateway',
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/kyc-setup',
        builder: (context, state) => const KycSetupScreen(),
      ),
      GoRoute(
        path: '/wallet-dashboard',
        builder: (context, state) => const WalletDashboardScreen(),
      ),
      GoRoute(
        path: '/pin-setup',
        builder: (context, state) => const PinSetupScreen(),
      ),

      // Tenant Journey
      GoRoute(
        path: '/tenant/discovery',
        builder: (context, state) => const DiscoveryScreen(),
      ),
      GoRoute(
        path: '/tenant/property/:id',
        builder: (context, state) => PropertyDetailScreen(
          propertyId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/tenant/property/:id/reviews',
        builder: (context, state) => TruthFeedScreen(
          propertyId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/tenant/checkout',
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/tenant/inspection',
        builder: (context, state) => const TenantInspectionScreen(),
      ),
      GoRoute(
        path: '/tenant/my-crib',
        builder: (context, state) => const MyCribScreen(),
      ),

      // Agent Journey
      GoRoute(
        path: '/agent/dashboard',
        builder: (context, state) => const AgentDashboardScreen(),
      ),
      GoRoute(
        path: '/agent/camera-upload',
        builder: (context, state) => const CameraUploadScreen(),
      ),
      GoRoute(
        path: '/agent/fee-config',
        builder: (context, state) => const FeeConfigScreen(),
      ),
      GoRoute(
        path: '/agent/pin-verify',
        builder: (context, state) => const PinReceiverScreen(),
      ),
      GoRoute(
        path: '/agent/crm',
        builder: (context, state) => const LeadCrmScreen(),
      ),
      GoRoute(
        path: '/agent/commissions',
        builder: (context, state) => const CommissionLedgerScreen(),
      ),

      // Landlord Journey
      GoRoute(
        path: '/landlord/dashboard',
        builder: (context, state) => const LandlordDashboardScreen(),
      ),
      GoRoute(
        path: '/landlord/scoreboard',
        builder: (context, state) => const ScoreboardScreen(),
      ),
      GoRoute(
        path: '/landlord/leases',
        builder: (context, state) => const LandlordLeasesScreen(),
      ),
      GoRoute(
        path: '/landlord/disputes',
        builder: (context, state) => const DisputesScreen(),
      ),
      GoRoute(
        path: '/landlord/caution-resolution',
        builder: (context, state) => const CautionResolutionScreen(),
      ),
      GoRoute(
        path: '/landlord/rate-tenant',
        builder: (context, state) => const RateTenantScreen(),
      ),
    ],
  );
});
