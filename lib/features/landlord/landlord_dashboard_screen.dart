import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class LandlordDashboardScreen extends ConsumerStatefulWidget {
  const LandlordDashboardScreen({super.key});

  @override
  ConsumerState<LandlordDashboardScreen> createState() => _LandlordDashboardScreenState();
}

class _LandlordDashboardScreenState extends ConsumerState<LandlordDashboardScreen> {
  final currencyFormatter = NumberFormat.currency(locale: 'en_NG', symbol: '₦');
  double _portfolioValue = 0.00;
  int _activeLeases = 0;
  int _openDisputes = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardStats();
  }

  void _loadDashboardStats() async {
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/landlord/dashboard');
      if (response.data['success'] == true) {
        final stats = response.data['stats'];
        setState(() {
          _portfolioValue = double.parse((stats['portfolio_value'] ?? 0.0).toString());
          _activeLeases = stats['active_leases_count'] ?? 0;
          _openDisputes = stats['open_disputes_count'] ?? 0;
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
        title: const Text('Landlord Executive'),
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
                    // Portfolio Stats Grid
                    BentoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Estimated Portfolio Value', style: TextStyle(color: Colors.grey, fontSize: 14)),
                          const SizedBox(height: 4),
                          Text(
                            currencyFormatter.format(_portfolioValue),
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: BentoTheme.electricPurple),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: BentoCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Active Leases', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                const SizedBox(height: 8),
                                Text('$_activeLeases', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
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
                                const Text('Open Disputes', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                const SizedBox(height: 8),
                                Text(
                                  '$_openDisputes',
                                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: BentoTheme.neonPink),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    // Command shortcuts list
                    Text('PMS Operations', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    ListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _LandlordActionItem(
                          icon: Icons.search_rounded,
                          title: 'Tenant Scorecard Screening',
                          subtitle: 'Screen tenant trust and utility history',
                          onTap: () => context.push('/landlord/scoreboard'),
                        ),
                        const SizedBox(height: 12),
                        _LandlordActionItem(
                          icon: Icons.calendar_month_rounded,
                          title: 'Active Leases & Reminders',
                          subtitle: 'Track leases lifecycle and reminders',
                          onTap: () => context.push('/landlord/leases'),
                        ),
                        const SizedBox(height: 12),
                        _LandlordActionItem(
                          icon: Icons.gavel_rounded,
                          title: 'Disputes Console',
                          subtitle: 'Review tenant complaints and file responses',
                          onTap: () => context.push('/landlord/disputes'),
                        ),
                        const SizedBox(height: 12),
                        _LandlordActionItem(
                          icon: Icons.published_with_changes_rounded,
                          title: 'Caution Resolution Claims',
                          subtitle: 'Release caution deposits or claim damages',
                          onTap: () => context.push('/landlord/caution-resolution'),
                        ),
                        const SizedBox(height: 12),
                        _LandlordActionItem(
                          icon: Icons.star_outline_rounded,
                          title: 'Rate Past Tenants',
                          subtitle: 'Rate punctuality and care on check-out',
                          onTap: () => context.push('/landlord/rate-tenant'),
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

class _LandlordActionItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _LandlordActionItem({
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
            backgroundColor: BentoTheme.neonPink.withOpacity(0.1),
            child: Icon(icon, color: BentoTheme.neonPink),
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
