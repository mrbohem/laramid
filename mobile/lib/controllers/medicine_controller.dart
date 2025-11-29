import 'package:get/get.dart';
import '../models/medicine.dart';
import '../services/api_service.dart';

class MedicineController extends GetxController {
  final ApiService _apiService = ApiService();

  // Observable state
  final medicines = <Medicine>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final searchQuery = ''.obs;
  final selectedCategory = Rx<String?>(null);
  final selectedManufacturer = Rx<String?>(null);

  // Categories and manufacturers
  final categories = <String>[].obs;
  final manufacturers = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchMedicines();
    fetchCategories();
    fetchManufacturers();
  }

  // Fetch all medicines
  Future<void> fetchMedicines() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _apiService.getMedicines(
        search: searchQuery.value.isEmpty ? null : searchQuery.value,
        category: selectedCategory.value,
        manufacturer: selectedManufacturer.value,
      );

      medicines.value = result;
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar(
        'Error',
        'Failed to load medicines: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Fetch single medicine
  Future<Medicine?> fetchMedicine(int id) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final medicine = await _apiService.getMedicine(id);
      
      // Update in list if exists
      final index = medicines.indexWhere((m) => m.id == id);
      if (index != -1) {
        medicines[index] = medicine;
      }

      return medicine;
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar(
        'Error',
        'Failed to load medicine: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  // Create medicine
  Future<bool> createMedicine(Medicine medicine) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final createdMedicine = await _apiService.createMedicine(medicine);
      medicines.insert(0, createdMedicine);

      Get.snackbar(
        'Success',
        'Medicine created successfully',
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar(
        'Error',
        'Failed to create medicine: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Update medicine
  Future<bool> updateMedicine(int id, Medicine medicine) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final updatedMedicine = await _apiService.updateMedicine(id, medicine);
      
      final index = medicines.indexWhere((m) => m.id == id);
      if (index != -1) {
        medicines[index] = updatedMedicine;
      }

      Get.snackbar(
        'Success',
        'Medicine updated successfully',
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar(
        'Error',
        'Failed to update medicine: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Delete medicine
  Future<bool> deleteMedicine(int id) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      await _apiService.deleteMedicine(id);
      medicines.removeWhere((m) => m.id == id);

      Get.snackbar(
        'Success',
        'Medicine deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar(
        'Error',
        'Failed to delete medicine: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Search medicines
  void searchMedicines(String query) {
    searchQuery.value = query;
    fetchMedicines();
  }

  // Filter by category
  void filterByCategory(String? category) {
    selectedCategory.value = category;
    fetchMedicines();
  }

  // Filter by manufacturer
  void filterByManufacturer(String? manufacturer) {
    selectedManufacturer.value = manufacturer;
    fetchMedicines();
  }

  // Clear filters
  void clearFilters() {
    searchQuery.value = '';
    selectedCategory.value = null;
    selectedManufacturer.value = null;
    fetchMedicines();
  }

  // Fetch categories
  Future<void> fetchCategories() async {
    try {
      final result = await _apiService.getCategories();
      categories.value = result;
    } catch (e) {
      // Silent fail for categories
    }
  }

  // Fetch manufacturers
  Future<void> fetchManufacturers() async {
    try {
      final result = await _apiService.getManufacturers();
      manufacturers.value = result;
    } catch (e) {
      // Silent fail for manufacturers
    }
  }

  // Refresh
  Future<void> refresh() async {
    await fetchMedicines();
  }
}
