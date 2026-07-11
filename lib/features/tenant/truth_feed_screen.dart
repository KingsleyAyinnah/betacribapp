import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TruthFeedScreen extends ConsumerStatefulWidget {
  final int propertyId;

  const TruthFeedScreen({super.key, required this.propertyId});

  @override
  ConsumerState<TruthFeedScreen> createState() => _TruthFeedScreenState();
}

class _TruthFeedScreenState extends ConsumerState<TruthFeedScreen> {
  List<dynamic> _reviews = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  void _loadReviews() async {
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/properties/${widget.propertyId}/reviews');
      setState(() {
        _reviews = response.data['reviews'];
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
        title: const Text('Historical Truth Feed'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _reviews.isEmpty
                ? const Center(child: Text('No historical ratings recorded for this property.'))
                : ListView.separated(
                    padding: const EdgeInsets.all(24),
                    itemCount: _reviews.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final item = _reviews[index];
                      final tenantName = item['tenant']?['full_name'] ?? 'Verified Tenant';
                      final isVerified = item['is_verified'] ?? false;

                      return BentoCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  tenantName,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                if (isVerified)
                                  const Row(
                                    children: [
                                      Icon(Icons.verified_user_rounded, color: BentoTheme.electricPurple, size: 16),
                                      SizedBox(width: 4),
                                      Text(
                                        'Verified Lease',
                                        style: TextStyle(
                                            color: BentoTheme.electricPurple,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // sub-ratings grid
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _RatingChip(label: 'Light', score: item['rating_light']),
                                _RatingChip(label: 'Water', score: item['rating_water']),
                                _RatingChip(label: 'Security', score: item['rating_security']),
                                _RatingChip(label: 'Care', score: item['rating_maintenance']),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (item['comment'] != null)
                              Text(
                                '"${item['comment']}"',
                                style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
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

class _RatingChip extends StatelessWidget {
  final String label;
  final int score;

  const _RatingChip({required this.label, required this.score});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? Colors.grey[900] : Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: const TextStyle(fontSize: 11, color: Colors.grey)),
          Text('$score★', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
