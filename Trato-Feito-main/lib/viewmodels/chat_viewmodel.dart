import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class ChatViewModel extends ChangeNotifier {
  final String chatId;
  final String produtoId;
  final String produtoNome;
  final String vendedorId;
  final String nomeVendedor;
  final String compradorId;

  final String meuUid;
  final TextEditingController mensagemController = TextEditingController();
  
  bool isUploadingImage = false;
  final ImagePicker _picker = ImagePicker();
  final String _imgBbApiKey = '6136c736333b1503c01eccbb7f5e48f5'; // SUA CHAVE DO IMGBB AQUI

  ChatViewModel({
    required this.chatId,
    required this.produtoId,
    required this.produtoNome,
    required this.vendedorId,
    required this.nomeVendedor,
    required this.compradorId,
  }) : meuUid = FirebaseAuth.instance.currentUser?.uid ?? '';

  Stream<QuerySnapshot> get mensagensStream {
    return FirebaseFirestore.instance
        .collection('chats')
        .doc(chatId)
        .collection('mensagens')
        .orderBy('enviadoEm', descending: true)
        .snapshots();
  }

  Future<void> enviarMensagem(String texto, {bool isImagem = false}) async {
    if (texto.isEmpty) return;
    if (!isImagem) mensagemController.clear(); 

    try {
      final docUsuario = await FirebaseFirestore.instance.collection('usuarios').doc(meuUid).get();
      final meuNome = docUsuario.data()?['nome'] ?? 'Usuário';

      final chatRef = FirebaseFirestore.instance.collection('chats').doc(chatId);
      final previewMensagem = isImagem ? '📷 Imagem' : texto;

      await chatRef.set({
        'produtoId': produtoId,
        'produtoNome': produtoNome,
        'vendedorId': vendedorId,
        'compradorId': compradorId,
        if (meuUid == compradorId) 'nomeComprador': meuNome,
        if (meuUid == vendedorId) 'nomeVendedor': meuNome,
        'participantes': [compradorId, vendedorId],
        'ultimaMensagem': previewMensagem,
        'atualizadoEm': FieldValue.serverTimestamp(),
        'lido_$compradorId': meuUid == compradorId,
        'lido_$vendedorId': meuUid == vendedorId,
      }, SetOptions(merge: true));

      await chatRef.collection('mensagens').add({
        'texto': texto,
        'remetenteId': meuUid,
        'enviadoEm': FieldValue.serverTimestamp(),
        'tipo': isImagem ? 'imagem' : 'texto',
      });
    } catch (e) {
      debugPrint('Erro ao enviar mensagem: $e');
    }
  }

  Future<void> enviarImagem() async {
    try {
      final XFile? foto = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 60, // Comprime a imagem (reduz tamanho)
        maxWidth: 800, // Limita largura
        maxHeight: 800, // Limita altura (re-encode remove EXIF natural)
      );

      if (foto == null) return;

      isUploadingImage = true;
      notifyListeners();

      final File arquivo = File(foto.path);
      final uri = Uri.parse('https://api.imgbb.com/1/upload');
      final request = http.MultipartRequest('POST', uri)
        ..fields['key'] = _imgBbApiKey
        ..files.add(await http.MultipartFile.fromPath('image', arquivo.path));

      final response = await request.send();
      
      if (response.statusCode == 200) {
        final json = jsonDecode(await response.stream.bytesToString());
        final urlImagem = json['data']['url']; 
        await enviarMensagem(urlImagem, isImagem: true);
      } else {
        debugPrint('Falha no upload de imagem ImgBB.');
      }
    } catch (e) {
      debugPrint('Erro no envio de imagem: $e');
    } finally {
      isUploadingImage = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    mensagemController.dispose();
    super.dispose();
  }
}