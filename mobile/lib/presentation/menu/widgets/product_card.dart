import 'package:flutter/material.dart';
import '../../../data/models/product.dart';
import '../../../core/utils/format_utils.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  const ProductCard({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Card(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.local_cafe, size: 48),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Text(product.name, textAlign: TextAlign.center, maxLines: 2),
          ),
          Text(FormatUtils.currency(product.price)),
        ]),
      ),
    );
  }
}
