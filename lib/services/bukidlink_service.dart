import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bukidlink/models/Product.dart';
import 'package:bukidlink/models/ProductReview.dart';

class BukidLinkService {
  // replacable url given by golang
  static const String baseUrl = "http://localhost:8080";

  /// testing
  static Future<bool> pingServer() async {
    final response = await http.get(Uri.parse('$baseUrl/ping'));
    if (response.statusCode == 200) {
      print("Server connected: ${response.body}");
      return true;
    }
    return false;
  }

  /// get user by username
  static Future<Map<String, dynamic>?> getUser(String username) async {
    final response = await http.get(Uri.parse('$baseUrl/user/$username'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      print("Error: ${response.statusCode} ${response.body}");
      return null;
    }
  }

  /// new user
  static Future<bool> createUser(Map<String, dynamic> userData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/user'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(userData),
    );
    if (response.statusCode == 200) {
      return true;
    } else {
      print("Error creating user: ${response.body}");
      return false;
    }
  }

  /// get items
  static Future<List<Product>> getItemsByCategory(String category) async {
    final response = await http.get(
      Uri.parse('$baseUrl/item/category/$category'),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => _mapItemToProduct(json)).toList();
    } else {
      throw Exception("Failed to fetch items: ${response.body}");
    }
  }

  static Future<Product?> getItemById(String id) async {
    final response = await http.get(Uri.parse('$baseUrl/item?id=$id'));
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return _mapItemToProduct(json);
    }
    return null;
  }

  /// comments/reviews for an item
  static Future<List<ProductReview>> getReviews(String itemId) async {
    final response = await http.get(Uri.parse('$baseUrl/comment/$itemId'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => _mapReviewToProductReview(json)).toList();
    } else {
      print("Error getting reviews: ${response.body}");
      return [];
    }
  }

  /// mapping aid thingy

  static Product _mapItemToProduct(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      farmName: json['farm_name'] ?? '',
      imagePath: json['image_path'] ?? '',
      category: json['category'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      availability: json['availability'] ?? 'Unknown',
      stockCount: json['stock_count'] ?? 0,
      description: json['description'],
      rating: json['rating'] != null ? (json['rating']).toDouble() : null,
      unit: json['unit'],
      reviewCount: json['review_count'],
    );
  }

  static ProductReview _mapReviewToProductReview(Map<String, dynamic> json) {
    return ProductReview(
      id: json['id'] ?? '',
      userName: json['username'] ?? 'Anonymous',
      userAvatar: 'A', // Letter muna
      rating: (json['rating'] ?? 0).toDouble(),
      comment: json['comment'] ?? '',
      date: json['created_at'] ?? '',
      isVerifiedPurchase: json['verified'] ?? false,
    );
  }
}
