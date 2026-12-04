import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../viewmodels/search_viewmodel.dart';
import '../widgets/produto_card.dart';

class SearchPage extends StatefulWidget {
  final String initialQuery;

  const SearchPage({super.key, this.initialQuery = ''});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final SearchViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SearchViewModel();
    _viewModel.inicializar(widget.initialQuery);
  }

  @override
  void didUpdateWidget(covariant SearchPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialQuery != widget.initialQuery) {
      _viewModel.atualizarBuscaExterna(widget.initialQuery);
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF3FF),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFC7DFFF)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: Color(0xFF1E5C9A),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.search_rounded, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Buscar',
                        style: GoogleFonts.poppins(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF1E5C9A),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Encontre produtos por nome ou categoria',
                  style: GoogleFonts.poppins(fontSize: 15, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 22),
                TextField(
                  controller: _viewModel.buscaController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _viewModel.realizarBusca(),
                  decoration: InputDecoration(
                    hintText: 'O que você está procurando?',
                    prefixIcon: const Icon(Icons.search, color: Color(0xFF285E91), size: 26),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.arrow_forward_rounded, color: Color(0xFF285E91)),
                      onPressed: _viewModel.realizarBusca,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 17),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFD0E3F9))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFD0E3F9))),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF5B9BE6), width: 2)),
                  ),
                ),
                
                if (_viewModel.termoBuscado.isNotEmpty) ...[
                  const SizedBox(height: 26),
                  Text(
                    _viewModel.resultados.isEmpty
                        ? 'Nenhum produto encontrado'
                        : '${_viewModel.resultados.length} produto(s) encontrado(s)',
                    style: GoogleFonts.poppins(fontSize: 19, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  if (_viewModel.resultados.isEmpty)
                    _semResultados()
                  else
                    ..._viewModel.resultados.map((produto) => ProdutoCard(produto: produto)),
                ] else ...[
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Histórico de buscas', style: GoogleFonts.poppins(fontSize: 19, fontWeight: FontWeight.w700)),
                      if (_viewModel.historico.isNotEmpty)
                        TextButton(
                          onPressed: _viewModel.limparHistorico,
                          child: Text('Limpar', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF5B9BE6))),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_viewModel.historico.isEmpty)
                    _historicoVazio()
                  else
                    ..._viewModel.historico.map((busca) => _itemHistorico(busca)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _historicoVazio() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 45, horizontal: 20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE1E8F0))),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(color: Color(0xFFE4F0FF), shape: BoxShape.circle),
            child: const Icon(Icons.history, size: 30, color: Color(0xFF5B9BE6)),
          ),
          const SizedBox(height: 14),
          Text('Nenhuma busca recente', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 5),
          Text('Suas pesquisas aparecerão aqui.', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _itemHistorico(String busca) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE6ECF3))),
      child: ListTile(
        leading: Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(color: Color(0xFFEAF3FF), shape: BoxShape.circle),
          child: const Icon(Icons.history, color: Color(0xFF5B9BE6)),
        ),
        title: Text(busca, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
        trailing: IconButton(icon: const Icon(Icons.close, size: 20, color: Colors.grey), onPressed: () => _viewModel.removerBusca(busca)),
        onTap: () => _viewModel.realizarBuscaPorTermo(busca),
      ),
    );
  }

  Widget _semResultados() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 45, horizontal: 20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE1E8F0))),
      child: Column(
        children: [
          Icon(Icons.search_off, size: 60, color: Colors.grey.shade400),
          const SizedBox(height: 14),
          Text('Nenhum produto encontrado', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text('Tente buscar por outro termo.', textAlign: TextAlign.center, style: GoogleFonts.poppins(color: Colors.grey)),
        ],
      ),
    );
  }
}