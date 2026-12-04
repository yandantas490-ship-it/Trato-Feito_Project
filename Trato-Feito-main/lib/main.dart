import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app.dart';
import 'data/produtos_data.dart';

void main() async {
  // Garante que os bindings do Flutter estão prontos antes de chamar código nativo (Firebase)
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializa o Firebase com as configurações geradas pelo flutterfire-cli
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await carregarFavoritos();

  runApp(const TratoFeitoApp());
}