import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/produto.dart';
import '../viewmodels/ver_ofertas_viewmodel.dart';
import 'chat_page.dart';

class VerOfertasPage extends StatefulWidget {
  final Produto produto;

  const VerOfertasPage({super.key, required this.produto});

  @override
  State<VerOfertasPage> createState() => _VerOfertasPageState();
}

class _VerOfertasPageState extends State<VerOfertasPage> {
  late final VerOfertasViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = VerOfertasViewModel(produtoId: widget.produto.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        title: Text('Ofertas: ${widget.produto.nome}', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF1E5C9A))),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1E5C9A)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _viewModel.ofertasStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF5B9BE6)));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text('Nenhuma oferta recebida ainda.', style: GoogleFonts.poppins(color: Colors.grey)));
          }

          // Ordena as conversas pela data (mais recentes primeiro)
          final docs = snapshot.data!.docs;
          docs.sort((a, b) {
            final dataA = a.data() as Map<String, dynamic>;
            final dataB = b.data() as Map<String, dynamic>;
            final timeA = (dataA['atualizadoEm'] as Timestamp?)?.toDate() ?? DateTime.now();
            final timeB = (dataB['atualizadoEm'] as Timestamp?)?.toDate() ?? DateTime.now();
            return timeB.compareTo(timeA);
          });

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final chat = docs[index].data() as Map<String, dynamic>;
              final chatId = docs[index].id;
              
              // Como estamos na aba de ofertas, quem está vendo a tela é SEMPRE o vendedor.
              // Portanto, a "outra pessoa" é o comprador.
              final nomeComprador = chat['nomeComprador'] ?? 'Comprador';
              final ultimaMensagem = chat['ultimaMensagem'] ?? '';

              return InkWell(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => ChatPage(
                    chatId: chatId,
                    produtoId: chat['produtoId'] ?? '',
                    produtoNome: chat['produtoNome'] ?? '',
                    vendedorId: chat['vendedorId'] ?? '',
                    nomeVendedor: chat['nomeVendedor'] ?? '',
                    compradorId: chat['compradorId'] ?? '',
                    tituloTela: nomeComprador, // Mostra o nome do comprador na tela de chat
                  )));
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE1E8F0))),
                  child: Row(
                    children: [
                      CircleAvatar(backgroundColor: const Color(0xFFD6E8FF), child: Text(nomeComprador[0], style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: const Color(0xFF285E91)))),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(nomeComprador, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text(ultimaMensagem, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade700)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}