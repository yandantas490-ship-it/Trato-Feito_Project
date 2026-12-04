import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class InboxViewModel extends ChangeNotifier {
  final String meuUid = FirebaseAuth.instance.currentUser?.uid ?? '';

  // Escuta todos os chats onde o UID do usuário está na lista de participantes
  Stream<QuerySnapshot> get meusChatsStream {
    return FirebaseFirestore.instance
        .collection('chats')
        .where('participantes', arrayContains: meuUid)
        .snapshots();
  }
}