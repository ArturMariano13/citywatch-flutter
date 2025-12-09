import 'dart:io';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

class MlKitService {
  final ImageLabeler _imageLabeler;

  MlKitService()
      : _imageLabeler = ImageLabeler(
    options: ImageLabelerOptions(
      confidenceThreshold: 0.7, // Apenas rótulos com 70% ou mais de confiança
    ),
  );

  // Analisa o arquivo de imagem e retorna uma lista de tags.
  Future<List<String>> processImageForTags(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final List<ImageLabel> labels = await _imageLabeler.processImage(inputImage);

    List<String> tags = [];

    // Mapeia os rótulos para strings e limita o número de tags
    for (var label in labels.take(5)) { // Limita a 5 tags mais relevantes
      // Adiciona o texto do rótulo (ex: "Road surface")
      tags.add(label.label);
    }

    return tags;
  }

  // Libera os recursos (boa prática)
  void dispose() {
    _imageLabeler.close();
  }
}