import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'home_page.dart';
import 'search_page.dart';
import 'anunciar_page.dart';
import 'favoritos_page.dart';
import 'perfil_page.dart';
import '../widgets/faixa_azul.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int paginaAtual = 0;
  String buscaInicial = '';
  DateTime? _ultimoCliqueVoltar;

  void abrirBusca({String termo = ''}) {
    setState(() {
      paginaAtual = 1;
      buscaInicial = termo;
    });
  }

  void _aoSelecionarAba(int index) {
    setState(() {
      paginaAtual = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final telas = [
      HomePage(
        onBuscar: abrirBusca,
        onCategoria: (categoria) => abrirBusca(termo: categoria),
      ),
      SearchPage(initialQuery: buscaInicial),
      const AnunciarPage(),
      const FavoritosPage(),
      const PerfilPage(),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        
        // Se não estiver na Home, volta para a Home
        if (paginaAtual != 0) {
          _aoSelecionarAba(0);
          return;
        }

        // Lógica do duplo clique para sair
        final agora = DateTime.now();
        if (_ultimoCliqueVoltar == null || agora.difference(_ultimoCliqueVoltar!) > const Duration(seconds: 2)) {
          _ultimoCliqueVoltar = agora;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pressione VOLTAR novamente para sair do aplicativo.'),
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: Column(
          children: [
            const FaixaAzul(height: 6),
            Expanded(child: telas[paginaAtual]),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          height: 78,
          selectedIndex: paginaAtual,
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFD5E7FF),
          onDestinationSelected: _aoSelecionarAba,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Início'),
            NavigationDestination(icon: Icon(Icons.search), selectedIcon: Icon(Icons.search_rounded), label: 'Buscar'),
            NavigationDestination(icon: Icon(Icons.add_circle_outline), selectedIcon: Icon(Icons.add_circle), label: 'Anunciar'),
            NavigationDestination(icon: Icon(Icons.favorite_outline), selectedIcon: Icon(Icons.favorite), label: 'Favoritos'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Perfil'),
          ],
        ),
      ),
    );
  }
}