import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../viewmodels/inbox_viewmodel.dart';
import 'chat_page.dart';

class InboxPage extends StatefulWidget {
  const InboxPage({super.key});

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  late final InboxViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = InboxViewModel();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        title: Text('Mensagens', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: const Color(0xFF1E5C9A))),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1E5C9A)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _viewModel.meusChatsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF5B9BE6)));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text('Nenhuma conversa encontrada.', style: GoogleFonts.poppins(color: Colors.grey)));
          }

          // Ordena as conversas pela data da última atualização (mais recentes primeiro)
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
              
              // Descobre se eu sou o comprador ou o vendedor neste chat específico
              final souComprador = chat['compradorId'] == _viewModel.meuUid;
              
              // Se eu sou o comprador, a outra pessoa é o vendedor. Se não, é o contrário.
              final nomeOutraPessoa = souComprador ? (chat['nomeVendedor'] ?? 'Vendedor') : (chat['nomeComprador'] ?? 'Comprador');
              final ultimaMensagem = chat['ultimaMensagem'] ?? '';
              final produtoNome = chat['produtoNome'] ?? 'Produto';

              return InkWell(
                onTap: () {
                  // Abre o chat passando TODOS os dados que o documento salvou
                  Navigator.push(context, MaterialPageRoute(builder: (_) => ChatPage(
                    chatId: chatId,
                    produtoId: chat['produtoId'] ?? '',
                    produtoNome: produtoNome,
                    vendedorId: chat['vendedorId'] ?? '',
                    nomeVendedor: chat['nomeVendedor'] ?? '',
                    compradorId: chat['compradorId'] ?? '',
                    tituloTela: nomeOutraPessoa,
                  )));
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE1E8F0))),
                  child: Row(
                    children: [
                      CircleAvatar(radius: 28, backgroundColor: const Color(0xFFD6E8FF), child: Text(nomeOutraPessoa[0], style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: const Color(0xFF285E91)))),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(nomeOutraPessoa, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text(ultimaMensagem, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade600)),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: const Color(0xFFF1F5FA), borderRadius: BorderRadius.circular(6)),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.shopping_bag_outlined, size: 12, color: Color(0xFF285E91)),
                                  const SizedBox(width: 4),
                                  Text(produtoNome, style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF285E91))),
                                ],
                              ),
                            )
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