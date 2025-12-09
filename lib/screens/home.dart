import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'mapa.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() {
    return _HomeState();
  }
}

class _HomeState extends State<Home> {

  @override
  void initState() {
    super.initState();
    // Inicializa um timer para navegar após 3 segundos
    Timer(const Duration(seconds: 3), () {
      // Navega para a tela principal (MapaScreen) e impede o retorno (replacement)
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MapaScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Tela de Introdução/Splash (Seu design atual)
    return Scaffold(
        backgroundColor: const Color.fromARGB(255, 243, 243, 243),
        body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Container para o logo e texto (removido o SizedBox extra para centralizar)
                SizedBox(
                    height: 200,
                    child: ClipOval(child: Image.asset('assets/logos/logoCityWatch.png'))
                ),
                const SizedBox(height: 20),

                // Título do App (Mantenha o estilo, mas ajuste o texto para CityWatch)
                Text("CityWatch",
                    style: GoogleFonts.lobsterTwo(
                        fontSize: 30,
                        color: Colors.teal.shade900,
                        shadows: [
                          const BoxShadow(color: Colors.black38, blurRadius: 10)
                        ])
                ),
                const SizedBox(height: 10),

                // Novo Propósito
                Text(
                  'Monitoramento Colaborativo Urbano',
                  style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 16
                  ),
                ),
                Text(
                  'Dê voz ao cidadão, mapeie as ocorrências!',
                  style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 16
                  ),
                ),

                const SizedBox(height: 40),
                // Adicione um indicador de progresso para melhor UX
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
                )
              ],
            )
        )
    );
  }
}