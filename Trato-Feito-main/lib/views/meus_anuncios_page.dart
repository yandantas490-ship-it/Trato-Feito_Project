import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../viewmodels/meus_anuncios_viewmodel.dart';
import '../widgets/produto_card.dart';

class MeusAnunciosPage extends StatefulWidget {
  const MeusAnunciosPage({super.key});

  @override
  State<MeusAnunciosPage> createState() => _MeusAnunciosPageState();
}

class _MeusAnunciosPageState extends State<MeusAnunciosPage> {
  late final MeusAnunciosViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = MeusAnunciosViewModel();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        title: Text('Meus Anúncios', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: const Color(0xFF1E5C9A))),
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

          if (_viewModel.meusProdutos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('Você ainda não tem anúncios', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text('Seus produtos publicados aparecerão aqui.', style: GoogleFonts.poppins(color: Colors.grey.shade600)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: _viewModel.meusProdutos.length,
            itemBuilder: (context, index) {
              return ProdutoCard(produto: _viewModel.meusProdutos[index]);
            },
          );
        },
      ),
    );
  }
}