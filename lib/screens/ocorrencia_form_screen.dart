import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import '../services/storage_service.dart';

class OcorrenciaFormScreen extends StatefulWidget {
  final String? idOcorrencia;
  final Map<String, dynamic>? dadosIniciais;

  const OcorrenciaFormScreen({
    Key? key,
    this.idOcorrencia,
    this.dadosIniciais
  }) : super(key: key);

  @override
  State<OcorrenciaFormScreen> createState() => _OcorrenciaFormScreenState();
}

class _OcorrenciaFormScreenState extends State<OcorrenciaFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controladores
  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _descricaoController = TextEditingController();

  final StorageService _storageService = StorageService();
  final ImagePicker _picker = ImagePicker();

  Position? _currentPosition;
  bool _isLoading = false;
  bool _isUploading = false;
  String? _selectedCategory;
  File? _imageFile;
  String? _imageUrlAntiga;

  String _mlLabels = '';

  final List<String> _categories = ['Pavimentação', 'Iluminação', 'Limpeza', 'Outros'];

  @override
  void initState() {
    super.initState();

    if (widget.dadosIniciais != null) {
      _tituloController.text = widget.dadosIniciais!['titulo'];
      _descricaoController.text = widget.dadosIniciais!['descricao'];
      _selectedCategory = widget.dadosIniciais!['categoria'];
      _imageUrlAntiga = widget.dadosIniciais!['imageUrl'];

      // Tenta recuperar tags antigas se existirem
      if (widget.dadosIniciais!.containsKey('tags')) {
        _mlLabels = "Tags salvas: " + widget.dadosIniciais!['tags'].join(', ');
      }

      GeoPoint p = widget.dadosIniciais!['localizacao'];
      _currentPosition = Position(
          longitude: p.longitude,
          latitude: p.latitude,
          timestamp: DateTime.now(),
          accuracy: 0, altitude: 0, heading: 0, speed: 0, speedAccuracy: 0,
          altitudeAccuracy: 0, headingAccuracy: 0
      );
    } else {
      _getCurrentLocation();
    }
  }

  Future<void> _processImage(File image) async {
    setState(() => _mlLabels = "Analisando imagem...");

    try {
      final inputImage = InputImage.fromFile(image);
      final ImageLabelerOptions options = ImageLabelerOptions(confidenceThreshold: 0.7);
      final imageLabeler = ImageLabeler(options: options);

      final List<ImageLabel> labels = await imageLabeler.processImage(inputImage);

      List<String> tagList = [];
      for (ImageLabel label in labels) {
        tagList.add(label.label);
      }

      setState(() {
        if (tagList.isNotEmpty) {
          _mlLabels = "Detectado: ${tagList.join(', ')}";
        } else {
          _mlLabels = "Nenhum objeto identificado.";
        }
      });

      imageLabeler.close();
    } catch (e) {
      setState(() => _mlLabels = "Erro na análise: $e");
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
      _currentPosition = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    } catch (e) {
      print(e);
    }
    setState(() => _isLoading = false);
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source, imageQuality: 75);
    if (pickedFile != null) {
      File file = File(pickedFile.path);
      setState(() {
        _imageFile = file;
      });
      await _processImage(file);
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate() || _currentPosition == null) return;

    setState(() => _isUploading = true);
    final user = FirebaseAuth.instance.currentUser;

    String? imageUrl = _imageUrlAntiga;

    if (_imageFile != null && user != null) {
      try {
        imageUrl = await _storageService.uploadOcorrenciaImage(_imageFile!, user.uid);
      } catch (e) {
        print("Erro upload: $e");
      }
    }

    List<String> tagsParaSalvar = [];
    if (_mlLabels.startsWith("Detectado: ")) {
      tagsParaSalvar = _mlLabels.replaceAll("Detectado: ", "").split(", ");
    }

    Map<String, dynamic> dados = {
      'titulo': _tituloController.text,
      'descricao': _descricaoController.text,
      'categoria': _selectedCategory,
      'localizacao': GeoPoint(_currentPosition!.latitude, _currentPosition!.longitude),
      'imageUrl': imageUrl,
      'tags': tagsParaSalvar, // Salva as tags no banco
      'userId': user?.uid,
      'dataCriacao': widget.dadosIniciais != null ? widget.dadosIniciais!['dataCriacao'] : Timestamp.now(),
    };

    try {
      if (widget.idOcorrencia != null) {
        await FirebaseFirestore.instance.collection('ocorrencias').doc(widget.idOcorrencia).update(dados);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Atualizado com sucesso!')));
      } else {
        await FirebaseFirestore.instance.collection('ocorrencias').add(dados);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Criado com sucesso!')));
      }
      Navigator.pop(context);
    } catch (e) {
      print(e);
    }

    setState(() => _isUploading = false);
  }

  @override
  Widget build(BuildContext context) {
    bool isEditing = widget.idOcorrencia != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Editar Ocorrência' : 'Reportar Ocorrência')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _tituloController,
                decoration: InputDecoration(labelText: 'Título'),
                validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
              ),
              TextFormField(
                controller: _descricaoController,
                decoration: InputDecoration(labelText: 'Descrição'),
                maxLines: 3,
                validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
              ),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _selectedCategory = v),
                decoration: InputDecoration(labelText: 'Categoria'),
              ),
              SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(onPressed: () => _pickImage(ImageSource.camera), icon: Icon(Icons.camera), label: Text("Câmera")),
                  ElevatedButton.icon(onPressed: () => _pickImage(ImageSource.gallery), icon: Icon(Icons.photo), label: Text("Galeria")),
                ],
              ),

              SizedBox(height: 10),

              // Preview da Imagem
              if (_imageFile != null)
                Image.file(_imageFile!, height: 150)
              else if (_imageUrlAntiga != null)
                Image.network(_imageUrlAntiga!, height: 150),

              // EXIBIÇÃO DAS TAGS DO MACHINE LEARNING
              if (_mlLabels.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    _mlLabels,
                    style: TextStyle(
                        color: Colors.teal,
                        fontWeight: FontWeight.bold,
                        fontStyle: FontStyle.italic
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

              SizedBox(height: 20),

              ElevatedButton(
                onPressed: _isUploading ? null : _submitForm,
                child: _isUploading
                    ? CircularProgressIndicator()
                    : Text(isEditing ? 'Salvar Alterações' : 'Reportar'),
              )
            ],
          ),
        ),
      ),
    );
  }
}