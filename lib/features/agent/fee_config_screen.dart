import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/models/models.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FeeConfigScreen extends ConsumerStatefulWidget {
  const FeeConfigScreen({super.key});

  @override
  ConsumerState<FeeConfigScreen> createState() => _FeeConfigScreenState();
}

class _FeeConfigScreenState extends ConsumerState<FeeConfigScreen> {
  List<PropertyModel> _properties = [];
  PropertyModel? _selectedProperty;
  final TextEditingController _feeController = TextEditingController();
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadAgentPortfolio();
  }

  void _loadAgentPortfolio() async {
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/agent/portfolio');
      final data = response.data['data'] as List;

      setState(() {
        _properties = data.map((json) => PropertyModel.fromJson(json)).toList();
        if (_properties.isNotEmpty) {
          _selectedProperty = _properties[0];
          _feeController.text = _selectedProperty!.agentFeePercent.toString();
        }
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _handleSaveFee() async {
    if (_selectedProperty == null) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final dio = ref.read(dioProvider);
      final response = await dio.post(
        '/agent/listings/${_selectedProperty!.id}/fee-config',
        data: {'agent_fee_percent': double.parse(_feeController.text)},
      );

      if (response.data['success'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Agent commission split configured successfully.')),
        );
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update fee configuration.')),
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
        title: const Text('Fee Configuration'),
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
                    Text('Select Listing', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<PropertyModel>(
                      value: _selectedProperty,
                      items: _properties
                          .map((p) => DropdownMenuItem(
                                value: p,
                                child: Text(p.title, overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedProperty = val;
                          if (val != null) {
                            _feeController.text = val.agentFeePercent.toString();
                          }
                        });
                      },
                      decoration: const InputDecoration(border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 32),
                    Text('Agency Commission %', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    BentoInput(
                      labelText: 'Agent Fee Percent',
                      hintText: 'e.g. 5.0 or 10.0',
                      controller: _feeController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      prefixIcon: const Icon(Icons.percent_rounded),
                    ),
                    const Spacer(),
                    GradientButton(
                      text: 'Save Configuration',
                      isLoading: _isSaving,
                      onPressed: _handleSaveFee,
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
