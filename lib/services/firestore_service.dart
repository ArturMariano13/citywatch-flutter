import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ocorrencia.dart';

class FirestoreService {
  // Referência principal à coleção de ocorrências
  final CollectionReference ocorrenciaCollection =
  FirebaseFirestore.instance.collection('ocorrencias');

  // C - Create (Criar nova ocorrência)
  // Mantém o Future<void>
  Future<void> addOcorrencia(Ocorrencia ocorrencia) async {
    // Apenas aguarda a conclusão da operação, sem retornar o resultado
    await ocorrenciaCollection.add(ocorrencia.toMap());
    return; // Ou simplesmente omita o 'return'
  }

  // R - Read (Stream de todas as ocorrências)
  // Retorna um Stream que será usado para atualizar o Mapa e a Lista em tempo real.
  Stream<List<Ocorrencia>> getOcorrencias() {
    return ocorrenciaCollection
        .orderBy('dataCriacao', descending: true) // Ordena pela mais recente
        .snapshots()
        .map((snapshot) {
      // Mapeia cada DocumentSnapshot para um objeto Ocorrencia
      return snapshot.docs.map((doc) => Ocorrencia.fromFirestore(doc)).toList();
    });
  }

  // U - Update (Atualizar ocorrência)
  Future<void> updateOcorrencia(Ocorrencia ocorrencia) async {
    if (ocorrencia.id == null) {
      throw Exception("ID da ocorrência não pode ser nulo para atualização.");
    }
    // Usa o .set() ou .update()
    return ocorrenciaCollection.doc(ocorrencia.id).update(ocorrencia.toMap());
  }

  // D - Delete (Excluir ocorrência)
  Future<void> deleteOcorrencia(String ocorrenciaId) {
    return ocorrenciaCollection.doc(ocorrenciaId).delete();
  }
}