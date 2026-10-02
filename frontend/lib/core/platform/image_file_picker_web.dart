// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:async';
import 'dart:html' as html;
import 'dart:typed_data';

class PickedImageFile {
  const PickedImageFile({required this.name, required this.bytes});

  final String name;
  final List<int> bytes;
}

Future<PickedImageFile?> pickImageFile() async {
  final input = html.FileUploadInputElement()
    ..accept = 'image/*'
    ..click();

  await input.onChange.first;
  final file = input.files?.first;
  if (file == null) {
    return null;
  }

  final reader = html.FileReader()..readAsArrayBuffer(file);
  await reader.onLoad.first;
  final result = reader.result;
  if (result is! ByteBuffer) {
    return null;
  }

  return PickedImageFile(name: file.name, bytes: Uint8List.view(result));
}
