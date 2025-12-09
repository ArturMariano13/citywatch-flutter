import 'package:flutter/material.dart';
import '../models/ocorrencia.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart'; // Para possível exclusão de imagem

class OcorrenciaCard extends StatelessWidget {
  final Ocorrencia ocorrencia;
  final bool canEditDelete;
  final FirestoreService firestoreService;
  // Callback para a função de edição na tela principal
  final VoidCallback onEdit;

  // Nota: O StorageService é opcional, mas essencial se você quiser deletar a imagem do Storage.
  // Vou manter para fins de boa prática.
  final StorageService? storageService;

  const OcorrenciaCard({
    required this.ocorrencia,
    required this.canEditDelete,
    required this.firestoreService,
    required this.onEdit,
    this.storageService,
    super.key,
  });

  // Função para Deletar a Ocorrência (CRUD D)
  Future<void> _delete(BuildContext context) async {
    final bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: const Text('Tem certeza que deseja excluir esta ocorrência permanentemente?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Excluir', style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ?? false;

    if (confirm) {
      try {
        // 1. (Opcional, mas recomendado) Deletar Imagem do Storage
        if (storageService != null && ocorrencia.imageUrl != null) {
          // Nota: Você precisaria implementar o método deleteImageByUrl no StorageService
          // Ex: await storageService.deleteImageByUrl(ocorrencia.imageUrl!);
          print('Tentativa de excluir imagem do Storage.');
        }

        // 2. Deletar Documento do Firestore
        await firestoreService.deleteOcorrencia(ocorrencia.id!);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ocorrência excluída com sucesso!')));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao excluir: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      elevation: 2,
      child: ListTile(
        // Exibe a imagem de rede ou um ícone padrão
        leading: ocorrencia.imageUrl != null
            ? Image.network(
          ocorrencia.imageUrl!,
          width: 50,
          height: 50,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const SizedBox(
              width: 50,
              height: 50,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            );
          },
          errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 40),
        )
            : const Icon(Icons.location_on, size: 40, color: Colors.teal),

        title: Text(
          ocorrencia.titulo,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),

        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Categoria: ${ocorrencia.categoria} - Status: ${ocorrencia.status}'),
            if (ocorrencia.tags.isNotEmpty)
              Text('Tags ML: ${ocorrencia.tags.join(', ')}',
                  style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.blueGrey)),
          ],
        ),

        // Ações de Edição e Exclusão
        trailing: canEditDelete
            ? Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Botão de Edição (U)
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: onEdit, // Chama o callback que navegará para a edição
              tooltip: 'Editar',
            ),
            // Botão de Exclusão (D)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _delete(context), // Chama a função de exclusão
              tooltip: 'Excluir',
            ),
          ],
        )
            : null,
      ),
    );
  }
}