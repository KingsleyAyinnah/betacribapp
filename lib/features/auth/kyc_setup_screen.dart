import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:betacrib_flutter/shared/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class KycSetupScreen extends ConsumerStatefulWidget {
  const KycSetupScreen({super.key});

  @override
  ConsumerState<KycSetupScreen> createState() => _KycSetupScreenState();
}

class _KycSetupScreenState extends ConsumerState<KycSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bvnController = TextEditingController();
  final TextEditingController _ninController = TextEditingController();
  bool _isUploading = false;
  String? _documentName;

  void _handlePickDocument() async {
    setState(() {
      _isUploading = true;
    });
    // Simulate picking/uploading document file
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _documentName = 'NIN_Document_Proof.pdf';
      _isUploading = false;
    });
  }

  void _handleSubmitKyc() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isUploading = true;
    });

    try {
      final dio = ref.read(dioProvider);
      final response = await dio.post('/kyc/submit', data: {
        'legal_name': _nameController.text,
        'bvn_number': _bvnController.text.isNotEmpty ? _bvnController.text : null,
        'nin_number': _ninController.text.isNotEmpty ? _ninController.text : null,
      });

      if (response.data['success'] == true) {
        // Refresh auth state profiles
        await ref.read(authProvider.notifier).fetchMe();
        if (mounted) {
          context.push('/pin-setup');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('KYC submission failed. Please try again.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KYC Profile Setup'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Verify Your Identity',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Compliance mandates identity checks. Enter your NIN or BVN for instant verification.',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 32),
                BentoInput(
                  labelText: 'Legal Full Name',
                  hintText: 'Enter name as it appears on documents',
                  controller: _nameController,
                  prefixIcon: const Icon(Icons.badge_rounded),
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Legal name is required';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                BentoInput(
                  labelText: 'BVN Number (Optional)',
                  hintText: '11-digit BVN',
                  controller: _bvnController,
                  keyboardType: TextInputType.number,
                  prefixIcon: const Icon(Icons.account_balance_wallet_rounded),
                  validator: (val) {
                    if (val != null && val.isNotEmpty && val.length != 11) {
                      return 'BVN must be 11 digits';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                BentoInput(
                  labelText: 'NIN Number (Optional)',
                  hintText: '11-digit NIN',
                  controller: _ninController,
                  keyboardType: TextInputType.number,
                  prefixIcon: const Icon(Icons.fingerprint_rounded),
                  validator: (val) {
                    if (val != null && val.isNotEmpty && val.length != 11) {
                      return 'NIN must be 11 digits';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                // Document upload box
                BentoCard(
                  onTap: _handlePickDocument,
                  child: Column(
                    children: [
                      const Icon(Icons.cloud_upload_outlined, size: 40, color: BentoTheme.electricPurple),
                      const SizedBox(height: 8),
                      Text(
                        _documentName ?? 'Upload Valid Government ID (PDF/JPG)',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Text(
                        'Supports NIN Slip, International Passport, Driver License',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                GradientButton(
                  text: 'Submit KYC Verification',
                  isLoading: _isUploading,
                  onPressed: _handleSubmitKyc,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
