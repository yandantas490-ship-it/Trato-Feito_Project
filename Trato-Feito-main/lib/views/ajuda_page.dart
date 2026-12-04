import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AjudaPage extends StatelessWidget {
  const AjudaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        title: Text('Ajuda e Suporte', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: const Color(0xFF1E5C9A))),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1E5C9A)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('Perguntas Frequentes', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          _faqItem('Como anunciar um produto?', 'Vá até a aba "Anunciar", preencha os dados, adicione fotos e clique em publicar.'),
          _faqItem('Como editar meu perfil?', 'Na aba Perfil, clique no ícone de lápis no topo da tela para habilitar a edição.'),
          _faqItem('O Trato Feito cobra taxas?', 'Neste primeiro momento, o uso da plataforma para conexão local é totalmente gratuito.'),
        ],
      ),
    );
  }

  Widget _faqItem(String pergunta, String resposta) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE1E8F0))),
      child: ExpansionTile(
        title: Text(pergunta, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(resposta, style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade600)),
          ),
        ],
      ),
    );
  }
}