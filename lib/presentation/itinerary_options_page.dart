import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myapp/providers/favorites_provider.dart';

class ItineraryOptionsPage extends ConsumerWidget {
  final Map<String, dynamic> itineraryOptions;

  const ItineraryOptionsPage({super.key, required this.itineraryOptions});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Itinerary Options'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildItineraryCard(context, ref, 'Economic', itineraryOptions['economic'], favorites.contains(itineraryOptions['economic'])),
          const SizedBox(height: 16),
          _buildItineraryCard(context, ref, 'Intermediate', itineraryOptions['intermediate'], favorites.contains(itineraryOptions['intermediate'])),
          const SizedBox(height: 16),
          _buildItineraryCard(context, ref, 'Comfort', itineraryOptions['comfort'], favorites.contains(itineraryOptions['comfort'])),
        ],
      ),
    );
  }

  Widget _buildItineraryCard(BuildContext context, WidgetRef ref, String title, Map<String, dynamic> details, bool isFavorite) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
                  color: isFavorite ? Colors.red : null,
                  onPressed: () {
                    if (isFavorite) {
                      ref.read(favoritesProvider.notifier).removeFavorite(details);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Removed from favorites.')),
                      );
                    } else {
                      ref.read(favoritesProvider.notifier).addFavorite(details);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Added to favorites!')),
                      );
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Accommodation: ${details['accommodation']}'),
            const SizedBox(height: 4),
            Text('Activities: ${details['activities']}'),
            const SizedBox(height: 4),
            Text('Food: ${details['food']}'),
          ],
        ),
      ),
    );
  }
}
