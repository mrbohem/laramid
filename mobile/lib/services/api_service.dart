import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/medicine.dart';
import '../models/batch.dart';
import '../models/variant.dart';

class ApiService {
  // TODO: Update this with your actual API URL
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Get all medicines
  Future<List<Medicine>> getMedicines({
    String? search,
    String? category,
    String? manufacturer,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }
      if (manufacturer != null && manufacturer.isNotEmpty) {
        queryParams['manufacturer'] = manufacturer;
      }

      final uri = Uri.parse(
        '$baseUrl/medicines',
      ).replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final List<dynamic> medicinesJson = jsonData['data'];
        return medicinesJson.map((json) => Medicine.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load medicines: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching medicines: $e');
    }
  }

  // Get single medicine by ID
  Future<Medicine> getMedicine(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/medicines/$id'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Medicine.fromJson(jsonData['data']);
      } else {
        throw Exception('Failed to load medicine: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching medicine: $e');
    }
  }

  // Create new medicine with variants
  Future<Medicine> createMedicine(Medicine medicine) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/medicines'),
        headers: _headers,
        body: json.encode(medicine.toCreateJson()),
      );

      if (response.statusCode == 201) {
        final jsonData = json.decode(response.body);
        return Medicine.fromJson(jsonData['data']);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to create medicine');
      }
    } catch (e) {
      throw Exception('Error creating medicine: $e');
    }
  }

  // Update medicine
  Future<Medicine> updateMedicine(int id, Medicine medicine) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/medicines/$id'),
        headers: _headers,
        body: json.encode({
          'name': medicine.name,
          'generic_name': medicine.genericName,
          'manufacturer': medicine.manufacturer,
          'category': medicine.category,
          'description': medicine.description,
        }),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Medicine.fromJson(jsonData['data']);
      } else {
        throw Exception('Failed to update medicine: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating medicine: $e');
    }
  }

  // Delete medicine
  Future<void> deleteMedicine(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/medicines/$id'),
        headers: _headers,
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete medicine: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting medicine: $e');
    }
  }

  // Get categories
  Future<List<String>> getCategories() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/medicines/categories'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return List<String>.from(jsonData['data']);
      } else {
        throw Exception('Failed to load categories');
      }
    } catch (e) {
      throw Exception('Error fetching categories: $e');
    }
  }

  // Get manufacturers
  Future<List<String>> getManufacturers() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/medicines/manufacturers'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return List<String>.from(jsonData['data']);
      } else {
        throw Exception('Failed to load manufacturers');
      }
    } catch (e) {
      throw Exception('Error fetching manufacturers: $e');
    }
  }

  // Add batch to variant
  Future<Batch> addBatch(int variantId, Map<String, dynamic> batchData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/variants/$variantId/batches'),
        headers: _headers,
        body: json.encode(batchData),
      );

      if (response.statusCode == 201) {
        final jsonData = json.decode(response.body);
        return Batch.fromJson(jsonData['data']);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add batch');
      }
    } catch (e) {
      throw Exception('Error adding batch: $e');
    }
  }

  // Get expiring batches
  Future<List<Batch>> getExpiringBatches({int days = 30}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/batches/expiring?days=$days'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final List<dynamic> batchesJson = jsonData['data'];
        return batchesJson.map((json) => Batch.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load expiring batches');
      }
    } catch (e) {
      throw Exception('Error fetching expiring batches: $e');
    }
  }

  // Update variant
  Future<Variant> updateVariant(
    int id,
    Map<String, dynamic> variantData,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/variants/$id'),
        headers: _headers,
        body: json.encode(variantData),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Variant.fromJson(jsonData['data']);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update variant');
      }
    } catch (e) {
      throw Exception('Error updating variant: $e');
    }
  }

  // Delete variant
  Future<void> deleteVariant(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/variants/$id'),
        headers: _headers,
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete variant: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting variant: $e');
    }
  }
}
