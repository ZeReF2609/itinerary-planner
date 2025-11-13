import 'package:flutter_riverpod/flutter_riverpod.dart';

final favoritesProvider = 
    StateNotifierProvider<FavoritesNotifier, List<Map<String, dynamic>>>((ref) {
  return FavoritesNotifier();
});

class FavoritesNotifier extends StateNotifier<List<Map<String, dynamic>>> {
  FavoritesNotifier() : super([]);

  void addFavorite(Map<String, dynamic> itinerary) {
    state = [...state, itinerary];
  }

  void removeFavorite(Map<String, dynamic> itinerary) {
    state = state.where((item) => item['id'] != itinerary['id']).toList();
  }
}
