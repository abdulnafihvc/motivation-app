import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/motivation_provider.dart';
import '../widgets/motivation_feed_item.dart';
import '../../../../core/utils/animation_utils.dart'; // For GentleSlide if desired

class MotivationPage extends StatelessWidget {
  const MotivationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daily Motivation"),
      ),
      body: Consumer<MotivationProvider>(
        builder: (context, provider, child) {
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: provider.items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final item = provider.items[index];
              return GentleSlideTransition(
                delay: Duration(milliseconds: index * 100),
                child: MotivationFeedItem(item: item),
              );
            },
          );
        },
      ),
    );
  }
}
