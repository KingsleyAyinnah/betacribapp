import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RateTenantScreen extends ConsumerStatefulWidget {
  const RateTenantScreen({super.key});

  @override
  ConsumerState<RateTenantScreen> createState() => _RateTenantScreenState();
}

class _RateTenantScreenState extends ConsumerState<RateTenantScreen> {
  List<dynamic> _leases = [];
  dynamic _selectedLease;
  double _punctuality = 5.0;
  double _care = 5.0;
  double _trust = 5.0;
  final TextEditingController _notesController = TextEditingController();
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
      setState(() {
        _leases = response.data['leases'];
        if (_leases.isNotEmpty) {
          _selectedLease = _leases[0];
        }
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _handleSubmitRating() async {
    if (_selectedLease == null) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final dio = ref.read(dioProvider);
      final response = await dio.post(
        '/landlord/reviews/${_selectedLease['id']}/rate-tenant',
        data: {
          'punctuality_score': _punctuality,
          'care_score': _care,
          'trust_score': _trust,
          'notes': _notesController.text,
        },
      );

      if (response.data['success'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tenant rated successfully. Scorecard updated.')),
        );
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to submit tenant rating.')),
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
        title: const Text('Rate Tenant'),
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
                    Text('Select Tenant Tenancy', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    if (_leases.isEmpty)
                      const Expanded(
                        child: Center(
                          child: Text('No leases recorded to rate.'),
                        ),
                      )
                    else ...[
                      DropdownButtonFormField<dynamic>(
                        value: _selectedLease,
                        items: _leases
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
                      _StarRatingSelector(
                        label: 'Punctuality Rating',
                        score: _punctuality,
                        onChanged: (val) => setState(() => _punctuality = val),
                      ),
                      const SizedBox(height: 16),
                      _StarRatingSelector(
                        label: 'Unit Care Rating',
                        score: _care,
                        onChanged: (val) => setState(() => _care = val),
                      ),
                      const SizedBox(height: 16),
                      _StarRatingSelector(
                        label: 'Overall Trust Score',
                        score: _trust,
                        onChanged: (val) => setState(() => _trust = val),
                      ),
                      const SizedBox(height: 24),
                      BentoInput(
                        labelText: 'Behavioral Auditor Notes',
                        hintText: 'Enter notes detailing lease completion checks',
                        controller: _notesController,
                      ),
                      const Spacer(),
                      GradientButton(
                        text: 'Submit Scorecard Rating',
                        isLoading: _isSaving,
                        onPressed: _handleSubmitRating,
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}

class _StarRatingSelector extends StatelessWidget {
  final String label;
  final double score;
  final ValueChanged<double> onChanged;

  const _StarRatingSelector({
    required this.label,
    required this.score,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        Row(
          children: List.generate(
            5,
            (index) => IconButton(
              icon: Icon(
                index < score.floor() ? Icons.star_rounded : Icons.star_outline_rounded,
                color: Colors.amber,
                size: 32,
              ),
              onPressed: () => onChanged(index + 1.0),
            ),
          ),
        ),
      ],
    );
  }
}
