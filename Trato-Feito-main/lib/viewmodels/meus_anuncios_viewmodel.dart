import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/produto.dart';

class MeusAnunciosViewModel extends ChangeNotifier {
  List<Produto> meusProdutos = [];
  bool isLoading = true;

  MeusAnunciosViewModel() {
    _buscarMeusAnuncios();
  }

  void _buscarMeusAnuncios() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      isLoading = false;
      notifyListeners();
      return;
    }

    FirebaseFirestore.instance
        .collection('produtos')
        .where('vendedorId', isEqualTo: uid)
        // REMOVIDO: .orderBy('criadoEm', descending: true)
        .snapshots()
        .listen(
      (snapshot) {
        meusProdutos = snapshot.docs.map((doc) => Produto.fromFirestore(doc)).toList();
        isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        debugPrint('Erro no stream de meus anúncios: $error');
        isLoading = false;
        notifyListeners();
      },
    );
  }
}