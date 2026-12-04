import 'package:cloud_firestore/cloud_firestore.dart';

class Produto {
  final String id;
  final String vendedorId;
  final String nome;
  final String preco;
  final String loja;
  final String categoria;
  final String descricao;
  final String localizacao; // Nome do Bairro
  final String? urlImagem;
  final DateTime criadoEm;
  
  // NOVOS CAMPOS DE GEOLOCALIZAÇÃO
  final double? latitude;
  final double? longitude;
  final bool isLocalizacaoExata; 

  Produto({
    required this.id,
    required this.vendedorId,
    required this.nome,
    required this.preco,
    required this.loja,
    required this.categoria,
    required this.descricao,
    required this.localizacao,
    this.urlImagem,
    required this.criadoEm,
    this.latitude,
    this.longitude,
    this.isLocalizacaoExata = false,
  });

  factory Produto.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Produto(
      id: doc.id,
      vendedorId: data['vendedorId'] ?? '',
      nome: data['nome'] ?? '',
      preco: data['preco'] ?? '',
      loja: data['loja'] ?? '',
      categoria: data['categoria'] ?? '',
      descricao: data['descricao'] ?? '',
      localizacao: data['localizacao'] ?? '',
      urlImagem: data['urlImagem'],
      criadoEm: (data['criadoEm'] as Timestamp?)?.toDate() ?? DateTime.now(),
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      isLocalizacaoExata: data['isLocalizacaoExata'] ?? false,
    );
  }
}