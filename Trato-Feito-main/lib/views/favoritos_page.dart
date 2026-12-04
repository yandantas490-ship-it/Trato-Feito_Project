import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../viewmodels/favoritos_viewmodel.dart';
import '../widgets/produto_card.dart';

class FavoritosPage extends StatefulWidget {
  const FavoritosPage({super.key});
  @override
  State<FavoritosPage> createState() => _FavoritosPageState();
}

class _FavoritosPageState extends State<FavoritosPage> {
  final FavoritosViewModel _viewModel = FavoritosViewModel();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        title: Text('Meus Favoritos', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: const Color(0xFF1E5C9A))),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (_viewModel.isLoading) return const Center(child: CircularProgressIndicator(color: Color(0xFF5B9BE6)));
          if (_viewModel.produtos.isEmpty) {
            return Center(
              child: Text('Nenhum favorito salvo ainda.', style: GoogleFonts.poppins(color: Colors.grey.shade600)),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: _viewModel.produtos.length,
            itemBuilder: (context, index) => ProdutoCard(produto: _viewModel.produtos[index]),
          );
        },
      ),
    );
  }
}