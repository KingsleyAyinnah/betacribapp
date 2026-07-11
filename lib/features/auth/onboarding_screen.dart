import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<Map<String, String>> _onboardingData = [
    {
      'title': 'Ultra-Premium Rentals',
      'desc': 'Discover vetted premium properties across Nigeria with guaranteed truth transparency.',
    },
    {
      'title': 'Rent Escrow Protection',
      'desc': 'Fund your rent securely. Funds are only released after live inspections and PIN verification.',
    },
    {
      'title': 'Bento-Grade Property CRM',
      'desc': 'Direct property PMS for landlords and CRM command pipeline for agents.',
    }
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Brand logo header
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) => BentoTheme.brandGradient.createShader(bounds),
                    child: const Text(
                      'BetaCrib',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              // Carousel Section inside a Bento Card
              Expanded(
                flex: 4,
                child: BentoCard(
                  child: Column(
                    children: [
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          onPageChanged: (index) {
                            setState(() {
                              _currentIndex = index;
                            });
                          },
                          itemCount: _onboardingData.length,
                          itemBuilder: (context, index) {
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ShaderMask(
                                  shaderCallback: (bounds) => BentoTheme.brandGradient.createShader(bounds),
                                  child: Icon(
                                    index == 0
                                        ? Icons.home_work_rounded
                                        : index == 1
                                            ? Icons.shield_rounded
                                            : Icons.space_dashboard_rounded,
                                    size: 80,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  _onboardingData[index]['title']!,
                                  style: Theme.of(context).textTheme.titleLarge,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _onboardingData[index]['desc']!,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      // Indicators
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _onboardingData.length,
                          (index) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: _currentIndex == index ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _currentIndex == index
                                  ? BentoTheme.electricPurple
                                  : (isDark ? Colors.grey[700] : Colors.grey[300]),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              GradientButton(
                text: 'Get Started',
                onPressed: () {
                  context.push('/role-gateway');
                },
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  context.push('/login');
                },
                child: Text(
                  'Already have an account? Sign In',
                  style: TextStyle(
                    color: isDark ? BentoTheme.darkTextPrimary : BentoTheme.lightTextPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
