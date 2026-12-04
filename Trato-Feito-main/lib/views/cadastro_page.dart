import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import '../viewmodels/cadastro_viewmodel.dart';
import '../widgets/campo_bairro_autocomplete.dart';
import 'selecionar_local_page.dart';
import 'main_screen.dart';

class CadastroPage extends StatefulWidget {
  const CadastroPage({super.key});

  @override
  State<CadastroPage> createState() => _CadastroPageState();
}

class _CadastroPageState extends State<CadastroPage> {
  final CadastroViewModel _viewModel = CadastroViewModel();

  void _abrirMapa() async {
    final bairro = _viewModel.enderecoController.text.trim();
    if (bairro.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecione um Bairro primeiro.'), backgroundColor: Colors.orange));
      return;
    }
    
    final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => SelecionarLocalPage(bairroInicial: bairro)));
    
    if (result != null && result is LatLng) {
      _viewModel.definirCoordenadasExatas(result);
    }
  }

  void _cadastrar() async {
    FocusScope.of(context).unfocus();
    final erro = await _viewModel.cadastrar();

    if (erro != null) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro), backgroundColor: Colors.red.shade400));
    } else {
      if (mounted) {
        // Redireciona para a tela inicial (MainScreen) após sucesso
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const MainScreen()), (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Criar Conta', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: const Color(0xFF1E5C9A))),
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
                Text('Bem-vindo(a)!', style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: const Color(0xFF171B24))),
                const SizedBox(height: 8),
                Text('Crie sua conta para comprar e vender no Trato Feito.', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade600)),
                const SizedBox(height: 32),

                // CAMPOS BÁSICOS
                _campo('Nome Completo / Loja', _viewModel.nomeController, Icons.person_outline),
                const SizedBox(height: 16),
                _campo('E-mail', _viewModel.emailController, Icons.email_outlined, tipoTeclado: TextInputType.emailAddress),
                const SizedBox(height: 16),
                _campo('Senha', _viewModel.senhaController, Icons.lock_outline, isSenha: true),
                const SizedBox(height: 24),

                // ÁREA DE LOCALIZAÇÃO DO NOVO USUÁRIO
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: const Color(0xFFF8FAFF), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE2E9F2))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Seu Endereço', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: const Color(0xFF1E5C9A))),
                      const SizedBox(height: 12),
                      
                      CampoBairroAutocomplete(controller: _viewModel.enderecoController, label: 'Bairro'),
                      const SizedBox(height: 12),
                      
                      if (!_viewModel.isLocalizacaoExata)
                        OutlinedButton.icon(
                          onPressed: _abrirMapa,
                          icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                          label: const Text('Definir local exato no mapa (Opcional)'),
                          style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF5B9BE6), side: const BorderSide(color: Color(0xFF5B9BE6)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), minimumSize: const Size(double.infinity, 44)),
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
                                padding: EdgeInsets.zero, constraints: const BoxConstraints(),
                              )
                            ],
                          ),
                        )
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // BOTÃO CADASTRAR
                SizedBox(
                  width: double.infinity, height: 56,
                  child: ElevatedButton(
                    onPressed: _viewModel.isLoading ? null : _cadastrar,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5B9BE6), disabledBackgroundColor: const Color(0xFF5B9BE6).withOpacity(0.6), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    child: _viewModel.isLoading ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)) : Text('Cadastrar', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _campo(String label, TextEditingController controller, IconData icone, {bool isSenha = false, TextInputType? tipoTeclado}) {
    return TextField(
      controller: controller,
      obscureText: isSenha,
      keyboardType: tipoTeclado,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icone, color: Colors.grey.shade600),
        labelStyle: GoogleFonts.poppins(color: Colors.grey.shade600),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF5B9BE6), width: 2)),
      ),
    );
  }
}