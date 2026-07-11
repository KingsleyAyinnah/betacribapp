import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class AgentDashboardScreen extends ConsumerStatefulWidget {
  const AgentDashboardScreen({super.key});

  @override
  ConsumerState<AgentDashboardScreen> createState() => _AgentDashboardScreenState();
}

class _AgentDashboardScreenState extends ConsumerState<AgentDashboardScreen> {
  final currencyFormatter = NumberFormat.currency(locale: 'en_NG', symbol: '₦');
  int _activeListings = 0;
  double _commissionsEarned = 0.00;
  int _pendingInspections = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardStats();
  }

  void _loadDashboardStats() async {
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/agent/dashboard');
      if (response.data['success'] == true) {
        final stats = response.data['stats'];
        setState(() {
          _activeListings = stats['active_listings'] ?? 0;
          _commissionsEarned = double.parse((stats['total_commission_earned'] ?? 0.0).toString());
          _pendingInspections = stats['pending_inspections'] ?? 0;
          _isLoading = false;
        });
      }
    } catch (_) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agent Command'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Stats grid
                    Row(
                      children: [
                        Expanded(
                          child: BentoCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Managed Listings', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                const SizedBox(height: 8),
                                Text('$_activeListings', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: BentoCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Inspections Active', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                const SizedBox(height: 8),
                                Text(
                                  '$_pendingInspections',
                                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: BentoTheme.neonPink),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Commissions earned card
                    BentoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Commissions Earned', style: TextStyle(color: Colors.grey, fontSize: 14)),
                          const SizedBox(height: 4),
                          Text(
                            currencyFormatter.format(_commissionsEarned),
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Command shortcuts list
                    Text('Agent Operations', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    ListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _AgentActionItem(
                          icon: Icons.qr_code_scanner_rounded,
                          title: 'Enter Verification PIN',
                          subtitle: 'Verify check-in and release escrow',
                          onTap: () => context.push('/agent/pin-verify'),
                        ),
                        const SizedBox(height: 12),
                        _AgentActionItem(
                          icon: Icons.camera_alt_rounded,
                          title: 'Secure Camera Upload',
                          subtitle: 'Add property photo attachments',
                          onTap: () => context.push('/agent/camera-upload'),
                        ),
                        const SizedBox(height: 12),
                        _AgentActionItem(
                          icon: Icons.settings_suggest_rounded,
                          title: 'Configure Property Fees',
                          subtitle: 'Dynamically configure agency commissions',
                          onTap: () => context.push('/agent/fee-config'),
                        ),
                        const SizedBox(height: 12),
                        _AgentActionItem(
                          icon: Icons.people_outline_rounded,
                          title: 'Leads CRM Pipeline',
                          subtitle: 'Verify applicant leases and track pipelines',
                          onTap: () => context.push('/agent/crm'),
                        ),
                        const SizedBox(height: 12),
                        _AgentActionItem(
                          icon: Icons.payments_outlined,
                          title: 'Commissions Ledger',
                          subtitle: 'Audit paid and pending commissions',
                          onTap: () => context.push('/agent/commissions'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _AgentActionItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AgentActionItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: BentoTheme.electricPurple.withOpacity(0.1),
            child: Icon(icon, color: BentoTheme.electricPurple),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Colors.grey),
        ],
      ),
    );
  }
}
