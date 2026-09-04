import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/product_provider.dart';
import '../../widgets/product_card.dart';
import 'add_product_screen.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() =>
      _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  String _selectedFilter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<dynamic> _filteredProducts(
    List<dynamic> products,
  ) {
    final query =
        _searchController.text.trim().toLowerCase();

    return products.where((product) {
      // ------------------------------------------------------------
      // SEARCH
      // ------------------------------------------------------------

      final matchesSearch =
          query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query) ||
          product.origin.toLowerCase().contains(query) ||
          product.material.toLowerCase().contains(query);

      if (!matchesSearch) {
        return false;
      }

      // ------------------------------------------------------------
      // FILTER
      // ------------------------------------------------------------

      switch (_selectedFilter) {
        case 'Published':
          return product.status == 'published';

        case 'Drafts':
          return product.status == 'draft';

        case 'Out of Stock':
          return product.stockQuantity <= 0;

        default:
          return true;
      }
    }).toList();
  }

  // ================================================================
  // OPEN ADD PRODUCT
  // ================================================================

  void _openAddProduct() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddProductScreen(),
      ),
    );
  }

  // ================================================================
  // OPEN EDIT PRODUCT
  // ================================================================

  void _openEditProduct(dynamic product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddProductScreen(
          product: product,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productsState = ref.watch(productsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text(
          'My Craft Catalog',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              ref
                  .read(productsProvider.notifier)
                  .refreshProducts();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      // ============================================================
      // ADD PRODUCT FAB
      // ============================================================

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: _openAddProduct,
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),

      // ============================================================
      // BODY
      // ============================================================

      body: productsState.when(
        // ----------------------------------------------------------
        // LOADING
        // ----------------------------------------------------------

        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),

        // ----------------------------------------------------------
        // ERROR
        // ----------------------------------------------------------

        error: (error, stackTrace) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Colors.red,
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Unable to load products',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    error.toString(),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySecondary,
                  ),

                  const SizedBox(height: 18),

                  ElevatedButton(
                    onPressed: () {
                      ref
                          .read(productsProvider.notifier)
                          .refreshProducts();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        },

        // ----------------------------------------------------------
        // DATA
        // ----------------------------------------------------------

        data: (products) {
          final filtered = _filteredProducts(products);

          final publishedCount = products
              .where(
                (product) =>
                    product.status == 'published',
              )
              .length;

          final draftCount = products
              .where(
                (product) =>
                    product.status == 'draft',
              )
              .length;

          final outOfStockCount = products
              .where(
                (product) =>
                    product.stockQuantity <= 0,
              )
              .length;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ====================================================
              // HEADER
              // ====================================================

              Padding(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  8,
                  20,
                  0,
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Catalogue and Stock Control',
                      style:
                          AppTextStyles.bodySecondary,
                    ),

                    const SizedBox(height: 18),

                    // ==================================================
                    // SEARCH
                    // ==================================================

                    TextField(
                      controller: _searchController,
                      onChanged: (_) {
                        setState(() {});
                      },
                      decoration: InputDecoration(
                        hintText:
                            'Search craft name, category, or type...',
                        prefixIcon: const Icon(
                          Icons.search,
                        ),
                        suffixIcon: const Icon(
                          Icons.mic_none,
                        ),
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ==================================================
                    // FILTERS
                    // ==================================================

                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FilterChip(
                            label:
                                'All (${products.length})',
                            selected:
                                _selectedFilter == 'All',
                            onTap: () {
                              setState(() {
                                _selectedFilter = 'All';
                              });
                            },
                          ),

                          _FilterChip(
                            label:
                                'Published ($publishedCount)',
                            selected:
                                _selectedFilter ==
                                    'Published',
                            onTap: () {
                              setState(() {
                                _selectedFilter =
                                    'Published';
                              });
                            },
                          ),

                          _FilterChip(
                            label:
                                'Drafts ($draftCount)',
                            selected:
                                _selectedFilter == 'Drafts',
                            onTap: () {
                              setState(() {
                                _selectedFilter = 'Drafts';
                              });
                            },
                          ),

                          _FilterChip(
                            label:
                                'Out of Stock ($outOfStockCount)',
                            selected:
                                _selectedFilter ==
                                    'Out of Stock',
                            onTap: () {
                              setState(() {
                                _selectedFilter =
                                    'Out of Stock';
                              });
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // ==================================================
                    // SECTION TITLE
                    // ==================================================

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Your Products',
                          style:
                              AppTextStyles.sectionTitle,
                        ),

                        Text(
                          '${filtered.length} items',
                          style:
                              AppTextStyles.bodySecondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ====================================================
              // PRODUCT LIST
              // ====================================================

              Expanded(
                child: filtered.isEmpty
                    ? _EmptyProductsState(
                        hasSearch: _searchController.text
                            .trim()
                            .isNotEmpty,
                        onAddProduct: _openAddProduct,
                      )
                    : ListView.separated(
                        padding:
                            const EdgeInsets.fromLTRB(
                          20,
                          0,
                          20,
                          110,
                        ),
                        itemCount: filtered.length,
                        separatorBuilder:
                            (context, index) =>
                                const SizedBox(height: 18),
                        itemBuilder:
                            (context, index) {
                          final product =
                              filtered[index];

                          return ProductCard(
                            product: product,

                            // ==================================================
                            // EDIT DETAILS
                            // ==================================================

                            onEdit: () {
                              _openEditProduct(product);
                            },
                            onStockChanged: (quantity) {
                              return ref
                                  .read(productsProvider.notifier)
                                  .updateProduct(
                                    product.copyWith(
                                      stockQuantity: quantity,
                                    ),
                                  );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ==================================================================
// FILTER CHIP
// ==================================================================

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 17,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary
                : AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected
                  ? AppColors.primary
                  : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected
                  ? Colors.white
                  : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

// ==================================================================
// EMPTY STATE
// ==================================================================

class _EmptyProductsState extends StatelessWidget {
  final bool hasSearch;
  final VoidCallback onAddProduct;

  const _EmptyProductsState({
    required this.hasSearch,
    required this.onAddProduct,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasSearch
                  ? Icons.search_off
                  : Icons.inventory_2_outlined,
              size: 54,
              color: AppColors.textSecondary,
            ),

            const SizedBox(height: 14),

            Text(
              hasSearch
                  ? 'No products found'
                  : 'No products yet',
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 7),

            Text(
              hasSearch
                  ? 'Try a different search or filter.'
                  : 'Start showcasing your craft by adding your first product.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySecondary,
            ),

            if (!hasSearch) ...[
              const SizedBox(height: 18),

              ElevatedButton.icon(
                onPressed: onAddProduct,
                icon: const Icon(Icons.add),
                label: const Text('Add Product'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
