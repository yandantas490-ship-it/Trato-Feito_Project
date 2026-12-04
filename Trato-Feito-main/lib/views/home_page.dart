import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../viewmodels/home_viewmodel.dart';
import '../widgets/categoria_item.dart';
import '../widgets/produto_card.dart';
import 'inbox_page.dart'; // Importação do Inbox
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomePage extends StatefulWidget {
  final void Function({String termo}) onBuscar;
  final ValueChanged<String> onCategoria;

  const HomePage({
    super.key,
    required this.onBuscar,
    required this.onCategoria,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final HomeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = HomeViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void buscar() {
    final termo = _viewModel.termoBusca;
    if (termo.isNotEmpty) {
      widget.onBuscar(termo: termo);
      _viewModel.limparBusca(); // Limpa o campo após enviar para a tela de busca
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 20, 28, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                
                // NOVO CABEÇALHO (Banner compacto + Botão Inbox)
                Row(
                  children: [
                    // Banner Logo Reduzido
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF174D82), Color(0xFF5B9BE6)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF1E5C9A).withOpacity(0.18),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.16),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white.withOpacity(0.28)),
                              ),
                              child: const Icon(Icons.handshake_rounded, color: Colors.white, size: 24),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'TRATO FEITO!',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 19,
                                      height: 1.1,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.5,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Seu negócio começa aqui.',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white.withOpacity(0.88),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // Botão de Inbox (Externo)
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFD0E3F9), width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: // SUBSTITUA O SEU IconButton DO INBOX POR ESTE BLOCO:
StreamBuilder<QuerySnapshot>(
  stream: FirebaseFirestore.instance.collection('chats')
      .where('participantes', arrayContains: FirebaseAuth.instance.currentUser?.uid)
      .where('lido_${FirebaseAuth.instance.currentUser?.uid}', isEqualTo: false)
      .snapshots(),
  builder: (context, snapshot) {
    // Verifica se tem alguma mensagem onde a sua flag "lido" é falsa
    final temMensagemNova = snapshot.hasData && snapshot.data!.docs.isNotEmpty;

    return Stack(
      alignment: Alignment.center,
      children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.chat_bubble_outline,
                                  color: Color(0xFF1E5C9A),
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const InboxPage(),
                                    ),
                                  );
                                },
                              ),
                              // Se tiver mensagem nova, desenha a bolinha vermelha por cima do ícone
                              if (temMensagemNova)
                                Positioned(
                                  right: 8,
                                  top: 10,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade600,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 1.5,
                                      ), // Bordinha branca pra destacar
                                    ),
                                    constraints: const BoxConstraints(
                                      minWidth: 12,
                                      minHeight: 12,
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 26),
                Text(
                  'Bem-Vindo!',
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF171B24),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Encontre produtos perto de você',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    color: const Color(0xFF5B9BE6),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _viewModel.buscaController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => buscar(),
                  decoration: InputDecoration(
                    hintText: 'O que você está procurando?',
                    prefixIcon: const Icon(
                      Icons.search,
                      size: 28,
                      color: Color(0xFF263746),
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(
                        Icons.arrow_forward_rounded,
                        color: Color(0xFF285E91),
                      ),
                      onPressed: buscar,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 17),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFF6FA8E8), width: 1.5),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFF6FA8E8), width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFF5B9BE6), width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Categorias',
                  style: GoogleFonts.poppins(fontSize: 21, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      CategoriaItem(icon: Icons.checkroom_outlined, nome: 'Roupas', onTap: widget.onCategoria),
                      CategoriaItem(icon: Icons.phone_android_outlined, nome: 'Eletrônicos', onTap: widget.onCategoria),
                      CategoriaItem(icon: Icons.sports_soccer_outlined, nome: 'Esportes', onTap: widget.onCategoria),
                      CategoriaItem(icon: Icons.home_outlined, nome: 'Casa', onTap: widget.onCategoria),
                      CategoriaItem(icon: Icons.directions_car_outlined, nome: 'Veículos', onTap: widget.onCategoria),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  'Produtos próximos',
                  style: GoogleFonts.poppins(fontSize: 21, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                _viewModel.isLoading 
    ? const Center(child: Padding(
        padding: EdgeInsets.all(20.0),
        child: CircularProgressIndicator(color: Color(0xFF5B9BE6)),
      ))
    : _viewModel.produtosProximos.isEmpty
        ? Center(child: Text('Nenhum produto próximo.', style: GoogleFonts.poppins(color: Colors.grey)))
        : Column(
            children: _viewModel.produtosProximos.map((produto) => ProdutoCard(produto: produto, localizacaoUsuario: _viewModel.localizacaoUsuarioAtual,)).toList(),
          ),
              ],
            ),
          );
        },
      ),
    );
  }
}