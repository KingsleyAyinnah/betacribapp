import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/models/models.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class PropertyDetailScreen extends ConsumerStatefulWidget {
  final int propertyId;

  const PropertyDetailScreen({super.key, required this.propertyId});

  @override
  ConsumerState<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends ConsumerState<PropertyDetailScreen> {
  final currencyFormatter = NumberFormat.currency(locale: 'en_NG', symbol: '₦');
  PropertyModel? _property;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPropertyDetail();
  }

  void _loadPropertyDetail() async {
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/properties/${widget.propertyId}');
      setState(() {
        _property = PropertyModel.fromJson(response.data['data']);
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
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_property == null) {
      return const Scaffold(body: Center(child: Text('Property not found.')));
    }

    final prop = _property!;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Image header
            Stack(
              children: [
                Image.network(
                  prop.primaryImageUrl ??
                      'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?auto=format&fit=crop&w=800&q=80',
                  height: 350,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  top: 50,
                  left: 20,
                  child: CircleAvatar(
                    backgroundColor: Colors.black45,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                      onPressed: () => context.pop(),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Title and Price
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(prop.title, style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 24)),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.location_on_rounded, size: 16, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text('${prop.address}, ${prop.city}', style: const TextStyle(color: Colors.grey)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      BentoCard(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Text(
                          currencyFormatter.format(prop.rentAmount),
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: BentoTheme.electricPurple),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Bento Grid Specifications (Light, Water, Security, Maintenance)
                  Text('Utility & Security Truth Audit', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.5,
                    children: [
                      BentoCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.lightbulb_rounded, color: Colors.amber, size: 16),
                                SizedBox(width: 4),
                                Text('Power Stability', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                            const Spacer(),
                            Text('${(prop.verifiedScore / 20).toStringAsFixed(1)} / 5.0', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      BentoCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.water_drop_rounded, color: Colors.blue, size: 16),
                                SizedBox(width: 4),
                                Text('Water Running', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                            const Spacer(),
                            Text('${(prop.verifiedScore / 20).toStringAsFixed(1)} / 5.0', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      BentoCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.shield_rounded, color: Colors.green, size: 16),
                                SizedBox(width: 4),
                                Text('Estate Security', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                            const Spacer(),
                            Text('${(prop.verifiedScore / 20).toStringAsFixed(1)} / 5.0', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      BentoCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.star_rounded, color: BentoTheme.electricPurple, size: 16),
                                SizedBox(width: 4),
                                Text('Trust Score', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                            const Spacer(),
                            Text('${prop.verifiedScore}%', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: BentoTheme.electricPurple)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('Description', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(prop.description, style: const TextStyle(height: 1.5)),
                  const SizedBox(height: 32),
                  // CTA Actions
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            context.push('/tenant/property/${prop.id}/reviews');
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: BentoTheme.electricPurple),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            minimumSize: const Size.fromHeight(56),
                          ),
                          child: const Text('Truth History', style: TextStyle(color: BentoTheme.electricPurple, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: GradientButton(
                          text: 'Checkout & Rent',
                          onPressed: () {
                            // Save property ID into memory or state before checkout
                            context.push('/tenant/checkout?propertyId=${prop.id}');
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
