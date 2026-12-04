import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

class CadastroViewModel extends ChangeNotifier {
  final TextEditingController nomeController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController senhaController = TextEditingController();
  final TextEditingController enderecoController = TextEditingController(); // Bairro

  bool isLoading = false;
  
  // NOVAS Variáveis do Mapa
  LatLng? coordenadasExatas;
  bool isLocalizacaoExata = false;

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

  Future<String?> cadastrar() async {
    if (nomeController.text.trim().isEmpty || emailController.text.trim().isEmpty || senhaController.text.trim().isEmpty || enderecoController.text.trim().isEmpty) {
      return 'Preencha todos os campos.';
    }

    try {
      isLoading = true;
      notifyListeners();

      // 1. Cria o usuário na Autenticação
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: senhaController.text.trim(),
      );

      // 2. Salva os dados e COORDENADAS no Firestore
      await FirebaseFirestore.instance.collection('usuarios').doc(userCredential.user!.uid).set({
        'nome': nomeController.text.trim(),
        'email': emailController.text.trim(),
        'endereco': enderecoController.text.trim(),
        'criadoEm': FieldValue.serverTimestamp(),
        'latitude': coordenadasExatas?.latitude,
        'longitude': coordenadasExatas?.longitude,
        'isLocalizacaoExata': isLocalizacaoExata,
      });

      return null; // Sucesso
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') return 'A senha é muito fraca.';
      if (e.code == 'email-already-in-use') return 'Este e-mail já está cadastrado.';
      if (e.code == 'invalid-email') return 'E-mail inválido.';
      return 'Erro no cadastro: ${e.message}';
    } catch (e) {
      return 'Erro inesperado: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    nomeController.dispose();
    emailController.dispose();
    senhaController.dispose();
    enderecoController.dispose();
    super.dispose();
  }
}