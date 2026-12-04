import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VerOfertasViewModel extends ChangeNotifier {
  final String produtoId;

  VerOfertasViewModel({required this.produtoId});

  // Escuta apenas os chats criados para ESTE produto específico
  Stream<QuerySnapshot> get ofertasStream {
    return FirebaseFirestore.instance
        .collection('chats')
        .where('produtoId', isEqualTo: produtoId)
        .snapshots();
  }
}