import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/item_model.dart';
import '../services/api_service.dart';

class ItemController extends GetxController {
  final ApiService _apiService = ApiService();

  final RxList<ItemModel> allItems = <ItemModel>[].obs;
  final RxList<ItemModel> filteredItems = <ItemModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasError = false.obs;

  final RxString errorMessage = ''.obs;
  final RxBool hasMoreData = true.obs;
  final RxBool isDarkMode = false.obs;
  final RxString searchQuery = ''.obs;
  final RxInt currentPage = 1.obs;
  final int itemsPerPage = 20;

  late ScrollController scrollController;

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController();
    scrollController.addListener(_scrollListener);
    loadInitialItems();
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  void _scrollListener() {
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 200) {
      if (!isLoadingMore.value && hasMoreData.value && searchQuery.value.isEmpty) {
        loadMoreItems();
      }
    }
  }

  Future<void> loadInitialItems() async {
    try {
      isLoading.value = true;
      hasError.value = false;
      errorMessage.value = '';
      currentPage.value = 1;

      final items = await _apiService.fetchItems(
        page: currentPage.value,
        limit: itemsPerPage,
      );

      allItems.value = items;
      filteredItems.value = items;

      if (items.length < itemsPerPage) {
        hasMoreData.value = false;
      }
    } catch (e) {
      hasError.value = true;
      errorMessage.value = e.toString();
      Get.snackbar(
        'Error',
        'Failed to load items: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMoreItems() async {
    if (isLoadingMore.value || !hasMoreData.value) return;

    try {
      isLoadingMore.value = true;
      currentPage.value++;

      final newItems = await _apiService.fetchItems(
        page: currentPage.value,
        limit: itemsPerPage,
      );

      if (newItems.isEmpty || newItems.length < itemsPerPage) {
        hasMoreData.value = false;
      }

      allItems.addAll(newItems);
      filteredItems.addAll(newItems);
    } catch (e) {
      currentPage.value--;
      Get.snackbar(
        'Error',
        'Failed to load more items',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade400,
        colorText: Colors.white,
      );
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> refreshItems() async {
    hasMoreData.value = true;
    await loadInitialItems();
  }

  void filterItems(String query) {
    searchQuery.value = query;

    if (query.isEmpty) {
      filteredItems.value = allItems;
    } else {
      filteredItems.value = allItems.where((item) {
        return item.title.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }
  }


  Future<void> removeItem(String itemId) async {
    try {

      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      await _apiService.deleteItem(itemId);

      allItems.removeWhere((item) => item.id == itemId);
      filteredItems.removeWhere((item) => item.id == itemId);

      Get.back();

      Get.snackbar(
        'Success',
        'Item removed successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade400,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.back();
      Get.snackbar(
        'Error',
        'Failed to remove item: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
      );
    }
  }


  Future<void> updateItemTitle(String itemId, String newTitle) async {
    try {

      final itemIndex = allItems.indexWhere((item) => item.id == itemId);
      if (itemIndex == -1) return;

      final item = allItems[itemIndex];
      final updatedItem = item.copyWith(title: newTitle);


      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      await _apiService.updateItem(updatedItem);

      allItems[itemIndex] = updatedItem;

      final filteredIndex = filteredItems.indexWhere((item) => item.id == itemId);
      if (filteredIndex != -1) {
        filteredItems[filteredIndex] = updatedItem;
      }

      Get.back();

      Get.snackbar(
        'Success',
        'Item updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade400,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.back();
      Get.snackbar(
        'Error',
        'Failed to update item: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
      );
    }
  }

  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
  }
}