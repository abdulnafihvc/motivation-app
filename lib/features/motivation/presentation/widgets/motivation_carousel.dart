import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/motivation_item.dart';
import '../providers/motivation_provider.dart';

class MotivationCarousel extends StatefulWidget {
  const MotivationCarousel({super.key});

  @override
  State<MotivationCarousel> createState() => _MotivationCarouselState();
}

class _MotivationCarouselState extends State<MotivationCarousel> {
  final PageController _pageController = PageController(viewportFraction: 0.9);
  Timer? _timer;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startAutoScroll();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted) return;

      final provider = Provider.of<MotivationProvider>(context, listen: false);
      if (provider.items.isEmpty) return;

      if (_currentPage < provider.items.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }

      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180, // Fixed height for carousel
      child: Consumer<MotivationProvider>(
        builder: (context, provider, child) {
          if (provider.items.isEmpty) return const SizedBox.shrink();

          return PageView.builder(
            controller: _pageController,
            itemCount: provider.items.length,
            padEnds: false, // Align start
            onPageChanged: (index) {
              _currentPage = index;
            },
            itemBuilder: (context, index) {
              final item = provider.items[index];
              return Padding(
                padding: EdgeInsets.only(
                  right: 12,
                  top: 4,
                  bottom: 4,
                  left: 12,
                ),
                child: _buildItemCard(context, item),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildItemCard(BuildContext context, MotivationItem item) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        image: item.isImage
            ? DecorationImage(
                image: NetworkImage(item.content),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withOpacity(0.3),
                  BlendMode.darken,
                ),
              )
            : null,
        // No gradient for text items to match "old" style
      ),
      padding: const EdgeInsets.all(20),
      child: Center(
        child: item.isImage
            ? const SizedBox.shrink() // Text handled below if needed, or just image
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.format_quote, size: 30, color: Colors.grey),
                  const SizedBox(height: 8),
                  Text(
                    item.content, // Removed explicit quotes chars as they might be duplicative with Icon or preference
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      // Using titleMedium instead of headlineSmall to fit carousel height
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (item.author.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      "- ${item.author}",
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.grey),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
