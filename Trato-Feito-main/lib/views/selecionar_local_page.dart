import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../data/coordenadas_bairros.dart';
import '../services/busca_localizacao_service.dart'; // IMPORTAÇÃO DO NOVO SERVIÇO

class SelecionarLocalPage extends StatefulWidget {
  final String bairroInicial;

  const SelecionarLocalPage({super.key, required this.bairroInicial});

  @override
  State<SelecionarLocalPage> createState() => _SelecionarLocalPageState();
}

class _SelecionarLocalPageState extends State<SelecionarLocalPage> {
  final MapController _mapController = MapController();
  late LatLng _centroAtual;
  bool _isBuscandoGps = false;

  // Variáveis do serviço de busca
  final BuscaLocalizacaoService _buscaService = BuscaLocalizacaoService();
  final TextEditingController _buscaController = TextEditingController();
  List<LocalSugerido> _sugestoes = [];

  @override
  void initState() {
    super.initState();
    _centroAtual = coordenadasBairros[widget.bairroInicial] ?? const LatLng(-12.266, -38.966);
  }

  Future<void> _buscarGps() async {
    setState(() => _isBuscandoGps = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw Exception('GPS desativado');

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) throw Exception('Permissão negada');
      }
      if (permission == LocationPermission.deniedForever) throw Exception('Permissão bloqueada permanentemente');

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      final latLng = LatLng(position.latitude, position.longitude);
      
      _mapController.move(latLng, 16.0);
      setState(() => _centroAtual = latLng);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Não foi possível obter o GPS. Mova o mapa manualmente.')));
      }
    } finally {
      setState(() => _isBuscandoGps = false);
    }
  }
  
  // Função executada ao clicar em uma sugestão da lista
  void _selecionarSugestao(LocalSugerido sugestao) {
    FocusScope.of(context).unfocus(); // Fecha o teclado
    _buscaController.clear(); // Limpa a barra
    setState(() => _sugestoes.clear()); // Esconde a lista
    
    // Voa com o mapa para a nova coordenada
    _mapController.move(sugestao.coordenada, 17.0); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Definir Local Exato', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: const Color(0xFF1E5C9A), fontSize: 16)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1E5C9A)),
      ),
      body: Stack(
        children: [
          // 1. O MAPA
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _centroAtual,
              initialZoom: 15.0,
              maxZoom: 18.0,
              onPositionChanged: (MapCamera camera, bool hasGesture) {
                  _centroAtual = camera.center;
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.seunome.tratofeito',
              ),
            ],
          ),

          // 2. O PINO FIXO NO CENTRO
          const Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: 40.0), 
              child: Icon(Icons.location_on, size: 50, color: Color(0xFFE35D6A)),
            ),
          ),

          // 3. BARRA DE BUSCA E LISTA DE SUGESTÕES (NOVO)
          Positioned(
            top: 16, left: 16, right: 16,
            child: Column(
              children: [
                // Campo de Texto da Busca
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
                  ),
                  child: TextField(
                    controller: _buscaController,
                    decoration: InputDecoration(
                      hintText: 'Buscar rua ou bairro...',
                      hintStyle: GoogleFonts.poppins(color: Colors.grey.shade500),
                      prefixIcon: const Icon(Icons.search, color: Color(0xFF285E91)),
                      suffixIcon: _buscaController.text.isNotEmpty 
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.grey, size: 20), 
                            onPressed: () {
                              _buscaController.clear();
                              setState(() => _sugestoes.clear());
                            }
                          )
                        : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onChanged: (valor) {
                      // Aciona o Debouncer do nosso Serviço
                      _buscaService.buscarEndereco(valor, (resultados) {
                        if (mounted) setState(() => _sugestoes = resultados);
                      });
                    },
                  ),
                ),
                
                // Resultados da Busca (Dropdown)
                if (_sugestoes.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    constraints: const BoxConstraints(maxHeight: 250), // Limita altura da lista
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: _sugestoes.length,
                      separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFE1E8F0)),
                      itemBuilder: (context, index) {
                        final sugestao = _sugestoes[index];
                        final isDicionario = sugestao.fonte == 'Dicionário';
                        
                        return ListTile(
                          leading: Icon(isDicionario ? Icons.map_outlined : Icons.signpost_outlined, color: const Color(0xFF5B9BE6)),
                          title: Text(sugestao.nome, style: GoogleFonts.poppins(fontSize: 14)),
                          subtitle: Text(sugestao.fonte, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
                          onTap: () => _selecionarSugestao(sugestao),
                        );
                      },
                    ),
                  )
                
                // 4. DISCLAIMER (Mostra só se não tiver buscando)
                else if (_buscaController.text.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.95), borderRadius: BorderRadius.circular(12), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)]),
                      child: Row(
                        children: [
                          const Icon(Icons.privacy_tip_outlined, color: Color(0xFF285E91)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Os compradores verão este pino no mapa. Arraste para o local da venda, seja sua loja, sua rua ou um ponto de encontro aproximado.',
                              style: GoogleFonts.poppins(fontSize: 12, color: Colors.black87),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // 5. BOTÃO DO GPS
          Positioned(
            bottom: 100, right: 16,
            child: FloatingActionButton(
              heroTag: 'gps_btn',
              onPressed: _isBuscandoGps ? null : _buscarGps,
              backgroundColor: Colors.white,
              child: _isBuscandoGps 
                ? const CircularProgressIndicator(color: Color(0xFF5B9BE6)) 
                : const Icon(Icons.my_location, color: Color(0xFF285E91)),
            ),
          ),

          // 6. BOTÃO DE CONFIRMAR NA BASE
          Positioned(
            bottom: 24, left: 24, right: 24,
            child: SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, _centroAtual);
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5B9BE6), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                child: Text('Confirmar Local', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}