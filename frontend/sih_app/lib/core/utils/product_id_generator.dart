import 'package:uuid/uuid.dart';

class ProductIdGenerator {
  ProductIdGenerator._();

  static const Uuid _uuid = Uuid();

  static String generate() {
    return _uuid.v4();
  }
}