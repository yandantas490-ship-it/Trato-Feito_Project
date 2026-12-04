import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/bairros_feira.dart';

class CampoBairroAutocomplete extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData prefixIcon;

  const CampoBairroAutocomplete({
    super.key,
    required this.controller,
    required this.label,
    this.prefixIcon = Icons.location_on_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Autocomplete<String>(
          // Função que filtra a lista conforme o usuário digita
          optionsBuilder: (TextEditingValue textEditingValue) {
            if (textEditingValue.text.isEmpty) {
              return const Iterable<String>.empty();
            }
            return bairrosFeiraDeSantana.where((String bairro) {
              // Compara ignorando maiúsculas/minúsculas e acentos de forma simples
              return bairro.toLowerCase().contains(textEditingValue.text.toLowerCase());
            });
          },
          // Quando ele clica na sugestão, o controller recebe o valor
          onSelected: (String selecao) {
            controller.text = selecao;
          },
          // Como desenhar o campo de texto
          fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
            // Se o controller original já tiver texto (ex: Editar Anúncio), passamos para o autcomplete
            if (controller.text.isNotEmpty && textEditingController.text.isEmpty) {
              textEditingController.text = controller.text;
            }
            
            // Ouvinte para manter os dois controllers sincronizados
            textEditingController.addListener(() {
              controller.text = textEditingController.text;
            });

            return TextField(
              controller: textEditingController,
              focusNode: focusNode,
              decoration: InputDecoration(
                labelText: label,
                hintText: 'Ex: Tomba, Centro...',
                prefixIcon: Icon(prefixIcon, color: Colors.grey.shade600),
                labelStyle: GoogleFonts.poppins(color: Colors.grey.shade600),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFF5B9BE6), width: 2),
                ),
              ),
            );
          },
          // Como desenhar a caixa flutuante de sugestões
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 4.0,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: constraints.maxWidth, // Garante que a lista tenha a mesma largura do campo
                  constraints: const BoxConstraints(maxHeight: 200),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (BuildContext context, int index) {
                      final String option = options.elementAt(index);
                      return ListTile(
                        title: Text(option, style: GoogleFonts.poppins()),
                        onTap: () {
                          onSelected(option);
                        },
                      );
                    },
                  ),
                ),
              ),
            );
          },
        );
      }
    );
  }
}