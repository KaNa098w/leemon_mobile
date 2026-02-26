import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

final productsBoxProvider = Provider<Box<dynamic>>((ref) {
  return Hive.box('products_box');
});
