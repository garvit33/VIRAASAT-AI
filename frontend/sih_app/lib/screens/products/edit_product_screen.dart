import 'package:flutter/material.dart';

import '../../models/product.dart';
import 'add_product_screen.dart';

class EditProductScreen extends StatelessWidget {
  final Product product;

  const EditProductScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) => AddProductScreen(product: product);
}
