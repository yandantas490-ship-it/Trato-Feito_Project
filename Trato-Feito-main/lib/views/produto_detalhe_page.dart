import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/produto.dart';
import '../data/produtos_data.dart';
import 'chat_page.dart';
import 'loja_perfil_page.dart';
import 'editar_anuncio_page.dart';
import 'ver_ofertas_page.dart';
import 'mapa_page.dart';
import 'package:latlong2/latlong.dart';
import '../data/coordenadas_bairros.dart';
import 'ver_rota_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProdutoDetalhePage extends StatelessWidget {
  final Produto produto;

  const ProdutoDetalhePage({super.key, required this.produto});

  @override
  Widget build(BuildContext context) {
    // Pegamos o UID do usuário logado agora mesmo
    final meuUid = FirebaseAuth.instance.currentUser?.uid ?? '';
    // Verificamos se o anúncio é do usuário logado batendo o ID real do banco
    final bool isMeuAnuncio = produto.vendedorId == meuUid;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1E5C9A)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (!isMeuAnuncio)
            ValueListenableBuilder<Set<String>>(
              valueListenable: favoritosNotifier,
              builder: (context, favoritos, _) {
                final favoritado = favoritos.contains(produto.id);
                return IconButton(
                  icon: Icon(
                    favoritado ? Icons.favorite : Icons.favorite_border,
                    color: favoritado ? const Color(0xFFE35D6A) : const Color(0xFF1E5C9A),
                  ),
                  onPressed: () => alternarFavorito(produto.id),
                );
              },
            ),
          IconButton(icon: const Icon(Icons.share_outlined, color: Color(0xFF1E5C9A)), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGEM REAL DO PRODUTO (IMGBB)
            produto.urlImagem != null
                ? Image.network(
                    produto.urlImagem!,
                    width: double.infinity,
                    height: 300,
                    fit: BoxFit.cover,
                  )
                : Container(
                    width: double.infinity,
                    height: 300,
                    color: const Color(0xFFF1F5FA),
                    child: Center(child: Icon(Icons.shopping_bag_outlined, size: 100, color: Colors.grey.shade400)),
                  ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFFEAF3FF), borderRadius: BorderRadius.circular(8)),
                    child: Text(produto.categoria, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF285E91))),
                  ),
                  const SizedBox(height: 12),
                  Text(produto.nome, style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700, color: const Color(0xFF171B24))),
                  const SizedBox(height: 8),
                  Text(produto.preco.trim().startsWith('R\$') ? produto.preco : 'R\$ ${produto.preco}', style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w800, color: const Color(0xFF1E5C9A))),
                  const SizedBox(height: 24),

Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5FA),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFD6E8FF)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: const Icon(Icons.location_on, color: Color(0xFFE35D6A), size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Localização', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600)),
                                  Text(produto.localizacao.isNotEmpty ? produto.localizacao : 'Feira de Santana', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF171B24))),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            // Botão 1: Ver no Mapa
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.map_outlined, size: 18),
                                label: Text('Ver no mapa', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF1E5C9A),
                                  side: const BorderSide(color: Color(0xFF1E5C9A)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                onPressed: () {
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => MapaPage(produto: produto)));
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Botão 2: Como Chegar (Rota)
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.directions_outlined, size: 18),
                                label: Text('Como chegar', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF5B9BE6),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                onPressed: () async {
                                  // 1. Loading
                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (_) => const Center(child: CircularProgressIndicator(color: Color(0xFF5B9BE6))),
                                  );

                                  try {
                                    // 2. Coordenada do Produto
                                    LatLng? localProduto;
                                    if (produto.latitude != null && produto.longitude != null) {
                                      localProduto = LatLng(produto.latitude!, produto.longitude!);
                                    } else {
                                      localProduto = coordenadasBairros[produto.localizacao];
                                    }

                                    // 3. Coordenada do Usuário Logado
                                    LatLng? localUsuario;
                                    final user = FirebaseAuth.instance.currentUser;
                                    if (user != null) {
                                      final doc = await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).get();
                                      if (doc.exists) {
                                        final data = doc.data()!;
                                        if (data['latitude'] != null && data['longitude'] != null) {
                                          localUsuario = LatLng(data['latitude'], data['longitude']);
                                        } else if (data['endereco'] != null) {
                                          localUsuario = coordenadasBairros[data['endereco']];
                                        }
                                      }
                                    }

                                    // 4. Remove o Loading
                                    if (context.mounted) Navigator.pop(context);

                                    // 5. Validação
                                    if (localProduto == null) {
                                      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Localização do produto não encontrada.')));
                                      return;
                                    }
                                    if (localUsuario == null) {
                                      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sua localização não está definida no perfil.')));
                                      return;
                                    }

                                    // 6. Navega para a Rota
                                    if (context.mounted) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => VerRotaPage(
                                            localUsuario: localUsuario!,
                                            localProduto: localProduto!,
                                            nomeProduto: produto.nome,
                                          ),
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      Navigator.pop(context); // Fecha loading
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erro ao traçar rota.')));
                                    }
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  InkWell(
                    onTap: isMeuAnuncio 
                        ? null 
                        : () => Navigator.push(context, MaterialPageRoute(builder: (_) => LojaPerfilPage(
                          vendedorId: produto.vendedorId,
                          nomeLoja: produto.loja,
                          ))),
                    borderRadius: BorderRadius.circular(12),
                    child: Row(
                      children: [
                        Container(width: 48, height: 48, decoration: const BoxDecoration(color: Color(0xFFD6E8FF), shape: BoxShape.circle), child: const Icon(Icons.storefront, color: Color(0xFF285E91))),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(isMeuAnuncio ? 'Seu Anúncio' : produto.loja, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
                              if (!isMeuAnuncio)
                                Text('Ver perfil da loja', style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF5B9BE6))),
                            ],
                          ),
                        ),
                        if (!isMeuAnuncio) const Icon(Icons.chevron_right, color: Colors.grey),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  Text('Descrição', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  // DESCRIÇÃO REAL DO BANCO
                  Text(
                    produto.descricao,
                    style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade700, height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))]),
        child: Row(
          children: isMeuAnuncio
              ? [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditarAnuncioPage(produto: produto))),
                      icon: const Icon(Icons.edit_outlined),
                      label: Text('Editar', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEAF3FF), foregroundColor: const Color(0xFF1E5C9A), elevation: 0, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2, 
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VerOfertasPage(produto: produto))), 
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5B9BE6), foregroundColor: Colors.white, elevation: 0, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), 
                      child: Text('Ver Ofertas', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700))
                    )
                  ),
                ]
              : [
                  Expanded(
                    child: ElevatedButton.icon(
                      // BOTÃO CHAT ATUALIZADO PARA O FIREBASE
                      onPressed: () {
                        // Cria um ID único para esse comprador conversando sobre esse produto específico
                        final chatId = '${meuUid}_${produto.id}'; 

                        Navigator.push(context, MaterialPageRoute(builder: (_) => ChatPage(
                          chatId: chatId,
                          produtoId: produto.id,
                          produtoNome: produto.nome,
                          vendedorId: produto.vendedorId,
                          nomeVendedor: produto.loja,
                          compradorId: meuUid,
                          tituloTela: produto.loja, // Exibe o nome do vendedor no topo
                        )));
                      },
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: Text('Chat', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEAF3FF), foregroundColor: const Color(0xFF1E5C9A), elevation: 0, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2, 
                    child: ElevatedButton(
                      onPressed: () {}, 
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5B9BE6), foregroundColor: Colors.white, elevation: 0, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), 
                      child: Text('Fazer Oferta', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700))
                    )
                  ),
                ],
        ),
      ),
    );
  }
}