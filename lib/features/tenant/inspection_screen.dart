import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/models/models.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TenantInspectionScreen extends ConsumerStatefulWidget {
  const TenantInspectionScreen({super.key});

  @override
  ConsumerState<TenantInspectionScreen> createState() => _TenantInspectionScreenState();
}

class _TenantInspectionScreenState extends ConsumerState<TenantInspectionScreen> {
  List<InspectionModel> _inspections = [];
  bool _isLoading = true;
  String? _escrowPin;

  @override
  void initState() {
    super.initState();
    _loadInspections();
  }

  void _loadInspections() async {
    try {
      final dio = ref.read(dioProvider);
      
      // Load inspections
      final response = await dio.get('/inspections');
      final data = response.data['data'] as List;

      // Fetch active release pin for the first lease if funded
      final leaseResponse = await dio.get('/leases');
      final leasesList = leaseResponse.data['data'] as List;
      
      if (leasesList.isNotEmpty) {
        final activeLeaseId = leasesList[0]['id'];
        final pinResponse = await dio.post('/leases/$activeLeaseId/generate-pin');
        if (pinResponse.data['success'] == true) {
          setState(() {
            _escrowPin = pinResponse.data['release_pin'];
          });
        }
      }

      setState(() {
        _inspections = data.map((json) => InspectionModel.fromJson(json)).toList();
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
        title: const Text('Live Inspection'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_escrowPin != null) ...[
                      BentoCard(
                        child: Column(
                          children: [
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.lock_open_rounded, color: BentoTheme.electricPurple),
                                SizedBox(width: 8),
                                Text(
                                  'Your Rent Escrow Release PIN',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              decoration: BoxDecoration(
                                color: BentoTheme.electricPurple.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _escrowPin!,
                                style: const TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 8,
                                  color: BentoTheme.electricPurple,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Only share this PIN with the agent/landlord when you are satisfied with the property inspection. Entering this code releases the rent payout.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                    Text(
                      'Inspection Tasks',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    if (_inspections.isEmpty)
                      const Expanded(
                        child: Center(
                          child: Text('No active inspections scheduled.'),
                        ),
                      )
                    else
                      Expanded(
                        child: ListView.separated(
                          itemCount: _inspections.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final inspection = _inspections[index];
                            final isCheckedIn = inspection.status == 'checked_in';

                            return BentoCard(
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: isCheckedIn ? Colors.orange.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                                    child: Icon(
                                      isCheckedIn ? Icons.location_on_rounded : Icons.calendar_month_rounded,
                                      color: isCheckedIn ? Colors.orange : Colors.green,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          inspection.propertyTitle,
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                          'Status: ${inspection.status.toUpperCase()}',
                                          style: TextStyle(
                                            color: isCheckedIn ? Colors.orange : Colors.green,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isCheckedIn)
                                    StatusBadge.warning('Agent Checked In')
                                  else
                                    Text(
                                      inspection.scheduledAt.split('T')[0],
                                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
