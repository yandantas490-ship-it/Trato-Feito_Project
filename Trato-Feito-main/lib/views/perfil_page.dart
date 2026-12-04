import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../viewmodels/perfil_viewmodel.dart';
import 'meus_anuncios_page.dart';
import 'configuracoes_page.dart';
import 'ajuda_page.dart';
import 'login_page.dart';
import 'package:latlong2/latlong.dart';
import '../widgets/campo_bairro_autocomplete.dart';
import 'selecionar_local_page.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  late final PerfilViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = PerfilViewModel();
  }

  void _fazerLogout() async {
    await _viewModel.deslogar();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    }
  }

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

  // NOVA FUNÇÃO: Aciona a ViewModel para salvar no Firebase
  void _salvar() async {
    FocusScope.of(context).unfocus();
    final erro = await _viewModel.salvarAlteracoes();
    
    if (erro != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro), backgroundColor: Colors.red.shade400));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Endereço atualizado com sucesso!'), backgroundColor: Colors.green));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (_viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF5B9BE6)));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // 1. CABEÇALHO DO PERFIL (Apenas visualização)
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: const Color(0xFFD6E8FF),
                        child: Text(
                          _viewModel.nome.isNotEmpty ? _viewModel.nome[0].toUpperCase() : 'U',
                          style: GoogleFonts.poppins(fontSize: 36, fontWeight: FontWeight.w700, color: const Color(0xFF285E91)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(_viewModel.nome, style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(_viewModel.email, style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade600)),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // 2. ÁREA DE LOCALIZAÇÃO DO USUÁRIO (Editável)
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
                          label: const Text('Definir local exato no mapa'),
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
                        ),
                      const SizedBox(height: 16),
                      // BOTÃO SALVAR INCLUÍDO AQUI
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _salvar,
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5B9BE6), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          child: Text('Salvar Endereço', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // 3. OPÇÕES DO MENU
                _menuItem(context, Icons.inventory_2_outlined, 'Meus Anúncios', const MeusAnunciosPage()),
                _menuItem(context, Icons.settings_outlined, 'Configurações', const ConfiguracoesPage()),
                _menuItem(context, Icons.help_outline, 'Ajuda e Suporte', const AjudaPage()),
                
                const SizedBox(height: 24),
                
                // 4. BOTÃO DE SAIR (LOGOUT)
                ListTile(
                  onTap: _fazerLogout,
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xFFFFF0F0), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.logout, color: Color(0xFFE35D6A)),
                  ),
                  title: Text('Sair da conta', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFFE35D6A))),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _menuItem(BuildContext context, IconData icon, String titulo, Widget pagina) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => pagina)),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFFF1F5FA), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: const Color(0xFF1E5C9A)),
        ),
        title: Text(titulo, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}