import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/models/models.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MyCribScreen extends ConsumerStatefulWidget {
  const MyCribScreen({super.key});

  @override
  ConsumerState<MyCribScreen> createState() => _MyCribScreenState();
}

class _MyCribScreenState extends ConsumerState<MyCribScreen> {
  LeaseModel? _activeLease;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadActiveLease();
  }

  void _loadActiveLease() async {
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/leases');
      final data = response.data['data'] as List;

      if (data.isNotEmpty) {
        setState(() {
          _activeLease = LeaseModel.fromJson(data[0]);
        });
      }
      setState(() {
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Crib'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_activeLease == null) ...[
                BentoCard(
                  child: Column(
                    children: [
                      const Icon(Icons.home_work_rounded, size: 60, color: Colors.grey),
                      const SizedBox(height: 12),
                      const Text(
                        'No Active Tenancy',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Find your next dream home and secure it with rent escrow protection.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      GradientButton(
                        text: 'Browse Listings',
                        onPressed: () {
                          context.go('/tenant/discovery');
                        },
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Active Crib Info Card
                BentoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const StatusBadge(text: 'Active Lease', color: BentoTheme.electricPurple),
                          Text(
                            'Expires: ${_activeLease!.endDate}',
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _activeLease!.property.title,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on_rounded, size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            _activeLease!.property.address,
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Quick commands Grid
                Text('Commands', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.4,
                  children: [
                    BentoCard(
                      onTap: () => context.push('/wallet-dashboard'),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.account_balance_wallet_rounded, color: BentoTheme.electricPurple, size: 28),
                          Spacer(),
                          Text('My Wallet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        ],
                      ),
                    ),
                    BentoCard(
                      onTap: () => context.push('/tenant/inspection'),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.qr_code_scanner_rounded, color: BentoTheme.neonPink, size: 28),
                          Spacer(),
                          Text('Live Inspection', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        ],
                      ),
                    ),
                    BentoCard(
                      onTap: () {
                        // Quick check-out action
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Checkout file logged. Landlord has been notified.')),
                        );
                      },
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.exit_to_app_rounded, color: Colors.redAccent, size: 28),
                          Spacer(),
                          Text('Move Out', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        ],
                      ),
                    ),
                    BentoCard(
                      onTap: () {
                        // File maintenance ticket mock
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Maintenance ticket filed successfully.')),
                        );
                      },
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.construction_rounded, color: Colors.amber, size: 28),
                          Spacer(),
                          Text('Maintenance', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
