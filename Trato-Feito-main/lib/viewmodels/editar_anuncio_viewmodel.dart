import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../models/produto.dart';
import '../data/categorias_data.dart';

class EditarAnuncioViewModel extends ChangeNotifier {
  final Produto produtoAtual;
  final ImagePicker _picker = ImagePicker();

  late TextEditingController nomeController;
  late TextEditingController precoController;
  late TextEditingController descricaoController;
  late TextEditingController localizacaoController;

  late String categoriaSelecionada;
  XFile? novaImagem;
  bool isLoading = false;
  
  // Variáveis de Geolocalização
  LatLng? coordenadasExatas;
  bool isLocalizacaoExata = false;

  final String _imgBbApiKey = '6136c736333b1503c01eccbb7f5e48f5'; // SUA CHAVE DO IMGBB AQUI

  EditarAnuncioViewModel({required this.produtoAtual}) {
    nomeController = TextEditingController(text: produtoAtual.nome);
    precoController = TextEditingController(text: produtoAtual.preco);
    descricaoController = TextEditingController(text: produtoAtual.descricao);
    localizacaoController = TextEditingController(text: produtoAtual.localizacao);
    
    if (categoriasGlobais.contains(produtoAtual.categoria)) {
      categoriaSelecionada = produtoAtual.categoria;
    } else {
      categoriaSelecionada = 'Outros';
    }

    // Carrega a geolocalização se já existir
    isLocalizacaoExata = produtoAtual.isLocalizacaoExata;
    if (isLocalizacaoExata && produtoAtual.latitude != null && produtoAtual.longitude != null) {
      coordenadasExatas = LatLng(produtoAtual.latitude!, produtoAtual.longitude!);
    }
  }

  Future<void> selecionarNovaImagem() async {
    final XFile? foto = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70, maxWidth: 800, maxHeight: 800);
    if (foto != null) {
      novaImagem = foto;
      notifyListeners();
    }
  }

  void alterarCategoria(String? novaCategoria) {
    if (novaCategoria != null) {
      categoriaSelecionada = novaCategoria;
      notifyListeners();
    }
  }

  // Funções do Mapa
  void definirCoordenadasExatas(LatLng coordenadas) {
    coordenadasExatas = coordenadas;
    isLocalizacaoExata = true;
    notifyListeners();
  }

  void removerCoordenadasExatas() {
    coordenadasExatas = null;
    isLocalizacaoExata = false;
    notifyListeners();
  }

  Future<String?> _fazerUploadImgBB(File arquivo) async {
    try {
      final uri = Uri.parse('https://api.imgbb.com/1/upload');
      final request = http.MultipartRequest('POST', uri)
        ..fields['key'] = _imgBbApiKey
        ..files.add(await http.MultipartFile.fromPath('image', arquivo.path));
      final response = await request.send();
      
      if (response.statusCode == 200) {
        final json = jsonDecode(await response.stream.bytesToString());
        return json['data']['url']; 
      }
    } catch (e) {
      debugPrint('Erro no ImgBB: $e');
    }
    return null;
  }

  Future<String?> salvarAlteracoes() async {
    if (nomeController.text.trim().isEmpty || precoController.text.trim().isEmpty || localizacaoController.text.trim().isEmpty) {
      return 'Preencha o nome, preço e localização.';
    }

    try {
      isLoading = true;
      notifyListeners();

      String? urlImagemFinal = produtoAtual.urlImagem;
      if (novaImagem != null) {
        final novaUrl = await _fazerUploadImgBB(File(novaImagem!.path));
        if (novaUrl == null) return 'Falha ao enviar a nova imagem.';
        urlImagemFinal = novaUrl;
      }

      await FirebaseFirestore.instance.collection('produtos').doc(produtoAtual.id).update({
        'nome': nomeController.text.trim(),
        'preco': precoController.text.trim(),
        'descricao': descricaoController.text.trim(),
        'categoria': categoriaSelecionada,
        'localizacao': localizacaoController.text.trim(),
        'urlImagem': urlImagemFinal,
        'latitude': coordenadasExatas?.latitude,
        'longitude': coordenadasExatas?.longitude,
        'isLocalizacaoExata': isLocalizacaoExata,
      });

      return null;
    } catch (e) {
      return 'Erro ao salvar alterações: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // NOVA FUNÇÃO: Exclui o anúncio do Firestore
  Future<String?> excluirAnuncio() async {
    try {
      isLoading = true;
      notifyListeners();
      await FirebaseFirestore.instance.collection('produtos').doc(produtoAtual.id).delete();
      return null;
    } catch (e) {
      return 'Erro ao excluir anúncio: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    nomeController.dispose();
    precoController.dispose();
    descricaoController.dispose();
    localizacaoController.dispose();
    super.dispose();
  }
}