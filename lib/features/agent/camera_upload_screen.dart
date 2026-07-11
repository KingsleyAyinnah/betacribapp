import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:betacrib_flutter/shared/models/models.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CameraUploadScreen extends ConsumerStatefulWidget {
  const CameraUploadScreen({super.key});

  @override
  ConsumerState<CameraUploadScreen> createState() => _CameraUploadScreenState();
}

class _CameraUploadScreenState extends ConsumerState<CameraUploadScreen> {
  List<PropertyModel> _properties = [];
  PropertyModel? _selectedProperty;
  bool _isLoading = true;
  bool _isUploading = false;
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    _loadAgentProperties();
  }

  void _loadAgentProperties() async {
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get('/agent/portfolio');
      final data = response.data['data'] as List;
      
      setState(() {
        _properties = data.map((json) => PropertyModel.fromJson(json)).toList();
        if (_properties.isNotEmpty) {
          _selectedProperty = _properties[0];
        }
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _handleSimulatedCameraCapture() async {
    setState(() {
      _isUploading = true;
    });
    // Simulate camera capture and upload
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _photoPath = 'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=800&q=80';
      _isUploading = false;
    });
  }

  void _handleUploadToProperty() async {
    if (_selectedProperty == null || _photoPath == null) return;

    setState(() {
      _isUploading = true;
    });

    try {
      final dio = ref.read(dioProvider);
      
      // Call mock uploader / camera-upload
      final response = await dio.post('/agent/listings/${_selectedProperty!.id}/camera-upload', data: {
        'photo_url': _photoPath,
      });

      if (response.data['success'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Verification photo added to property media registry.')),
        );
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to link camera capture.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Camera Upload'),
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
                        });
                      },
                      decoration: const InputDecoration(border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 32),
                    // Camera viewfinder preview card
                    Expanded(
                      child: BentoCard(
                        onTap: _handleSimulatedCameraCapture,
                        child: _photoPath != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(_photoPath!, fit: BoxFit.cover, width: double.infinity),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.camera_alt_rounded, size: 60, color: BentoTheme.electricPurple),
                                  SizedBox(height: 12),
                                  Text(
                                    'Activate Camera Capture',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                  Text(
                                    'Secure instant upload proof tags',
                                    style: TextStyle(color: Colors.grey, fontSize: 12),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    GradientButton(
                      text: 'Link & Upload Picture',
                      isLoading: _isUploading,
                      onPressed: _photoPath != null ? _handleUploadToProperty : () {},
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
