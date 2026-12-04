import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class AnunciarViewModel extends ChangeNotifier {
  final TextEditingController nomeController = TextEditingController();
  final TextEditingController precoController = TextEditingController();
  final TextEditingController descricaoController = TextEditingController();
  final TextEditingController localizacaoController = TextEditingController(); // Guarda o nome do bairro

  String categoriaSelecionada = 'Selecione';
  XFile? imagemProduto;
  bool isLoading = false;
  
  // NOVAS VARIÁVEIS DE GEOLOCALIZAÇÃO
  LatLng? coordenadasExatas;
  bool isLocalizacaoExata = false;

  final ImagePicker _picker = ImagePicker();
  final String _imgBbApiKey = '6136c736333b1503c01eccbb7f5e48f5'; // SUA CHAVE DO IMGBB AQUI

  void alterarCategoria(String? novaCategoria) {
    if (novaCategoria != null) {
      categoriaSelecionada = novaCategoria;
      notifyListeners();
    }
  }

  Future<void> selecionarImagem() async {
    final XFile? foto = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 800,
      maxHeight: 800,
    );
    if (foto != null) {
      imagemProduto = foto;
      notifyListeners();
    }
  }
  
  // NOVA FUNÇÃO: Guarda a coordenada que o usuário escolheu no mapa interativo
  void definirCoordenadasExatas(LatLng coordenadas) {
    coordenadasExatas = coordenadas;
    isLocalizacaoExata = true;
    notifyListeners();
  }
  
  // NOVA FUNÇÃO: O usuário pode desistir do local exato e voltar só para o bairro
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
        final responseData = await response.stream.bytesToString();
        final json = jsonDecode(responseData);
        return json['data']['url']; 
      }
    } catch (e) {
      debugPrint('Erro no upload do ImgBB: $e');
    }
    return null;
  }

  Future<String?> publicarAnuncio() async {
    if (nomeController.text.trim().isEmpty || precoController.text.trim().isEmpty || localizacaoController.text.trim().isEmpty) {
      return 'Preencha o nome, preço e a localização (bairro).';
    }
    if (categoriaSelecionada == 'Selecione') return 'Escolha uma categoria.';
    if (imagemProduto == null) return 'Selecione uma foto para o produto.';

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'Você precisa estar logado.';

    try {
      isLoading = true;
      notifyListeners();

      final urlImagem = await _fazerUploadImgBB(File(imagemProduto!.path));
      if (urlImagem == null) return 'Falha ao enviar a imagem.';

      final docUsuario = await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).get();
      final nomeLoja = docUsuario.data()?['nome'] ?? 'Vendedor';

      // SALVA TUDO NO FIREBASE, INCLUINDO AS COORDENADAS (Se existirem)
      await FirebaseFirestore.instance.collection('produtos').add({
        'vendedorId': user.uid,
        'nome': nomeController.text.trim(),
        'preco': precoController.text.trim(),
        'loja': nomeLoja,
        'categoria': categoriaSelecionada,
        'descricao': descricaoController.text.trim(),
        'localizacao': localizacaoController.text.trim(),
        'urlImagem': urlImagem,
        'criadoEm': FieldValue.serverTimestamp(),
        'latitude': coordenadasExatas?.latitude,
        'longitude': coordenadasExatas?.longitude,
        'isLocalizacaoExata': isLocalizacaoExata,
      });

      return null;
    } catch (e) {
      return 'Erro ao publicar: $e';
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