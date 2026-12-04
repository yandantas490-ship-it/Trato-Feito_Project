import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Agora guarda os IDs reais dos produtos
final ValueNotifier<Set<String>> favoritosNotifier = ValueNotifier<Set<String>>({});

Future<void> carregarFavoritos() async {
  final prefs = await SharedPreferences.getInstance();
  final favs = prefs.getStringList('meus_favoritos') ?? [];
  favoritosNotifier.value = favs.toSet();
}

Future<void> alternarFavorito(String produtoId) async {
  final prefs = await SharedPreferences.getInstance();
  final atual = Set<String>.from(favoritosNotifier.value);

  if (atual.contains(produtoId)) {
    atual.remove(produtoId);
  } else {
    atual.add(produtoId);
  }

  favoritosNotifier.value = atual;
  await prefs.setStringList('meus_favoritos', atual.toList()); // Salva no celular
}