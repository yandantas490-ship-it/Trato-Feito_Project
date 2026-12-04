import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import '../viewmodels/anunciar_viewmodel.dart';
import '../widgets/campo_bairro_autocomplete.dart';
import '../data/categorias_data.dart';
import 'main_screen.dart';
import 'selecionar_local_page.dart'; // NOVA IMPORTAÇÃO

class AnunciarPage extends StatefulWidget {
  const AnunciarPage({super.key});

  @override
  State<AnunciarPage> createState() => _AnunciarPageState();
}

class _AnunciarPageState extends State<AnunciarPage> {
  final AnunciarViewModel _viewModel = AnunciarViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _publicar() async {
    FocusScope.of(context).unfocus();
    final erro = await _viewModel.publicarAnuncio();

    if (erro != null) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro), backgroundColor: Colors.red.shade400));
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Anúncio publicado!'), backgroundColor: Colors.green));
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const MainScreen()), (route) => false);
      }
    }
  }

  // NOVA FUNÇÃO: Abre a tela do mapa e espera o usuário confirmar a localização
  void _abrirMapa() async {
    final bairro = _viewModel.localizacaoController.text.trim();
    if (bairro.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor, selecione um Bairro primeiro.'), backgroundColor: Colors.orange));
      return;
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SelecionarLocalPage(bairroInicial: bairro)),
    );

    // Se o usuário clicou em Confirmar Local, o resultado será um objeto LatLng
    if (result != null && result is LatLng) {
      _viewModel.definirCoordenadasExatas(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Criar Anúncio', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: const Color(0xFF1E5C9A))),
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
                    onTap: _viewModel.selecionarImagem,
                    child: Container(
                      width: 140, height: 140,
                      decoration: BoxDecoration(color: const Color(0xFFF1F5FA), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFD6E8FF), width: 2)),
                      child: _viewModel.imagemProduto != null
                          ? ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.file(File(_viewModel.imagemProduto!.path), fit: BoxFit.cover))
                          : Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_photo_alternate_outlined, size: 40, color: Colors.grey.shade400), const SizedBox(height: 8), Text('Adicionar\nFoto', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade500))]),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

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

                // ÁREA DE LOCALIZAÇÃO (BAIRRO + MAPA EXATO)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: const Color(0xFFF8FAFF), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE2E9F2))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Local do Produto', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: const Color(0xFF1E5C9A))),
                      const SizedBox(height: 12),
                      
                      // O Bairro Aproximado
                      CampoBairroAutocomplete(controller: _viewModel.localizacaoController, label: 'Bairro'),
                      const SizedBox(height: 12),
                      
                      // O Botão do Mapa Exato
                      if (!_viewModel.isLocalizacaoExata)
                        OutlinedButton.icon(
                          onPressed: _abrirMapa,
                          icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                          label: const Text('Definir local exato no mapa (Opcional)'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF5B9BE6),
                            side: const BorderSide(color: Color(0xFF5B9BE6)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            minimumSize: const Size(double.infinity, 44)
                          ),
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
                                constraints: const BoxConstraints(),
                                padding: EdgeInsets.zero,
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

                // BOTÃO PUBLICAR
                SizedBox(
                  width: double.infinity, height: 56,
                  child: ElevatedButton(
                    onPressed: _viewModel.isLoading ? null : _publicar,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5B9BE6), disabledBackgroundColor: const Color(0xFF5B9BE6).withOpacity(0.6), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    child: _viewModel.isLoading ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)) : Text('Publicar Anúncio', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _campo(String label, TextEditingController controller, {TextInputType? tipoTeclado}) {
    return TextField(
      controller: controller,
      keyboardType: tipoTeclado,
      decoration: InputDecoration(labelText: label, labelStyle: GoogleFonts.poppins(color: Colors.grey.shade600), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF5B9BE6), width: 2))),
    );
  }
}