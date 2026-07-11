import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DisputesScreen extends ConsumerStatefulWidget {
  const DisputesScreen({super.key});

  @override
  ConsumerState<DisputesScreen> createState() => _DisputesScreenState();
}

class _DisputesScreenState extends ConsumerState<DisputesScreen> {
  List<dynamic> _disputes = [];
  bool _isLoading = true;
  final TextEditingController _responseController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadDisputes();
  }

  void _loadDisputes() async {
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/landlord/disputes');
      setState(() {
        _disputes = response.data['disputes'];
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _handleResolve(int disputeId) async {
    final comment = _responseController.text;
    if (comment.isEmpty) return;

    try {
      final dio = ref.read(dioProvider);
      final response = await dio.post('/landlord/disputes/$disputeId/response', data: {
        'official_response': comment,
      });

      if (response.data['success'] == true) {
        _responseController.clear();
        _loadDisputes();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Dispute resolution logged successfully.')),
          );
        }
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Disputes Console'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _disputes.isEmpty
                ? const Center(child: Text('No active dispute records.'))
                : ListView.separated(
                    padding: const EdgeInsets.all(24),
                    itemCount: _disputes.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final dispute = _disputes[index];
                      final isResolved = dispute['status'] == 'resolved';
                      final reporter = dispute['user']?['full_name'] ?? 'User';

                      return BentoCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  dispute['subject'],
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                StatusBadge(
                                  text: dispute['status'].toString().toUpperCase(),
                                  color: isResolved ? Colors.green : BentoTheme.neonPink,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text('Reported by: $reporter', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            const SizedBox(height: 12),
                            Text(dispute['message'], style: const TextStyle(height: 1.4)),
                            if (dispute['official_response'] != null) ...[
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.0),
                                child: Divider(),
                              ),
                              const Text('Your Response', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              const SizedBox(height: 4),
                              Text(dispute['official_response'], style: const TextStyle(color: Colors.grey)),
                            ] else ...[
                              const SizedBox(height: 16),
                              BentoInput(
                                labelText: 'Resolution Response',
                                hintText: 'Type response comment',
                                controller: _responseController,
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: () => _handleResolve(dispute['id']),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: BentoTheme.electricPurple,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: const Text('Submit Resolution', style: TextStyle(color: Colors.white)),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
