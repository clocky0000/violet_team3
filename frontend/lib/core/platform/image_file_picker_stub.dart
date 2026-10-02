class PickedImageFile {
  const PickedImageFile({required this.name, required this.bytes});

  final String name;
  final List<int> bytes;
}

Future<PickedImageFile?> pickImageFile() async => null;
