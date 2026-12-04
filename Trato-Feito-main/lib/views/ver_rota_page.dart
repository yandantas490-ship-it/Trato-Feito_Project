import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class VerRotaPage extends StatefulWidget {
  final LatLng localUsuario;
  final LatLng localProduto;
  final String nomeProduto;

  const VerRotaPage({
    super.key,
    required this.localUsuario,
    required this.localProduto,
    required this.nomeProduto,
  });

  @override
  State<VerRotaPage> createState() => _VerRotaPageState();
}

class _VerRotaPageState extends State<VerRotaPage> {
  final MapController _mapController = MapController();
  final String _orsApiKey = 'eyJvcmciOiI1YjNjZTM1OTc4NTExMTAwMDFjZjYyNDgiLCJpZCI6Ijc1MjAyYjNlYmY1NDQ1NDE5NDc3MGZiZjMzNTBjODVmIiwiaCI6Im11cm11cjY0In0='; // <- INSIRA SUA CHAVE AQUI

  List<LatLng> _pontosRota = [];
  bool _isLoading = true;
  String _modoTransporte = 'driving-car'; // 'driving-car' ou 'foot-walking'
  LatLng? _minhaPosicaoGPS;

  @override
  void initState() {
    super.initState();
    _buscarRota();
  }

  Future<void> _buscarRota() async {
    setState(() => _isLoading = true);

    try {
      // ORS exige o formato: longitude,latitude
      final start = '${widget.localUsuario.longitude},${widget.localUsuario.latitude}';
      final end = '${widget.localProduto.longitude},${widget.localProduto.latitude}';
      
      final url = Uri.parse('https://api.heigit.org/openrouteservice/v2/directions/$_modoTransporte?api_key=$_orsApiKey&start=$start&end=$end');
      
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final coordinates = data['features'][0]['geometry']['coordinates'] as List;
        
        setState(() {
          // ORS devolve [lon, lat], mas o flutter_map precisa de LatLng(lat, lon)
          _pontosRota = coordinates.map((c) => LatLng(c[1], c[0])).toList();
        });

        // Ajusta o zoom do mapa para mostrar a rota inteira
        _mapController.fitCamera(CameraFit.bounds(
          bounds: LatLngBounds.fromPoints([widget.localUsuario, widget.localProduto]),
          padding: const EdgeInsets.all(50.0),
        ));
      } else {
        debugPrint('Erro no ORS: ${response.body}');
        _mostrarErro('Não foi possível traçar a rota.');
      }
    } catch (e) {
      debugPrint('Erro ao buscar rota: $e');
      _mostrarErro('Erro de conexão.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _atualizarMeuGps() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw Exception('GPS desativado');

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) throw Exception('Permissão negada');
      }
      
      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      final latLng = LatLng(position.latitude, position.longitude);
      
      setState(() => _minhaPosicaoGPS = latLng);
      _mapController.move(latLng, 17.0); // Dá zoom na posição atual do usuário para ele se guiar
    } catch (e) {
      _mostrarErro('Não foi possível obter a sua localização exata.');
    }
  }

  void _mostrarErro(String msg) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Rota para ${widget.nomeProduto}', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: const Color(0xFF1E5C9A), fontSize: 16)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1E5C9A)),
      ),
      body: Stack(
        children: [
          // 1. O MAPA COM A ROTA
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.localUsuario,
              initialZoom: 14.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.alunosfan.tratofeito',
              ),
              
              // SÓ DESENHA A LINHA SE A API JÁ DEVOLVEU OS PONTOS
              if (_pontosRota.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _pontosRota,
                      strokeWidth: 5.0,
                      color: const Color(0xFF5B9BE6), 
                    ),
                  ],
                ),
                
              MarkerLayer(
                markers: [
                  // Pino de Origem (Onde a rota começa)
                  Marker(
                    point: widget.localUsuario,
                    width: 40, height: 40,
                    child: const Icon(Icons.person_pin_circle, color: Color(0xFF285E91), size: 40),
                  ),
                  // Pino de Destino (Produto)
                  Marker(
                    point: widget.localProduto,
                    width: 40, height: 40,
                    child: const Icon(Icons.location_on, color: Color(0xFFE35D6A), size: 40),
                  ),
                  // Pino de GPS em tempo real (Só aparece se o usuário clicar no botão de GPS)
                  if (_minhaPosicaoGPS != null)
                    Marker(
                      point: _minhaPosicaoGPS!,
                      width: 20, height: 20,
                      child: Container(
                        decoration: BoxDecoration(color: Colors.blueAccent, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                      ),
                    ),
                ],
              ),
            ],
          ),

          // 2. PAINEL DE CONTROLE FLUTUANTE (Modo de Rota)
          Positioned(
            top: 16, left: 16, right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.95), borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)]),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _botaoModo(
                    icone: Icons.directions_car_rounded, 
                    texto: 'Carro', 
                    ativo: _modoTransporte == 'driving-car', 
                    onTap: () {
                      if (_modoTransporte != 'driving-car') {
                        setState(() => _modoTransporte = 'driving-car');
                        _buscarRota();
                      }
                    }
                  ),
                  Container(width: 1, height: 30, color: Colors.grey.shade300),
                  _botaoModo(
                    icone: Icons.directions_walk_rounded, 
                    texto: 'A pé', 
                    ativo: _modoTransporte == 'foot-walking', 
                    onTap: () {
                      if (_modoTransporte != 'foot-walking') {
                        setState(() => _modoTransporte = 'foot-walking');
                        _buscarRota();
                      }
                    }
                  ),
                ],
              ),
            ),
          ),

          // 3. INDICADOR DE CARREGAMENTO
          if (_isLoading)
            const Center(
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(color: Color(0xFF5B9BE6)),
                ),
              ),
            ),

          // 4. BOTÃO PARA SEGUI-LO NO MAPA (GPS)
          Positioned(
            bottom: 24, right: 16,
            child: FloatingActionButton(
              heroTag: 'seguir_gps',
              onPressed: _atualizarMeuGps,
              backgroundColor: Colors.white,
              child: const Icon(Icons.my_location, color: Color(0xFF285E91)),
            ),
          ),
        ],
      ),
    );
  }

  // Widget construtor do botão de modo para manter o código limpo
  Widget _botaoModo({required IconData icone, required String texto, required bool ativo, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icone, color: ativo ? const Color(0xFF5B9BE6) : Colors.grey),
          const SizedBox(width: 8),
          Text(texto, style: GoogleFonts.poppins(
            fontWeight: ativo ? FontWeight.w700 : FontWeight.w500,
            color: ativo ? const Color(0xFF1E5C9A) : Colors.grey,
          )),
        ],
      ),
    );
  }
}