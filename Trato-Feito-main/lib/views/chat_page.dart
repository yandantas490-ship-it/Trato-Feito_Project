import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../viewmodels/chat_viewmodel.dart';

class ChatPage extends StatefulWidget {
  final String chatId;
  final String produtoId;
  final String produtoNome;
  final String vendedorId;
  final String nomeVendedor;
  final String compradorId;
  final String tituloTela;

  const ChatPage({
    super.key,
    required this.chatId,
    required this.produtoId,
    required this.produtoNome,
    required this.vendedorId,
    required this.nomeVendedor,
    required this.compradorId,
    required this.tituloTela,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late final ChatViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ChatViewModel(
      chatId: widget.chatId,
      produtoId: widget.produtoId,
      produtoNome: widget.produtoNome,
      vendedorId: widget.vendedorId,
      nomeVendedor: widget.nomeVendedor,
      compradorId: widget.compradorId,
    );

    final meuUid = FirebaseAuth.instance.currentUser?.uid;
    if (meuUid != null) {
      FirebaseFirestore.instance.collection('chats').doc(widget.chatId).set({
        'lido_$meuUid': true,
      }, SetOptions(merge: true));
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        title: Text(widget.tituloTela, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: const Color(0xFF1E5C9A))),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1E5C9A)),
      ),
      body: Column(
        children: [
          // ÁREA DAS MENSAGENS
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _viewModel.mensagensStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF5B9BE6)));
                }

                final mensagens = snapshot.data?.docs ?? [];

                if (mensagens.isEmpty) {
                  return Center(
                    child: Text('Nenhuma mensagem ainda.\nEnvie um "Olá" para começar!',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(color: Colors.grey.shade500)),
                  );
                }

                return ListView.builder(
                  reverse: true, 
                  padding: const EdgeInsets.all(16),
                  itemCount: mensagens.length,
                  itemBuilder: (context, index) {
                    final msg = mensagens[index].data() as Map<String, dynamic>;
                    final isMe = msg['remetenteId'] == _viewModel.meuUid;
                    final tipo = msg['tipo'] ?? 'texto'; // Compatibilidade com mensagens antigas
                    return _bolhaMensagem(msg['texto'] ?? '', isMe, tipo);
                  },
                );
              },
            ),
          ),
          
          // CAMPO DE DIGITAÇÃO E ANEXO
          ListenableBuilder(
            listenable: _viewModel,
            builder: (context, _) {
              return Container(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
                ),
                child: Row(
                  children: [
                    // Botão de Imagem (Clipe)
                    IconButton(
                      icon: const Icon(Icons.attach_file_rounded, color: Color(0xFF1E5C9A)),
                      onPressed: _viewModel.isUploadingImage ? null : _viewModel.enviarImagem,
                    ),
                    Expanded(
                      child: TextField(
                        controller: _viewModel.mensagemController,
                        decoration: InputDecoration(
                          hintText: _viewModel.isUploadingImage ? 'Enviando imagem...' : 'Digite uma mensagem...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                          filled: true,
                          fillColor: const Color(0xFFF1F5FA),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        ),
                        enabled: !_viewModel.isUploadingImage,
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      backgroundColor: const Color(0xFF5B9BE6),
                      radius: 22,
                      child: IconButton(
                        icon: _viewModel.isUploadingImage 
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                        onPressed: _viewModel.isUploadingImage ? null : () => _viewModel.enviarMensagem(_viewModel.mensagemController.text.trim()),
                      ),
                    )
                  ],
                ),
              );
            }
          )
        ],
      ),
    );
  }

  Widget _bolhaMensagem(String conteudo, bool isMe, String tipo) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: tipo == 'imagem' ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: tipo == 'imagem' ? Colors.transparent : (isMe ? const Color(0xFF5B9BE6) : const Color(0xFFEAF3FF)),
          borderRadius: BorderRadius.circular(16).copyWith(
            bottomRight: isMe ? const Radius.circular(0) : null,
            bottomLeft: !isMe ? const Radius.circular(0) : null,
          ),
        ),
        child: tipo == 'imagem'
            ? ClipRRect(
                borderRadius: BorderRadius.circular(16).copyWith(
                  bottomRight: isMe ? const Radius.circular(0) : null,
                  bottomLeft: !isMe ? const Radius.circular(0) : null,
                ),
                child: Image.network(conteudo, width: 200, height: 250, fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      width: 200, height: 250, color: const Color(0xFFF1F5FA),
                      child: const Center(child: CircularProgressIndicator(color: Color(0xFF5B9BE6))),
                    );
                  },
                ),
              )
            : Text(conteudo, style: GoogleFonts.poppins(color: isMe ? Colors.white : Colors.black87)),
      ),
    );
  }
}