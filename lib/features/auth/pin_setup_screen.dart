import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/providers/auth_provider.dart';
import 'package:betacrib_flutter/shared/providers/wallet_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';

class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key});

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  final TextEditingController _pinController = TextEditingController();
  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _biometricsSupported = false;
  bool _biometricsEnabled = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  void _checkBiometrics() async {
    try {
      final isSupported = await _localAuth.isDeviceSupported();
      setState(() {
        _biometricsSupported = isSupported;
      });
    } catch (_) {}
  }

  void _toggleBiometrics(bool enabled) async {
    if (!enabled) {
      setState(() {
        _biometricsEnabled = false;
      });
      return;
    }

    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Enable biometrics to secure your BetaCrib wallet',
        options: const AuthenticationOptions(biometricOnly: true),
      );

      if (authenticated) {
        setState(() {
          _biometricsEnabled = true;
        });
      }
    } catch (_) {}
  }

  void _handleSaveConfig() async {
    final pin = _pinController.text;
    if (pin.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN must be exactly 6 digits.')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final success = await ref.read(walletProvider.notifier).setTransactionPin(pin);

    setState(() {
      _isSaving = false;
    });

    if (success) {
      final user = ref.read(authProvider).user;
      if (user != null) {
        _navigateByRole(user.role.name);
      } else {
        context.go('/');
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to set transaction PIN.')),
      );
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wallet Security'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Secure Your Wallet',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Configure a secure transaction PIN to authorize escrow releases, cautions, and withdrawals.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 32),
              BentoInput(
                labelText: '6-Digit Transaction PIN',
                hintText: 'Enter a numeric passcode',
                controller: _pinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.password_rounded),
              ),
              const SizedBox(height: 24),
              if (_biometricsSupported) ...[
                BentoCard(
                  child: Row(
                    children: [
                      const Icon(Icons.fingerprint_rounded, size: 32, color: BentoTheme.electricPurple),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Biometric Authentication',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text('Unlock details using Face ID or Fingerprint'),
                          ],
                        ),
                      ),
                      Switch(
                        value: _biometricsEnabled,
                        onChanged: _toggleBiometrics,
                        activeColor: BentoTheme.electricPurple,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
              const Spacer(),
              GradientButton(
                text: 'Configure & Complete Setup',
                isLoading: _isSaving,
                onPressed: _handleSaveConfig,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
