import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../viewmodels/loja_perfil_viewmodel.dart';
import '../widgets/produto_card.dart';

class LojaPerfilPage extends StatefulWidget {
  final String vendedorId;
  final String nomeLoja;

  const LojaPerfilPage({super.key, required this.vendedorId, required this.nomeLoja});

  @override
  State<LojaPerfilPage> createState() => _LojaPerfilPageState();
}

class _LojaPerfilPageState extends State<LojaPerfilPage> {
  late final LojaPerfilViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    // Inicializa a ViewModel passando o ID do Vendedor que veio da tela anterior
    _viewModel = LojaPerfilViewModel(vendedorId: widget.vendedorId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        title: Text(widget.nomeLoja, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: const Color(0xFF1E5C9A))),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1E5C9A)),
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (_viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF5B9BE6)));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // CABEÇALHO DO VENDEDOR
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: const Color(0xFFD6E8FF),
                        child: Text(
                          widget.nomeLoja.isNotEmpty ? widget.nomeLoja[0].toUpperCase() : 'L',
                          style: GoogleFonts.poppins(fontSize: 36, fontWeight: FontWeight.w700, color: const Color(0xFF285E91)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(widget.nomeLoja, style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.location_on_outlined, size: 16, color: Colors.grey.shade600),
                          const SizedBox(width: 4),
                          Text(_viewModel.endereco, style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade600)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // BADGE DE QUANTIDADE DE ANÚNCIOS
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(color: const Color(0xFFEAF3FF), borderRadius: BorderRadius.circular(20)),
                        child: Text('${_viewModel.produtos.length} anúncios ativos', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF285E91))),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                
                // LISTA DE PRODUTOS DA LOJA
                Text('Vitrine do vendedor', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                
                if (_viewModel.produtos.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Text('Nenhum produto encontrado.', style: GoogleFonts.poppins(color: Colors.grey)),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true, // Importante para usar ListView dentro de ScrollView
                    physics: const NeverScrollableScrollPhysics(), // Desativa o scroll interno
                    itemCount: _viewModel.produtos.length,
                    itemBuilder: (context, index) {
                      return ProdutoCard(produto: _viewModel.produtos[index]);
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}