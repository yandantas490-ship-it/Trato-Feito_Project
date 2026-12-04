import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:latlong2/latlong.dart';

class PerfilViewModel extends ChangeNotifier {
  final TextEditingController nomeController = TextEditingController();
  final TextEditingController enderecoController = TextEditingController(); // Usado para o Bairro

  bool isLoading = true;
  String? errorMessage;
  
  // NOVAS Variáveis do Mapa
  LatLng? coordenadasExatas;
  bool isLocalizacaoExata = false;

  String get nome => nomeController.text;
  String get endereco => enderecoController.text;
  String email= '';

  PerfilViewModel() {
    _carregarDadosPerfil();
  }

  Future<void> _carregarDadosPerfil() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    email = user.email ?? '';

    try {
      final doc = await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        nomeController.text = data['nome'] ?? '';
        enderecoController.text = data['endereco'] ?? '';
        
        // Carrega as coordenadas se existirem no banco
        isLocalizacaoExata = data['isLocalizacaoExata'] ?? false;
        if (isLocalizacaoExata && data['latitude'] != null && data['longitude'] != null) {
          coordenadasExatas = LatLng(data['latitude'], data['longitude']);
        }
      }
    } catch (e) {
      errorMessage = 'Erro ao carregar perfil: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // NOVAS Funções do Mapa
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

  Future<String?> salvarAlteracoes() async {
    if (nomeController.text.trim().isEmpty || enderecoController.text.trim().isEmpty) {
      return 'Nome e bairro são obrigatórios.';
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'Usuário não logado.';

    try {
      isLoading = true;
      notifyListeners();

      await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).update({
        'nome': nomeController.text.trim(),
        'endereco': enderecoController.text.trim(),
        'latitude': coordenadasExatas?.latitude,
        'longitude': coordenadasExatas?.longitude,
        'isLocalizacaoExata': isLocalizacaoExata,
      });

      return null;
    } catch (e) {
      return 'Erro ao salvar perfil: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> deslogar() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  void dispose() {
    nomeController.dispose();
    enderecoController.dispose();
    super.dispose();
  }
}