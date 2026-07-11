import 'package:betacrib_flutter/core/theme/theme.dart';
import 'package:betacrib_flutter/core/widgets/bento_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              Text(
                'Who are you?',
                style: Theme.of(context).textTheme.headlineLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Select your pathway to customize your experience on BetaCrib.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const Spacer(),
              // Tenant Card
              BentoCard(
                onTap: () {
                  context.push('/login?role=tenant');
                },
                child: Row(
                  children: [
                    const Icon(Icons.person_outline_rounded, size: 40, color: BentoTheme.electricPurple),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tenant / Renter', style: Theme.of(context).textTheme.titleLarge),
                          const Text('Search properties, secure rent in escrow & request inspections.'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Agent Card
              BentoCard(
                onTap: () {
                  context.push('/login?role=agent');
                },
                child: Row(
                  children: [
                    const Icon(Icons.work_outline_rounded, size: 40, color: BentoTheme.neonPink),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Licensed Agent', style: Theme.of(context).textTheme.titleLarge),
                          const Text('Upload properties, manage leads CRM & track commissions ledger.'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Landlord Card
              BentoCard(
                onTap: () {
                  context.push('/login?role=landlord');
                },
                child: Row(
                  children: [
                    const Icon(Icons.business_center_outlined, size: 40, color: BentoTheme.electricPurple),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Property Landlord', style: Theme.of(context).textTheme.titleLarge),
                          const Text('Manage property PMS portfolios, score tenants & resolve disputes.'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
