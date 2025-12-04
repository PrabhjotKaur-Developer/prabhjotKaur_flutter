
import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/item_model.dart';

class ApiService {
  static const String baseUrl = 'https://dummyjson.com';

  Future<void> _simulateNetworkDelay() async {
    await Future.delayed(Duration(milliseconds: 300 + Random().nextInt(700)));
  }

  Future<List<ItemModel>> fetchItems({
    required int page,
    required int limit,
  }) async {
    try {
      await _simulateNetworkDelay();

      final skip = (page - 1) * limit;

      final response = await http.get(
        Uri.parse('$baseUrl/products?limit=$limit&skip=$skip'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final List<dynamic> products = jsonData['products'] ?? [];

        if (products.isEmpty) {
          return [];
        }

        return products.map((item) {
          return ItemModel(
            id: item['id'].toString(),
            title: item['title'] ?? 'Product ${item['id']}',
            description: item['description'] ?? 'No description available',
            imageUrl: item['thumbnail'] ?? item['images']?[0] ?? '',
            brand: item['brand'] ?? 'Unknown Brand',
            price: (item['price'] ?? 0).toDouble(),
            createdAt: DateTime.now().subtract(
              Duration(days: Random().nextInt(30)),
            ),
          );
        }).toList();
      } else if (response.statusCode == 404) {
        return [];
      } else {
        throw Exception('Failed to load items: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: ${e.toString()}');
    }
  }

  Future<List<ItemModel>> searchItems(String query) async {
    try {
      await _simulateNetworkDelay();

      final response = await http.get(
        Uri.parse('$baseUrl/products/search?q=$query'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final List<dynamic> products = jsonData['products'] ?? [];

        return products.map((item) => ItemModel.fromJson(item)).toList();
      } else {
        throw Exception('Search failed');
      }
    } catch (e) {
      throw Exception('Search error: ${e.toString()}');
    }
  }


  Future<bool> deleteItem(String itemId) async {
    try {
      await _simulateNetworkDelay();

      final response = await http.delete(
        Uri.parse('$baseUrl/products/$itemId'),
      ).timeout(const Duration(seconds: 10));

      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Delete failed: ${e.toString()}');
    }
  }

  Future<ItemModel> updateItem(ItemModel item) async {
    try {
      await _simulateNetworkDelay();

      final response = await http.put(
        Uri.parse('$baseUrl/products/${item.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'title': item.title}),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return item;
      } else {
        throw Exception('Update failed');
      }
    } catch (e) {
      throw Exception('Update error: ${e.toString()}');
    }
  }
}