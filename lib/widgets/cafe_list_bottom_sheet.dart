import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cafe_provider.dart';
import '../models/cafe.dart';
import '../widgets/cafe_card.dart';

class CafeListBottomSheet extends StatelessWidget {
  final Function(Cafe) onCafeTap;

  const CafeListBottomSheet({
    super.key,
    required this.onCafeTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  'Nearby Cafes',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Spacer(),
                Consumer<CafeProvider>(
                  builder: (context, cafeProvider, child) {
                    return Text(
                      '${cafeProvider.cafes.length} found',
                      style: Theme.of(context).textTheme.bodyMedium,
                    );
                  },
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Cafe List
          Expanded(
            child: Consumer<CafeProvider>(
              builder: (context, cafeProvider, child) {
                if (cafeProvider.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (cafeProvider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          cafeProvider.error!,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            cafeProvider.clearError();
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (cafeProvider.cafes.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.local_cafe_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No cafes found',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try adjusting your search or filters',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: cafeProvider.cafes.length,
                  itemBuilder: (context, index) {
                    final cafe = cafeProvider.cafes[index];
                    return CafeCard(
                      cafe: cafe,
                      onTap: () => onCafeTap(cafe),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
