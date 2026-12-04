import 'dart:math';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../data/coordenadas_bairros.dart';
import '../models/produto.dart';

class MapaViewModel extends ChangeNotifier {
  final Produto produto;
  late final LatLng posicaoProduto;
  late final bool isExata;
  
  LatLng? posicaoUsuario;
  bool isBuscandoLocalizacao = false;

  MapaViewModel({required this.produto}) {
    // 1. Verifica se o produto tem latitude salva E se o vendedor marcou como exata
    isExata = produto.isLocalizacaoExata && produto.latitude != null && produto.longitude != null;

    if (isExata) {
      // Usa a coordenada precisa do banco de dados
      posicaoProduto = LatLng(produto.latitude!, produto.longitude!);
    } else {
      // 2. Busca o centro do bairro no dicionário
      final centroBairro = coordenadasBairros[produto.localizacao] ?? const LatLng(-12.266, -38.966);
      
      // 3. Aplica a dispersão matemática (Jittering)
      // 0.001 graus de latitude equivale a cerca de 111 metros.
      // O cálculo abaixo gera uma variação entre -0.002 e +0.002 graus.
      final random = Random();
      final variacaoLat = (random.nextDouble() * 0.004) - 0.002;
      final variacaoLng = (random.nextDouble() * 0.004) - 0.002;

      posicaoProduto = LatLng(centroBairro.latitude + variacaoLat, centroBairro.longitude + variacaoLng);
    }
  }

  Future<String?> buscarLocalizacaoUsuario() async {
    isBuscandoLocalizacao = true;
    notifyListeners();

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return 'Ative o GPS do celular para usar esta função.';

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return 'Você precisa permitir o acesso à localização.';
      }
      if (permission == LocationPermission.deniedForever) return 'Permissão de localização foi bloqueada.';

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      posicaoUsuario = LatLng(position.latitude, position.longitude);
      
      return null;
    } catch (e) {
      debugPrint('Erro no GPS: $e');
      return 'Ocorreu um erro ao buscar sua localização.';
    } finally {
      isBuscandoLocalizacao = false;
      notifyListeners();
    }
  }
}