import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Envia o arquivo para o Firebase Storage
  Future<String> uploadOcorrenciaImage(File file, String userId) async {
    // 1. Define o caminho
    final String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final String path = 'ocorrencias_images/$userId/$fileName';

    final Reference ref = _storage.ref().child(path);
    final UploadTask uploadTask = ref.putFile(file);

    // 2. Aguarda a conclusão e obtém o TaskSnapshot final
    final TaskSnapshot snapshot = await uploadTask.whenComplete(() => null);

    // 3. Verifica o estado antes de buscar a URL
    if (snapshot.state == TaskState.success) {
      // Se o upload foi um sucesso, busca a URL
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } else {
      // Se falhou por qualquer outro motivo, lança uma exceção clara
      throw Exception("Upload da imagem falhou com estado: ${snapshot.state}. Verifique a rede ou as regras.");
    }
  }
}