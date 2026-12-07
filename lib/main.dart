import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:biophysique/core/theme.dart';
import 'package:biophysique/features/auth/login_screen.dart';
import 'package:biophysique/features/auth/registro_screen.dart';
import 'package:biophysique/features/carrito/carrito.dart';
import 'package:biophysique/features/carrito/carrito_screen.dart';
import 'package:biophysique/features/carrito/pedido_screen.dart';
import 'package:biophysique/features/catalogo/catalogo_screen.dart';
import 'package:biophysique/features/inicio/home_screen.dart';
import 'package:biophysique/features/inicio/splash_screen.dart';
import 'package:biophysique/features/pedidos/historial_pedidos_screen.dart';
import 'package:biophysique/features/ventas/ventas_screen.dart';
import 'package:biophysique/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    ChangeNotifierProvider(
      create: (context) => Carrito(),
      child: const BiophysiqueApp(),
    ),
  );
}

class BiophysiqueApp extends StatelessWidget {
  const BiophysiqueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Biophysique',
      debugShowCheckedModeBanner: false,
      theme: buildBiophysiqueTheme(),
      home: const SplashScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/registro': (context) => const RegistroScreen(),
        '/home': (context) => const HomeScreen(),
        '/catalogo': (context) => CatalogoScreen(
          categoriaInicial:
              ModalRoute.of(context)?.settings.arguments as String?,
        ),
        '/carrito': (context) => const CarritoScreen(),
        '/pedido': (context) => const PedidoScreen(),
        '/pedidos': (context) => const HistorialPedidosScreen(),
        '/ventas': (context) => const VentasScreen(),
      },
    );
  }
}