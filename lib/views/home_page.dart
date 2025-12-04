import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prabhjotkaur_flutter/views/widgets/search_bar.dart';
import '../controllers/item_controller.dart';
import '../utils/constants.dart';
import 'widgets/item_card.dart';

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final ItemController controller = Get.find();

    return Obx(() {
      final isDark = controller.isDarkMode.value;

      return Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomCenter,
            colors: [
              AppConstants.darkGradientTopLeft,
              AppConstants.darkGradientTopRight,
              AppConstants.darkGradientBottom,
            ],
            stops: [0.0, 0.3, 1.0],
          )
              : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomCenter,
            colors: [
              AppConstants.gradientTopLeft,
              AppConstants.gradientTopRight,
              AppConstants.gradientBottom,
            ],
            stops: [0.0, 0.3, 1.0],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Row(
              children: [
                Text(
                  "Item Manager",
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(width: 8),
                Obx(() {
                  if (controller.isOffline.value) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade400,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.wifi_off_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'OFFLINE',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),
              ],
            ),
            centerTitle: false,
            actions: [
              Obx(() => IconButton(
                icon: Icon(
                  controller.isDarkMode.value
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                  color: Colors.white,
                  size: 26,
                ),
                onPressed: controller.toggleTheme,
                tooltip: 'Toggle Theme',
              )),
            ],
          ),
          body: Column(
            children: [
              const SizedBox(height: 12),

              SearchBarWidget(
                onSearch: controller.filterItems,
              ),

              const SizedBox(height: 16),

              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value &&
                      controller.filteredItems.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            color: AppConstants.iconCyan,
                            strokeWidth: 3,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Loading items...',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : AppConstants.textGrey,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (controller.hasError.value &&
                      controller.filteredItems.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              size: 64,
                              color: AppConstants.errorColor,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Oops! Something went wrong',
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? Colors.grey.shade300
                                    : AppConstants.textGrey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              controller.errorMessage.value,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : AppConstants.textGrey,
                              ),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              onPressed: controller.refreshItems,
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Try Again'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppConstants.iconCyan,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (controller.filteredItems.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 64,
                              color: isDark
                                  ? Colors.grey.shade600
                                  : Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              controller.searchQuery.value.isEmpty
                                  ? 'No items available'
                                  : 'No results found',
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : AppConstants.textGrey,
                              ),
                            ),
                            if (controller.searchQuery.value.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  'Try a different search term',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: isDark
                                        ? Colors.grey.shade500
                                        : Colors.grey.shade600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: controller.refreshItems,
                    color: AppConstants.iconCyan,
                    child: GridView.builder(
                      controller: controller.scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.mediumPadding,
                      ),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: AppConstants.gridColumns,
                        crossAxisSpacing: AppConstants.gridSpacing,
                        mainAxisSpacing: AppConstants.gridSpacing,
                        childAspectRatio: AppConstants.gridAspectRatio,
                      ),
                      itemCount: controller.filteredItems.length +
                          (controller.isLoadingMore.value ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == controller.filteredItems.length) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: CircularProgressIndicator(
                                color: AppConstants.iconCyan,
                                strokeWidth: 3,
                              ),
                            ),
                          );
                        }

                        final item = controller.filteredItems[index];
                        return ItemCard(item: item);
                      },
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      );
    });
  }
}