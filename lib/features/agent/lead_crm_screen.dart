import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LeadCrmScreen extends ConsumerStatefulWidget {
  const LeadCrmScreen({super.key});

  @override
  ConsumerState<LeadCrmScreen> createState() => _LeadCrmScreenState();
}

class _LeadCrmScreenState extends ConsumerState<LeadCrmScreen> {
  List<dynamic> _leads = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCrmLeads();
  }

  void _loadCrmLeads() async {
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/agent/leads');
      setState(() {
        _leads = response.data['leads'];
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _updateLeadStatus(int leaseId, String newStatus) async {
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.patch('/agent/leads/$leaseId/status', data: {
        'status': newStatus,
      });

      if (response.data['success'] == true) {
        _loadCrmLeads();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Lead pipeline stage updated.')),
          );
        }
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leads Pipeline CRM'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _leads.isEmpty
                ? const Center(child: Text('No active leads in pipeline.'))
                : ListView.separated(
                    padding: const EdgeInsets.all(24),
                    itemCount: _leads.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final lead = _leads[index];
                      final tenantName = lead['tenant']?['full_name'] ?? 'Applicant';
                      final phone = lead['tenant']?['phone'] ?? '';
                      final propertyTitle = lead['property']?['title'] ?? 'Listing';
                      final status = lead['status'] ?? 'pending_payment';

                      return BentoCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(tenantName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                StatusBadge(
                                  text: status.replaceAll('_', ' ').toUpperCase(),
                                  color: status == 'funded'
                                      ? Colors.blue
                                      : (status == 'active' ? Colors.green : BentoTheme.neonPink),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text('Phone: $phone', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            const SizedBox(height: 12),
                            Text('Property: $propertyTitle', style: const TextStyle(fontWeight: FontWeight.w500)),
                            const SizedBox(height: 20),
                            // Quick Action Buttons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (status == 'funded')
                                  OutlinedButton(
                                    onPressed: () => _updateLeadStatus(lead['id'], 'active'),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: BentoTheme.electricPurple),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    child: const Text('Mark Active', style: TextStyle(color: BentoTheme.electricPurple)),
                                  ),
                                const SizedBox(width: 8),
                                OutlinedButton(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Calling $tenantName...')),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Colors.grey),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: const Text('Contact', style: TextStyle(color: Colors.grey)),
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
