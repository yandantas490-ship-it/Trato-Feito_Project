import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart'; // Para o debugPrint
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../data/coordenadas_bairros.dart'; 

class BuscaLocalizacaoService {
  Timer? _debouncer;
  
  String _sanitizarBusca(String query) {
      String limpa = query.trim();
      
      // Usando caseSensitive: false nativo do Dart em vez da flag (?i)
      limpa = limpa.replaceAll(RegExp(r'\b(av|av\.|avenida)\b', caseSensitive: false), 'Avenida');
      limpa = limpa.replaceAll(RegExp(r'\b(r|r\.|rua)\b', caseSensitive: false), 'Rua');
      limpa = limpa.replaceAll(RegExp(r'\b(pc|pc\.|pça|praca|praça)\b', caseSensitive: false), 'Praça');
      
      if (!limpa.toLowerCase().contains('feira de santana')) {
        limpa = '$limpa, Feira de Santana, Bahia';
      }
      return limpa;
    }

  void buscarEndereco(String query, Function(List<LocalSugerido>) aoCompletar) {
    if (_debouncer?.isActive ?? false) _debouncer!.cancel();
    
    if (query.length < 4) {
      aoCompletar([]); 
      return;
    }

    // Reduzi o tempo de espera para 800 milissegundos para parecer mais responsivo
    _debouncer = Timer(const Duration(milliseconds: 800), () async {
      debugPrint('Iniciando busca para: $query');
      final resultados = await _executarBuscaHibrida(query);
      aoCompletar(resultados);
    });
  }

  Future<List<LocalSugerido>> _executarBuscaHibrida(String query) async {
    List<LocalSugerido> sugestoes = [];
    
    // 1. Dicionário Local
    coordenadasBairros.forEach((bairro, coordenada) {
      if (bairro.toLowerCase().contains(query.toLowerCase())) {
        sugestoes.add(LocalSugerido(nome: 'Bairro: $bairro', coordenada: coordenada, fonte: 'Dicionário'));
      }
    });

    // 2. OpenStreetMap API
    try {
      final querySanitizada = _sanitizarBusca(query);
      final uri = Uri.parse('https://nominatim.openstreetmap.org/search?q=$querySanitizada&format=json&limit=3');
      
      debugPrint('URL disparada: $uri');
      
      // Um User-Agent válido com um e-mail falso ajuda a não ser bloqueado pelo OSM
      final response = await http.get(uri, headers: {
        'User-Agent': 'TratoFeitoApp/1.0 (contato@tratofeito.com)'
      }).timeout(const Duration(seconds: 5)); // Evita que fique travado infinitamente
      
      debugPrint('Status Code OSM: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final List dados = jsonDecode(response.body);
        for (var item in dados) {
          sugestoes.add(LocalSugerido(
            nome: item['display_name'].toString().split(',').first,
            coordenada: LatLng(double.parse(item['lat']), double.parse(item['lon'])),
            fonte: 'Rua (GPS)',
          ));
        }
      }
    } catch (e) {
      // Agora o erro será impresso no terminal em vez de falhar em silêncio
      debugPrint('Erro na busca do OSM: $e');
    }

    debugPrint('Total de sugestões encontradas: ${sugestoes.length}');
    return sugestoes;
  }
}

class LocalSugerido {
  final String nome;
  final LatLng coordenada;
  final String fonte;

  LocalSugerido({required this.nome, required this.coordenada, required this.fonte});
}