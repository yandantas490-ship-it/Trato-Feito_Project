import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import '../models/produto.dart';
import '../viewmodels/editar_anuncio_viewmodel.dart';
import '../data/categorias_data.dart';
import '../widgets/campo_bairro_autocomplete.dart';
import 'selecionar_local_page.dart';
import 'main_screen.dart';

class EditarAnuncioPage extends StatefulWidget {
  final Produto produto;

  const EditarAnuncioPage({super.key, required this.produto});

  @override
  State<EditarAnuncioPage> createState() => _EditarAnuncioPageState();
}

class _EditarAnuncioPageState extends State<EditarAnuncioPage> {
  late final EditarAnuncioViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = EditarAnuncioViewModel(produtoAtual: widget.produto);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _abrirMapa() async {
    final bairro = _viewModel.localizacaoController.text.trim();
    if (bairro.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecione um Bairro primeiro.'), backgroundColor: Colors.orange));
      return;
    }
    final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => SelecionarLocalPage(bairroInicial: bairro)));
    if (result != null && result is LatLng) {
      _viewModel.definirCoordenadasExatas(result);
    }
  }

  void _salvar() async {
    FocusScope.of(context).unfocus();
    final erro = await _viewModel.salvarAlteracoes();
    if (erro != null) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro), backgroundColor: Colors.red.shade400));
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Anúncio atualizado com sucesso!'), backgroundColor: Colors.green));
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const MainScreen()), (route) => false);
      }
    }
  }

  // Função que abre a caixa de confirmação
  void _confirmarExclusao() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Excluir Anúncio', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: const Color(0xFF171B24))),
        content: Text('Tem certeza que deseja apagar este anúncio permanentemente?', style: GoogleFonts.poppins()),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancelar', style: GoogleFonts.poppins(color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _executarExclusao();
            },
            child: Text('Excluir', style: GoogleFonts.poppins(color: const Color(0xFFE35D6A), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _executarExclusao() async {
    final erro = await _viewModel.excluirAnuncio();
    if (erro != null) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro), backgroundColor: Colors.red.shade400));
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Anúncio excluído.'), backgroundColor: Colors.orange));
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const MainScreen()), (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Editar Anúncio', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: const Color(0xFF1E5C9A))),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1E5C9A)),
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // FOTO
                Center(
                  child: GestureDetector(
                    onTap: _viewModel.selecionarNovaImagem,
                    child: Container(
                      width: 140, height: 140,
                      decoration: BoxDecoration(color: const Color(0xFFF1F5FA), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFD6E8FF), width: 2)),
                      child: ClipRRect(borderRadius: BorderRadius.circular(18), child: _construirImagem()),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton.icon(
                    onPressed: _viewModel.selecionarNovaImagem,
                    icon: const Icon(Icons.photo_camera_outlined, color: Color(0xFF1E5C9A)),
                    label: Text('Trocar foto', style: GoogleFonts.poppins(color: const Color(0xFF1E5C9A), fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 24),

                // FORMULÁRIO BÁSICO
                _campo('Nome do produto', _viewModel.nomeController),
                const SizedBox(height: 16),
                _campo('Preço (Ex: R\$ 99,90)', _viewModel.precoController, tipoTeclado: TextInputType.number),
                const SizedBox(height: 16),
                
                DropdownButtonFormField<String>(
                  value: _viewModel.categoriaSelecionada,
                  items: categoriasGlobais.map((cat) => DropdownMenuItem(value: cat, child: Text(cat, style: GoogleFonts.poppins()))).toList(),
                  onChanged: _viewModel.alterarCategoria,
                  decoration: InputDecoration(labelText: 'Categoria', labelStyle: GoogleFonts.poppins(color: Colors.grey.shade600), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF5B9BE6), width: 2))),
                ),
                const SizedBox(height: 16),
                
                // ÁREA DE LOCALIZAÇÃO (BAIRRO + MAPA)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: const Color(0xFFF8FAFF), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE2E9F2))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Local do Produto', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: const Color(0xFF1E5C9A))),
                      const SizedBox(height: 12),
                      CampoBairroAutocomplete(controller: _viewModel.localizacaoController, label: 'Bairro'),
                      const SizedBox(height: 12),
                      
                      if (!_viewModel.isLocalizacaoExata)
                        OutlinedButton.icon(
                          onPressed: _abrirMapa,
                          icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                          label: const Text('Definir local exato no mapa'),
                          style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF5B9BE6), side: const BorderSide(color: Color(0xFF5B9BE6)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), minimumSize: const Size(double.infinity, 44)),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(color: const Color(0xFFEAF3FF), borderRadius: BorderRadius.circular(10)),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle, color: Colors.green, size: 20),
                              const SizedBox(width: 8),
                              Expanded(child: Text('Local exato definido', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF285E91)))),
                              IconButton(
                                icon: const Icon(Icons.close, size: 18, color: Color(0xFFE35D6A)),
                                onPressed: _viewModel.removerCoordenadasExatas,
                                padding: EdgeInsets.zero, constraints: const BoxConstraints(),
                              )
                            ],
                          ),
                        )
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                
                // DESCRIÇÃO
                TextField(
                  controller: _viewModel.descricaoController,
                  maxLines: 4,
                  decoration: InputDecoration(labelText: 'Descrição', alignLabelWithHint: true, labelStyle: GoogleFonts.poppins(color: Colors.grey.shade600), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF5B9BE6), width: 2))),
                ),
                const SizedBox(height: 32),

                // BOTÃO SALVAR
                SizedBox(
                  width: double.infinity, height: 56,
                  child: ElevatedButton(
                    onPressed: _viewModel.isLoading ? null : _salvar,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5B9BE6), disabledBackgroundColor: const Color(0xFF5B9BE6).withOpacity(0.6), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    child: _viewModel.isLoading ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)) : Text('Salvar alterações', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 16),

                // BOTÃO EXCLUIR
                Center(
                  child: TextButton.icon(
                    onPressed: _viewModel.isLoading ? null : _confirmarExclusao,
                    icon: const Icon(Icons.delete_outline, color: Color(0xFFE35D6A)),
                    label: Text('Excluir anúncio', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFFE35D6A))),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _construirImagem() {
    if (_viewModel.novaImagem != null) {
      return Image.file(File(_viewModel.novaImagem!.path), fit: BoxFit.cover);
    } else if (widget.produto.urlImagem != null) {
      return Image.network(widget.produto.urlImagem!, fit: BoxFit.cover);
    } else {
      return Icon(Icons.add_photo_alternate_outlined, size: 50, color: Colors.grey.shade400);
    }
  }

  Widget _campo(String label, TextEditingController controller, {TextInputType? tipoTeclado}) {
    return TextField(
      controller: controller,
      keyboardType: tipoTeclado,
      decoration: InputDecoration(labelText: label, labelStyle: GoogleFonts.poppins(color: Colors.grey.shade600), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF5B9BE6), width: 2))),
    );
  }
}