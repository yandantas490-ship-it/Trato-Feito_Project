import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CategoriaItem extends StatelessWidget {
  final IconData icon;
  final String nome;
  final ValueChanged<String> onTap;

  const CategoriaItem({
    super.key,
    required this.icon,
    required this.nome,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => onTap(nome),
      child: Container(
        width: 112,
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Column(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(
                color: Color(0xFFD6E8FF),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 24, color: Color(0xFF285E91)),
            ),
            const SizedBox(height: 7),
            Text(
              nome,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
