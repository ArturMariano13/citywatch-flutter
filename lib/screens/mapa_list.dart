import 'mapa.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'ocorrencia_form_screen.dart';

class MapLista extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return MapListaState();
  }
}

class MapListaState extends State<MapLista> {
  final CollectionReference _ocorrencias =
  FirebaseFirestore.instance.collection('ocorrencias');

  _abrirMapa(String idOcorrencia) {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => MapaScreen(idOcorrencia: idOcorrencia)));
  }

  _adicionarOcorrencia() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => OcorrenciaFormScreen()));
  }

  _editarOcorrencia(String id, Map<String, dynamic> dados) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OcorrenciaFormScreen(
            idOcorrencia: id,
            dadosIniciais: dados
        ),
      ),
    );
  }

  _excluirOcorrencia(String idOcorrencia) {
    _ocorrencias.doc(idOcorrencia).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Ocorrências Reportadas"),
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        backgroundColor: Color(0xff0066cc),
        onPressed: () {
          _adicionarOcorrencia();
        },
      ),
      body: StreamBuilder<QuerySnapshot>(
          stream: _ocorrencias.snapshots(),
          builder: (context, snapshot) {
            switch (snapshot.connectionState) {
              case ConnectionState.none:
              case ConnectionState.waiting:
                return Center(child: CircularProgressIndicator());
              default:
                List<DocumentSnapshot> ocorrencias = [];
                var querySnapshot = snapshot.data;
                if (querySnapshot != null) {
                  ocorrencias = querySnapshot.docs.toList();
                }
                return Column(
                  children: <Widget>[
                    Expanded(
                        child: ListView.builder(
                            itemCount: ocorrencias.length,
                            itemBuilder: (context, index) {
                              DocumentSnapshot item = ocorrencias[index];
                              Map<String, dynamic> data = item.data() as Map<String, dynamic>;

                              String titulo = data['titulo'] ?? 'Sem Título';
                              String categoria = data['categoria'] ?? 'Sem Categoria';
                              String descricao = data['descricao'] ?? '';
                              String idOcorrencia = item.id;

                              return GestureDetector(
                                onTap: () {
                                  _abrirMapa(idOcorrencia);
                                },
                                child: Card(
                                  elevation: 3,
                                  margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  child: ListTile(
                                    title: Text(
                                      titulo,
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text("Categoria: $categoria", style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
                                        Text(descricao, maxLines: 1, overflow: TextOverflow.ellipsis),
                                      ],
                                    ),
                                    isThreeLine: true,
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        // BOTÃO DE EDITAR (NOVO)
                                        GestureDetector(
                                          onTap: () {
                                            _editarOcorrencia(idOcorrencia, data);
                                          },
                                          child: Padding(
                                            padding: EdgeInsets.all(8),
                                            child: Icon(Icons.edit, color: Colors.blue),
                                          ),
                                        ),
                                        // BOTÃO DE EXCLUIR
                                        GestureDetector(
                                          onTap: () {
                                            _excluirOcorrencia(idOcorrencia);
                                          },
                                          child: Padding(
                                            padding: EdgeInsets.all(8),
                                            child: Icon(Icons.remove_circle, color: Colors.red),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }))
                  ],
                );
            }
          }),
    );
  }
}