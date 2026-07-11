import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/models/models.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:betacrib_flutter/shared/providers/wallet_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final currencyFormatter = NumberFormat.currency(locale: 'en_NG', symbol: '₦');
  PropertyModel? _property;
  bool _isLoading = true;
  bool _isProcessing = false;
  final TextEditingController _pinController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProperty();
  }

  void _loadProperty() async {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final uri = GoRouterState.of(context).uri;
      final propId = uri.queryParameters['propertyId'];
      if (propId != null) {
        try {
          final dio = ref.read(dioProvider);
          final response = await dio.get('/properties/$propId');
          setState(() {
            _property = PropertyModel.fromJson(response.data['data']);
            _isLoading = false;
          });
        } catch (_) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    });
  }

  void _handlePayRent() async {
    if (_property == null) return;
    final prop = _property!;

    // Prompt for PIN validation dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter Wallet PIN'),
        content: BentoInput(
          labelText: 'Transaction PIN',
          hintText: 'Enter 6-digit PIN',
          controller: _pinController,
          obscureText: true,
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              _executePaymentFlow(prop, _pinController.text);
            },
            child: const Text('Authorize Lock'),
          )
        ],
      ),
    );
  }

  void _executePaymentFlow(PropertyModel prop, String pin) async {
    setState(() {
      _isProcessing = true;
    });

    try {
      final dio = ref.read(dioProvider);

      // 1. Verify PIN
      final pinResponse = await dio.post('/wallet/verify-pin', data: {'pin': pin});
      if (pinResponse.data['success'] != true) {
        throw Exception('Invalid transaction PIN.');
      }

      // 2. Register Lease
      final leaseResponse = await dio.post('/leases', data: {
        'property_id': prop.id,
        'start_date': DateTime.now().toString().split(' ')[0],
        'end_date': DateTime.now().add(const Duration(days: 365)).toString().split(' ')[0],
      });

      final leaseId = leaseResponse.data['lease']['id'];

      // 3. Fund Escrow & Caution
      await dio.post('/leases/$leaseId/fund-escrow');

      // Refresh balances
      await ref.read(walletProvider.notifier).fetchWallet();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rent and caution deposits locked in escrow successfully.')),
        );
        context.go('/tenant/my-crib');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_property == null) {
      return const Scaffold(body: Center(child: Text('Checkout items empty.')));
    }

    final prop = _property!;
    final total = prop.rentAmount + prop.cautionDeposit;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout Summary'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Transparent Move-In Cost',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              BentoCard(
                child: Column(
                  children: [
                    _RowItem(label: 'Annual rent', value: currencyFormatter.format(prop.rentAmount)),
                    const SizedBox(height: 12),
                    _RowItem(label: 'Caution deposit (Refundable)', value: currencyFormatter.format(prop.cautionDeposit)),
                    const SizedBox(height: 12),
                    const _RowItem(label: 'Agency service fee', value: '₦0.00 (Paid by landlord)'),
                    const SizedBox(height: 12),
                    const _RowItem(label: 'Utility service charge', value: '₦0.00'),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(),
                    ),
                    _RowItem(
                      label: 'Total Locked in Escrow',
                      value: currencyFormatter.format(total),
                      isBold: true,
                      color: BentoTheme.electricPurple,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              const Row(
                children: [
                  Icon(Icons.shield_rounded, color: BentoTheme.electricPurple),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your funds are protected. Rent is held in escrow until check-in and PIN release verification.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              GradientButton(
                text: 'Fund Escrow & Pay',
                isLoading: _isProcessing,
                onPressed: _handlePayRent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? color;

  const _RowItem({required this.label, required this.value, this.isBold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: isBold ? null : Colors.grey, fontWeight: isBold ? FontWeight.bold : null)),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}
