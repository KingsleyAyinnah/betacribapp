import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/models/models.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PinReceiverScreen extends ConsumerStatefulWidget {
  const PinReceiverScreen({super.key});

  @override
  ConsumerState<PinReceiverScreen> createState() => _PinReceiverScreenState();
}

class _PinReceiverScreenState extends ConsumerState<PinReceiverScreen> {
  List<InspectionModel> _inspections = [];
  InspectionModel? _selectedInspection;
  final TextEditingController _pinController = TextEditingController();
  bool _isLoading = true;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _loadCheckedInInspections();
  }

  void _loadCheckedInInspections() async {
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/inspections');
      final data = response.data['data'] as List;

      setState(() {
        _inspections = data
            .map((json) => InspectionModel.fromJson(json))
            .where((ins) => ins.status == 'checked_in' || ins.status == 'scheduled')
            .toList();

        if (_inspections.isNotEmpty) {
          _selectedInspection = _inspections[0];
        }
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _handleVerifyRelease() async {
    if (_selectedInspection == null || _pinController.text.length != 6) return;

    setState(() {
      _isVerifying = true;
    });

    try {
      final dio = ref.read(dioProvider);
      final response = await dio.post(
        '/inspections/${_selectedInspection!.id}/verify-pin',
        data: {'pin': _pinController.text},
      );

      if (response.data['success'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PIN verified. Rent escrow payout split successfully completed.')),
        );
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid PIN or Verification failure.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isVerifying = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PIN Verification Receiver'),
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
                    Text('Select Active Inspection', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    if (_inspections.isEmpty)
                      const Expanded(
                        child: Center(
                          child: Text('No properties checked-in or awaiting check-in verification.'),
                        ),
                      )
                    else ...[
                      DropdownButtonFormField<InspectionModel>(
                        value: _selectedInspection,
                        items: _inspections
                            .map((ins) => DropdownMenuItem(
                                  value: ins,
                                  child: Text(ins.propertyTitle, overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedInspection = val;
                          });
                        },
                        decoration: const InputDecoration(border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 32),
                      Text('Enter Tenant Release PIN', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      const Text(
                        'Input the 6-digit confirmation key provided by the tenant after successful inspection check.',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      const SizedBox(height: 16),
                      BentoInput(
                        labelText: 'Escrow Release PIN',
                        hintText: '6-digit PIN',
                        controller: _pinController,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        prefixIcon: const Icon(Icons.lock_open_rounded),
                      ),
                      const Spacer(),
                      GradientButton(
                        text: 'Verify PIN & Release Funds',
                        isLoading: _isVerifying,
                        onPressed: _handleVerifyRelease,
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}
