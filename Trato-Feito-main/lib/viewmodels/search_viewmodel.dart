import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/produto.dart';

class SearchViewModel extends ChangeNotifier {
  final TextEditingController buscaController = TextEditingController();
  final List<String> historico = [];
  String termoBuscado = '';
  
  List<Produto> _todosProdutos = [];
  bool isLoading = false;

  SearchViewModel() {
    _carregarProdutos();
  }

  // Baixa os produtos reais do Firebase para podermos pesquisar neles
  Future<void> _carregarProdutos() async {
    isLoading = true;
    notifyListeners();
    
    final snapshot = await FirebaseFirestore.instance.collection('produtos').get();
    _todosProdutos = snapshot.docs.map((doc) => Produto.fromFirestore(doc)).toList();
    
    isLoading = false;
    notifyListeners();
  }

  void inicializar(String initialQuery) {
    buscaController.text = initialQuery;
    termoBuscado = initialQuery.trim();
  }

  void atualizarBuscaExterna(String novaBusca) {
    if (buscaController.text != novaBusca) {
      buscaController.text = novaBusca;
      termoBuscado = novaBusca.trim();
      notifyListeners();
    }
  }

  void realizarBusca() {
    final texto = buscaController.text.trim();
    if (texto.isEmpty) return;

    termoBuscado = texto;
    historico.remove(texto);
    historico.insert(0, texto);
    notifyListeners();
  }

  void realizarBuscaPorTermo(String termo) {
    buscaController.text = termo;
    realizarBusca();
  }

  void removerBusca(String busca) {
    historico.remove(busca);
    notifyListeners();
  }

  void limparHistorico() {
    historico.clear();
    notifyListeners();
  }

  // Filtra a lista real que baixamos do Firebase
  List<Produto> get resultados {
    if (termoBuscado.isEmpty) return [];
    final termo = termoBuscado.toLowerCase();
    
    return _todosProdutos.where((produto) {
      return produto.nome.toLowerCase().contains(termo) ||
          produto.loja.toLowerCase().contains(termo) ||
          produto.categoria.toLowerCase().contains(termo);
    }).toList();
  }

  @override
  void dispose() {
    buscaController.dispose();
    super.dispose();
  }
}