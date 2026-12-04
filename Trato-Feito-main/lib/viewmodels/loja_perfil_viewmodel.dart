import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/produto.dart';

class LojaPerfilViewModel extends ChangeNotifier {
  final String vendedorId;
  
  String endereco = 'Carregando...';
  List<Produto> produtos = [];
  bool isLoading = true;

  LojaPerfilViewModel({required this.vendedorId}) {
    _carregarDadosDaLoja();
  }

  Future<void> _carregarDadosDaLoja() async {
    try {
      // 1. Busca os dados do vendedor (como o endereço real dele)
      final docUsuario = await FirebaseFirestore.instance.collection('usuarios').doc(vendedorId).get();
      if (docUsuario.exists) {
        endereco = docUsuario.data()?['endereco'] ?? 'Endereço não informado';
      }

      // 2. Busca todos os produtos que este vendedor cadastrou
      // Removemos o orderBy para não exigir a criação de um "Composite Index" no Firebase
      final snapshot = await FirebaseFirestore.instance
          .collection('produtos')
          .where('vendedorId', isEqualTo: vendedorId)
          .get();

      produtos = snapshot.docs.map((doc) => Produto.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Erro ao carregar perfil da loja: $e');
      endereco = 'Erro ao carregar local';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}