import 'dart:io';

abstract class ImageService {
  Future<String> uploadImage(File image);
}