import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CautionResolutionScreen extends ConsumerStatefulWidget {
  const CautionResolutionScreen({super.key});

  @override
  ConsumerState<CautionResolutionScreen> createState() => _CautionResolutionScreenState();
}

class _CautionResolutionScreenState extends ConsumerState<CautionResolutionScreen> {
  List<dynamic> _endedLeases = [];
  dynamic _selectedLease;
  final TextEditingController _claimController = TextEditingController();
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadEndedLeases();
  }

  void _loadEndedLeases() async {
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/landlord/leases');
      final data = response.data['leases'] as List;

      setState(() {
        _endedLeases = data; // Sandbox will show active/ended leases for demo
        if (_endedLeases.isNotEmpty) {
          _selectedLease = _endedLeases[0];
          _claimController.text = '0.00';
        }
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _handleResolve() async {
    if (_selectedLease == null) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final dio = ref.read(dioProvider);
      final response = await dio.post('/landlord/caution-resolution', data: {
        'lease_id': _selectedLease['id'],
        'payout_to_landlord': double.parse(_claimController.text),
      });

      if (response.data['success'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Caution deposit resolved. Splits processed.')),
        );
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to resolve caution deposit.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Caution Resolution'),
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
                    Text('Select Ended Tenancy', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    if (_endedLeases.isEmpty)
                      const Expanded(
                        child: Center(
                          child: Text('No ended leases requiring caution resolutions.'),
                        ),
                      )
                    else ...[
                      DropdownButtonFormField<dynamic>(
                        value: _selectedLease,
                        items: _endedLeases
                            .map((l) => DropdownMenuItem(
                                  value: l,
                                  child: Text('${l['tenant']['full_name']} - ${l['property']['title']}', overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedLease = val;
                          });
                        },
                        decoration: const InputDecoration(border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 32),
                      Text('Enter Damage Claims Payout', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      const Text(
                        'Specify the caution amount to claim for property repairs. The remainder will be refunded to the tenant.',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      const SizedBox(height: 16),
                      BentoInput(
                        labelText: 'Landlord Claim Amount (₦)',
                        hintText: 'e.g. 150000.00',
                        controller: _claimController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        prefixIcon: const Icon(Icons.handyman_rounded),
                      ),
                      const Spacer(),
                      GradientButton(
                        text: 'Resolve Caution Split Payout',
                        isLoading: _isSaving,
                        onPressed: _handleResolve,
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}
