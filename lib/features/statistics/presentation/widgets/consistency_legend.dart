import 'package:flutter/material.dart';

class ConsistencyLegend extends StatelessWidget {
  const ConsistencyLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Legend',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Theme.of(context).hintColor,
                  letterSpacing: 1.0,
                ),
          ),
          const SizedBox(height: 12),
          _buildLegendItem(
            context,
            const Color(0xFF10B981),
            'Excellent (80-100%)',
            'Consistent habit building',
          ),
          const SizedBox(height: 12),
          _buildLegendItem(
            context,
            const Color(0xFFF59E0B),
            'Good (50-79%)',
            'Solid effort, keep going',
          ),
          const SizedBox(height: 12),
          _buildLegendItem(
            context,
            const Color(0xFFEF4444),
            'Weak (<50%)',
            'Needs more attention',
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(
    BuildContext context,
    Color color,
    String title,
    String subtitle,
  ) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.4),
                blurRadius: 4,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: Theme.of(context).hintColor,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
