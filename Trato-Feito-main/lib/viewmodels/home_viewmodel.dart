import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/produto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:latlong2/latlong.dart';
import '../data/coordenadas_bairros.dart';

class HomeViewModel extends ChangeNotifier {
  final TextEditingController buscaController = TextEditingController();
  
  List<Produto> produtosProximos = [];
  bool isLoading = true;

  HomeViewModel() {
    _ouvirProdutosFirestore();
    buscarLocalizacaoUsuarioLogado();
  }

  void _ouvirProdutosFirestore() {
    // Fica escutando a coleção em tempo real, ordenando pelos mais recentes
    FirebaseFirestore.instance
        .collection('produtos')
        .orderBy('criadoEm', descending: true)
        .snapshots()
        .listen((snapshot) {
      
      // Converte os documentos recebidos para a nossa lista de objetos Produto
      produtosProximos = snapshot.docs.map((doc) => Produto.fromFirestore(doc)).toList();
      
      isLoading = false;
      notifyListeners(); // Avisa a tela que chegou dado novo!
    });
  }

  String get termoBusca => buscaController.text.trim();

  void limparBusca() {
    buscaController.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    buscaController.dispose();
    super.dispose();
  }

  LatLng? localizacaoUsuarioAtual;

  // Chame esta função dentro do construtor ou do init da sua HomeViewModel
  Future<void> buscarLocalizacaoUsuarioLogado() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        
        // 1. Tenta pegar a coordenada exata salva no banco
        if (data['latitude'] != null && data['longitude'] != null) {
          localizacaoUsuarioAtual = LatLng(data['latitude'], data['longitude']);
        } 
        // 2. Fallback: Se ele só tem texto, pega o centro do bairro no dicionário
        else if (data['endereco'] != null) {
          localizacaoUsuarioAtual = coordenadasBairros[data['endereco']];
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Erro ao ler localizacao do usuario: $e');
    }
  }

}