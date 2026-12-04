import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_page.dart';

class ConfiguracoesPage extends StatelessWidget {
  const ConfiguracoesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        title: Text('Configurações', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: const Color(0xFF1E5C9A))),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1E5C9A)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _itemConfig(Icons.notifications_none, 'Notificações', true),
          _itemConfig(Icons.dark_mode_outlined, 'Modo Escuro', false),
          _itemConfig(Icons.location_on_outlined, 'Usar minha localização', true),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.exit_to_app, color: Colors.red),
            title: Text('Sair da conta', style: GoogleFonts.poppins(color: Colors.red, fontWeight: FontWeight.w600)),
            onTap: () {
              // TODO: Implementar logout do Firebase (ex: await FirebaseAuth.instance.signOut();)
              
              // Remove todas as rotas (incluindo o MainScreen) e joga o usuário na tela de Login
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (route) => false,
              );
            },
          )
        ],
      ),
    );
  }

  Widget _itemConfig(IconData icon, String title, bool initialValue) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE1E8F0))),
      child: SwitchListTile(
        secondary: Icon(icon, color: const Color(0xFF285E91)),
        title: Text(title, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w500)),
        value: initialValue,
        activeColor: const Color(0xFF5B9BE6),
        onChanged: (val) {},
      ),
    );
  }
}