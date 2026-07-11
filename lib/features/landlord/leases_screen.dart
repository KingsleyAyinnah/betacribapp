import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class LandlordLeasesScreen extends ConsumerStatefulWidget {
  const LandlordLeasesScreen({super.key});

  @override
  ConsumerState<LandlordLeasesScreen> createState() => _LandlordLeasesScreenState();
}

class _LandlordLeasesScreenState extends ConsumerState<LandlordLeasesScreen> {
  final currencyFormatter = NumberFormat.currency(locale: 'en_NG', symbol: '₦');
  List<dynamic> _leases = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLandlordLeases();
  }

  void _loadLandlordLeases() async {
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/landlord/leases');
      setState(() {
        _leases = response.data['leases'];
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Managed Leases'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _leases.isEmpty
                ? const Center(child: Text('No active tenancies managed.'))
                : ListView.separated(
                    padding: const EdgeInsets.all(24),
                    itemCount: _leases.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final lease = _leases[index];
                      final tenantName = lease['tenant']?['full_name'] ?? 'Tenant';
                      final propertyTitle = lease['property']?['title'] ?? 'Listing';
                      final rent = double.parse((lease['rent_amount'] ?? 0.0).toString());
                      final status = lease['status'] ?? 'draft';

                      return BentoCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  tenantName,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                ),
                                StatusBadge(
                                  text: status.toUpperCase(),
                                  color: status == 'active' ? Colors.green : BentoTheme.electricPurple,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(propertyTitle, style: const TextStyle(color: Colors.grey)),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Lease Period', style: TextStyle(color: Colors.grey, fontSize: 11)),
                                    Text('${lease['start_date']} to ${lease['end_date']}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    const Text('Annual Rent', style: TextStyle(color: Colors.grey, fontSize: 11)),
                                    Text(currencyFormatter.format(rent), style: const TextStyle(fontWeight: FontWeight.bold, color: BentoTheme.electricPurple)),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
