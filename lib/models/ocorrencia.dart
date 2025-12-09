import 'package:cloud_firestore/cloud_firestore.dart';

class Ocorrencia {
  final String? id;
  final String titulo;
  final String descricao;
  final String userId;
  final GeoPoint localizacao;
  final String status;
  final Timestamp dataCriacao;
  final String categoria;
  final String? imageUrl;
  final List<String> tags;

  Ocorrencia({
    this.id,
    required this.titulo,
    required this.descricao,
    required this.userId,
    required this.localizacao,
    required this.status,
    required this.dataCriacao,
    required this.categoria,
    this.imageUrl,
    this.tags = const []
  });

  factory Ocorrencia.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;

    List<dynamic> tagsList = data['tags'] ?? [];
    List<String> stringTags = tagsList.map((tag) => tag.toString()).toList();

    return Ocorrencia(
      id: doc.id,
      titulo: data['titulo'] ?? '',
      descricao: data['descricao'] ?? '',
      userId: data['userId'] ?? '',
      localizacao: data['localizacao'] ?? GeoPoint(0, 0),
      status: data['status'] ?? 'Aberto',
      dataCriacao: data['dataCriacao'] ?? Timestamp.now(),
      categoria: data['categoria'] ?? 'Outros',
      imageUrl: data['imageUrl'],
      tags: stringTags,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'titulo': titulo,
      'descricao': descricao,
      'userId': userId,
      'localizacao': localizacao,
      'status': status,
      'dataCriacao': dataCriacao,
      'categoria': categoria,
      'imageUrl': imageUrl,
      'tags': tags,
    };
  }
}