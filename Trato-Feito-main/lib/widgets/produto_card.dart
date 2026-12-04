import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/produtos_data.dart';
import '../models/produto.dart';
import '../views/produto_detalhe_page.dart';
import 'package:latlong2/latlong.dart';
import '../data/coordenadas_bairros.dart';

class ProdutoCard extends StatelessWidget {
  final Produto produto;
  final LatLng? localizacaoUsuario;

  const ProdutoCard({super.key, required this.produto, this.localizacaoUsuario});

  String _obterTextoDistancia() {
    // Se o app ainda não baixou a localização do usuário, mostra o bairro do produto
    if (localizacaoUsuario == null) return produto.localizacao; 

    LatLng? locProduto;
    
    if (produto.latitude != null && produto.longitude != null) {
      locProduto = LatLng(produto.latitude!, produto.longitude!);
    } else {
      locProduto = coordenadasBairros[produto.localizacao];
    }

    if (locProduto == null) return produto.localizacao;

    const distance = Distance();
    final metros = distance.as(LengthUnit.Meter, localizacaoUsuario!, locProduto);
    
    if (metros < 1000) {
      return '${metros.round()} m';
    } else {
      return '${(metros / 1000).toStringAsFixed(1)} km';
    }
  }

  @override
  Widget build(BuildContext context) {
    // ValueListenableBuilder garante que o coração mude de cor na mesma hora do clique
    return ValueListenableBuilder<Set<String>>(
      valueListenable: favoritosNotifier,
      builder: (context, favoritos, _) {
        final favoritado = favoritos.contains(produto.id);
        
        // 1. Descobre quem está logado e verifica se o anúncio é dele
        final meuUid = FirebaseAuth.instance.currentUser?.uid;
        final isMeuAnuncio = meuUid == produto.vendedorId;

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ProdutoDetalhePage(produto: produto)),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E9F2)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    // A IMAGEM
                    Container(
                      height: 140,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF1F5FA),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                      ),
                      child: produto.urlImagem != null
                          ? ClipRRect(
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(16),
                                topRight: Radius.circular(16),
                              ),
                              child: Image.network(
                                produto.urlImagem!,
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return const Center(child: CircularProgressIndicator(color: Color(0xFF5B9BE6)));
                                },
                                errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image_outlined, color: Colors.grey),
                              ),
                            )
                          : const Center(child: Icon(Icons.shopping_bag_outlined, color: Colors.grey, size: 40)),
                    ),
                    
                    // O BOTÃO DE FAVORITAR (Só desenha se NÃO for o meu anúncio)
                    if (!isMeuAnuncio)
                      Positioned(
                        top: 8, right: 8,
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            shape: BoxShape.circle,
                            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)]
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: Icon(
                              favoritado ? Icons.favorite : Icons.favorite_border,
                              color: favoritado ? const Color(0xFFE35D6A) : const Color(0xFF1E5C9A),
                              size: 20
                            ),
                            onPressed: () => alternarFavorito(produto.id),
                          ),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(produto.nome, maxLines: 2, overflow: TextOverflow.ellipsis, style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(produto.loja, style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade600)),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(produto.preco.trim().startsWith('R\$') ? produto.preco : 'R\$ ${produto.preco}', style: GoogleFonts.poppins(fontSize: 19, fontWeight: FontWeight.w700, color: const Color(0xFF285E91))),
                          Row(
                            children: [
                              Icon(Icons.location_on_outlined, size: 16, color: Colors.grey.shade500),
                              const SizedBox(width: 3),
                              Text(_obterTextoDistancia(), style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600)),
                            ]
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}