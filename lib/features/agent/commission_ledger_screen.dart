import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class CommissionLedgerScreen extends ConsumerStatefulWidget {
  const CommissionLedgerScreen({super.key});

  @override
  ConsumerState<CommissionLedgerScreen> createState() => _CommissionLedgerScreenState();
}

class _CommissionLedgerScreenState extends ConsumerState<CommissionLedgerScreen> {
  final currencyFormatter = NumberFormat.currency(locale: 'en_NG', symbol: '₦');
  List<dynamic> _commissions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCommissions();
  }

  void _loadCommissions() async {
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/agent/commissions');
      setState(() {
        _commissions = response.data['commissions'];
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
        title: const Text('Commission Ledger'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _commissions.isEmpty
                ? const Center(child: Text('No commissions recorded in ledger.'))
                : ListView.separated(
                    padding: const EdgeInsets.all(24),
                    itemCount: _commissions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final comm = _commissions[index];
                      final amount = double.parse((comm['amount'] ?? 0.0).toString());
                      final status = comm['status'] ?? 'pending';
                      final isPaid = status == 'paid';
                      final propertyTitle = comm['lease']?['property']?['title'] ?? 'Listing Payout';

                      return BentoCard(
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: isPaid ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                              child: Icon(
                                isPaid ? Icons.check_circle_outline_rounded : Icons.pending_actions_rounded,
                                color: isPaid ? Colors.green : Colors.orange,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(propertyTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Text(
                                    status.toUpperCase(),
                                    style: TextStyle(
                                      color: isPaid ? Colors.green : Colors.orange,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              currencyFormatter.format(amount),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: isPaid ? Colors.green : Colors.orange,
                              ),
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
