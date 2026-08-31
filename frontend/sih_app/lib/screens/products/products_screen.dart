import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../widgets/product_card.dart';
import 'add_product_screen.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  static const products = [
    {
      'name': 'Blue Pottery',
      'price': '₹1,200',
      'region': 'Rajasthan',
    },
    {
      'name': 'Handloom Saree',
      'price': '₹3,500',
      'region': 'West Bengal',
    },
    {
      'name': 'Madhubani Art',
      'price': '₹2,000',
      'region': 'Bihar',
    },
    {
      'name': 'Kutch Embroidery',
      'price': '₹1,800',
      'region': 'Gujarat',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Products',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddProductScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              'Your Craft Collection',
              style: AppTextStyles.heading,
            ),

            const SizedBox(height: 6),

            const Text(
              'Showcase your craft and its story.',
              style: AppTextStyles.bodySecondary,
            ),

            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                const Text(
                  'Your Products',
                  style: AppTextStyles.sectionTitle,
                ),

                Text(
                  '${products.length} items',
                  style: AppTextStyles.bodySecondary,
                ),
              ],
            ),

            const SizedBox(height: 16),

            Expanded(
              child: GridView.builder(
                itemCount: products.length,

                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.72,
                ),

                itemBuilder: (context, index) {
                  final product = products[index];

                  return ProductCard(
                    name: product['name']!,
                    price: product['price']!,
                    region: product['region']!,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}