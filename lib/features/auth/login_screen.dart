import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  bool _otpSent = false;
  String _selectedRole = 'tenant';

  @override
  void initState() {
    super.initState();
    // Pre-select role if passed in route query parameters
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uri = GoRouterState.of(context).uri;
      final roleParam = uri.queryParameters['role'];
      if (roleParam != null) {
        setState(() {
          _selectedRole = roleParam;
        });
      }
    });
  }

  void _handleSendOtp() async {
    final success = await ref.read(authProvider.notifier).requestOtp(
          phone: _phoneController.text,
        );

    if (success) {
      setState(() {
        _otpSent = true;
      });
      // For local testing, display standard alert with PIN
      final otpState = ref.read(authProvider);
      if (otpState.otpPinId != null && otpState.otpPinId!.startsWith('mock_')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sandbox Mode: Use mock PIN: 123456')),
        );
      }
    } else {
      final err = ref.read(authProvider).errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err ?? 'Failed to request OTP.')),
      );
    }
  }

  void _handleVerifyOtp() async {
    final success = await ref.read(authProvider.notifier).verifyOtp(
          phone: _phoneController.text,
          pin: _pinController.text,
        );

    if (success) {
      final authState = ref.read(authProvider);
      if (authState.user != null) {
        // Logged in. Navigate according to role
        _navigateByRole(authState.user!.role.name);
      } else {
        // Need to fill name details
        context.push('/kyc-setup');
      }
    } else {
      final err = ref.read(authProvider).errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err ?? 'Verification failed.')),
      );
    }
  }

  // Quick sandbox bypass for login during local verification
  void _bypassWithSandboxLogin() async {
    final mockFullName = _selectedRole == 'tenant' 
        ? 'Tunde Folawiyo' 
        : (_selectedRole == 'agent' ? 'Chinedu Okeke' : 'Alhaji Musa Danjuma');
    
    final mockEmail = '${_selectedRole}@betacrib.com';
    
    // Attempt standard login with pre-seeded emails
    final success = await ref.read(authProvider.notifier).login(
      login: mockEmail,
      password: 'password123',
    );

    if (success) {
      _navigateByRole(_selectedRole);
    } else {
      // Create user if not seeded
      final regSuccess = await ref.read(authProvider.notifier).register(
        fullName: mockFullName,
        email: mockEmail,
        phone: '+234800000000' + (_selectedRole == 'tenant' ? '4' : (_selectedRole == 'agent' ? '3' : '2')),
        password: 'password123',
        role: _selectedRole,
      );
      if (regSuccess) {
        _navigateByRole(_selectedRole);
      }
    }
  }

  void _navigateByRole(String role) {
    if (role == 'tenant') {
      context.go('/tenant/discovery');
    } else if (role == 'agent') {
      context.go('/agent/dashboard');
    } else if (role == 'landlord') {
      context.go('/landlord/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Authentication'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _otpSent ? 'Verify Code' : 'Welcome to BetaCrib',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                _otpSent
                    ? 'Enter the 6-digit verification code sent to your WhatsApp.'
                    : 'Log in securely using your WhatsApp number.',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 32),
              if (!_otpSent) ...[
                BentoInput(
                  labelText: 'WhatsApp Phone Number',
                  hintText: 'e.g. +2348031234567',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  prefixIcon: const Icon(Icons.phone_rounded),
                ),
                const SizedBox(height: 24),
                GradientButton(
                  text: 'Request OTP via WhatsApp',
                  isLoading: authState.isLoading,
                  onPressed: _handleSendOtp,
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _bypassWithSandboxLogin,
                  child: Text(
                    'Sandbox Bypass: Sign In as ${_selectedRole.toUpperCase()}',
                    style: const TextStyle(color: BentoTheme.electricPurple, fontWeight: FontWeight.bold),
                  ),
                ),
              ] else ...[
                BentoInput(
                  labelText: 'Verification PIN',
                  hintText: '6-digit PIN',
                  controller: _pinController,
                  keyboardType: TextInputType.number,
                  prefixIcon: const Icon(Icons.lock_rounded),
                ),
                const SizedBox(height: 24),
                GradientButton(
                  text: 'Verify PIN',
                  isLoading: authState.isLoading,
                  onPressed: _handleVerifyOtp,
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _otpSent = false;
                    });
                  },
                  child: const Text('Back to phone entry'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
