import 'package:flutter/material.dart';

class ResponsiveDashboardLayout extends StatelessWidget {
  final Widget greeting;
  final List<Widget> statCards;
  final List<Widget> navigationTiles;

  const ResponsiveDashboardLayout({
    super.key,
    required this.greeting,
    required this.statCards,
    required this.navigationTiles,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Determine if we're on a tablet or phone
        final isTablet = constraints.maxWidth > 600;
        final crossAxisCount = isTablet ? 4 : 2;
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting section
              greeting,
              const SizedBox(height: 24),
              
              // Statistics cards grid
              if (statCards.isNotEmpty) ...[
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: isTablet ? 1.2 : 1.1,
                  children: statCards,
                ),
                const SizedBox(height: 32),
              ],
              
              // Navigation section
              if (navigationTiles.isNotEmpty) ...[
                Text(
                  'Quick Actions',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Navigation tiles
                ...navigationTiles.map((tile) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: tile,
                )),
              ],
            ],
          ),
        );
      },
    );
  }
}