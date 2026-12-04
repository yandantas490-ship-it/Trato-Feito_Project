import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_map/flutter_map.dart';
import '../viewmodels/mapa_viewmodel.dart';
import '../models/produto.dart';

class MapaPage extends StatefulWidget {
  final Produto produto; // Agora recebe o produto inteiro

  const MapaPage({super.key, required this.produto});

  @override
  State<MapaPage> createState() => _MapaPageState();
}

class _MapaPageState extends State<MapaPage> {
  late final MapaViewModel _viewModel;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _viewModel = MapaViewModel(produto: widget.produto);
  }

  void _localizarUsuario() async {
    final erro = await _viewModel.buscarLocalizacaoUsuario();
    if (erro != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro), backgroundColor: Colors.red.shade400));
    } else if (_viewModel.posicaoUsuario != null) {
      _mapController.move(_viewModel.posicaoUsuario!, 15.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Localização do Produto', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: const Color(0xFF1E5C9A), fontSize: 16)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1E5C9A)),
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _viewModel.posicaoProduto,
                  initialZoom: 15.0,
                  maxZoom: 18.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.seunome.tratofeito',
                  ),
                  MarkerLayer(
                    markers: [
                      // PINO DO PRODUTO
                      Marker(
                        point: _viewModel.posicaoProduto,
                        width: 120, height: 80,
                        alignment: Alignment.topCenter,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)]),
                              child: Text(widget.produto.nome, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                            Icon(Icons.location_on, color: _viewModel.isExata ? const Color(0xFFE35D6A) : Colors.orange, size: 40),
                          ],
                        ),
                      ),
                      // PINO DO USUÁRIO
                      if (_viewModel.posicaoUsuario != null)
                        Marker(
                          point: _viewModel.posicaoUsuario!,
                          width: 80, height: 80,
                          child: const Icon(Icons.person_pin_circle, color: Color(0xFF285E91), size: 45),
                        ),
                    ],
                  ),
                ],
              ),
              
              // DISCLAIMER FLUTUANTE NO TOPO DO MAPA
              Positioned(
                top: 16, left: 16, right: 16,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _viewModel.isExata ? Colors.green.shade200 : Colors.orange.shade200, width: 1.5),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)]
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        _viewModel.isExata ? Icons.verified : Icons.info_outline, 
                        color: _viewModel.isExata ? Colors.green.shade600 : Colors.orange.shade700
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _viewModel.isExata ? 'Localização Exata' : 'Localização Aproximada',
                              style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _viewModel.isExata 
                                ? 'O vendedor fixou o pino no endereço específico deste anúncio.'
                                : 'O pino mostra uma região aproximada no bairro ${widget.produto.localizacao}. Confirme o endereço exato com o vendedor no chat.',
                              style: GoogleFonts.poppins(fontSize: 11, color: Colors.black87),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (_viewModel.isBuscandoLocalizacao)
                Container(color: Colors.black.withOpacity(0.3), child: const Center(child: CircularProgressIndicator(color: Colors.white))),
            ],
          );
        }
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _viewModel.isBuscandoLocalizacao ? null : _localizarUsuario,
        backgroundColor: Colors.white,
        child: Icon(Icons.my_location, color: _viewModel.posicaoUsuario != null ? const Color(0xFF285E91) : Colors.grey.shade600),
      ),
    );
  }
}