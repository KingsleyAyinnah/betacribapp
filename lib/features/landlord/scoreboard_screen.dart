import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ScoreboardScreen extends ConsumerStatefulWidget {
  const ScoreboardScreen({super.key});

  @override
  ConsumerState<ScoreboardScreen> createState() => _ScoreboardScreenState();
}

class _ScoreboardScreenState extends ConsumerState<ScoreboardScreen> {
  final TextEditingController _phoneController = TextEditingController();
  dynamic _scorecard;
  bool _isLoading = false;

  void _handleLookup() async {
    final phone = _phoneController.text;
    if (phone.isEmpty) return;

    setState(() {
      _isLoading = true;
      _scorecard = null;
    });

    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/landlord/tenants/score', queryParameters: {'phone': phone});
      setState(() {
        _scorecard = response.data['scorecard'];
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
        title: const Text('Tenant Scorecard'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Search Tenant', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              BentoCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    const Icon(Icons.phone_rounded, color: Colors.grey),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          hintText: 'Enter phone e.g. +2348000000004',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _handleLookup,
                      icon: const Icon(Icons.search_rounded, color: BentoTheme.neonPink),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else if (_scorecard != null) ...[
                Text('Screening Results', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                BentoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ScoreRow(label: 'Punctuality', score: double.parse((_scorecard['punctuality_score'] ?? 5.0).toString())),
                      const SizedBox(height: 16),
                      _ScoreRow(label: 'Unit Care', score: double.parse((_scorecard['care_score'] ?? 5.0).toString())),
                      const SizedBox(height: 16),
                      _ScoreRow(label: 'Overall Trust', score: double.parse((_scorecard['trust_score'] ?? 5.0).toString())),
                      const Divider(height: 32),
                      const Text('Historical Auditor Remarks', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(
                        _scorecard['notes'] ?? 'No damage files logged. Pristine utility checks.',
                        style: const TextStyle(color: Colors.grey, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final String label;
  final double score;

  const _ScoreRow({required this.label, required this.score});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16)),
        Row(
          children: List.generate(
            5,
            (index) => Icon(
              index < score.floor() ? Icons.star_rounded : Icons.star_outline_rounded,
              color: Colors.amber,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}
