import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/produto.dart';
import '../data/produtos_data.dart';

class FavoritosViewModel extends ChangeNotifier {
  List<Produto> produtos = [];
  bool isLoading = false;

  FavoritosViewModel() {
    _buscarFavoritosNoBanco();
    // Se o usuário desfavoritar algo na tela, a lista se atualiza sozinha
    favoritosNotifier.addListener(_buscarFavoritosNoBanco);
  }

  Future<void> _buscarFavoritosNoBanco() async {
    final ids = favoritosNotifier.value.toList();
    if (ids.isEmpty) {
      produtos = [];
      notifyListeners();
      return;
    }

    isLoading = true;
    notifyListeners();

    // Baixa os produtos do banco e filtra apenas os que o usuário favoritou
    final snapshot = await FirebaseFirestore.instance.collection('produtos').get();
    produtos = snapshot.docs
        .map((doc) => Produto.fromFirestore(doc))
        .where((p) => ids.contains(p.id))
        .toList();

    isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    favoritosNotifier.removeListener(_buscarFavoritosNoBanco);
    super.dispose();
  }
}