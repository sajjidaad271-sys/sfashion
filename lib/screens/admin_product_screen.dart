import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/luxe_shop.dart';
import '../services/product_rows.dart';
import '../widgets/admin/product_form_view.dart';
import '../widgets/home/home_models.dart';

/// Adds a product, or changes [product]. Returns its name once it is saved.
class AdminProductScreen extends StatelessWidget {
  const AdminProductScreen({super.key, this.product});

  final HomeProduct? product;

  /// The photo is made smaller first, to keep the shop fast.
  Future<Uint8List?> _pick() async {
    final XFile? file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 2000,
      imageQuality: 88,
    );
    return file?.readAsBytes();
  }

  @override
  Widget build(BuildContext context) => ProductFormView(
        product: product,
        onPickPhoto: _pick,
        discountText: discountText,
        shadeOf: shadeOf,
        onBack: () => Navigator.maybePop(context),
        onSave: (HomeProduct saved, Uint8List? photo) async {
          await LuxeShop.instance.saveProduct(saved, photo: photo);
          if (context.mounted) Navigator.pop(context, saved.name);
        },
      );
}
