import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../screens/mapa_list.dart';
import '../screens/ocorrencia_form_screen.dart';

class MenuDrawer extends StatelessWidget {
  const MenuDrawer({super.key});

  // Função de Logout que chama diretamente o FirebaseAuth
  Future<void> _signOut(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      // Após o logout, fecha o menu e retorna para a tela raiz (que deve ser o LoginScreen)
      if (context.mounted) {
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao sair: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Pegando o email do usuário logado
    final String userEmail = FirebaseAuth.instance.currentUser?.email ?? 'Usuário não logado';

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          // Cabeçalho do Menu
          UserAccountsDrawerHeader(
            accountName: const Text('CityWatch User'),
            accountEmail: Text(userEmail),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white, // Fundo branco para destacar o logo
              child: ClipOval(
                child: Image.asset(
                  'assets/logos/logoCityWatch.png', // ⚠️ Verifique se o nome do arquivo é este mesmo
                  fit: BoxFit.cover,
                  width: 90,
                  height: 90,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.location_city, size: 50, color: Colors.teal);
                  },
                ),
              ),
            ),
            decoration: BoxDecoration(
              color: Colors.teal.shade700,
            ),
          ),

          ListTile(
            leading: const Icon(Icons.add_location_alt),
            title: const Text('Reportar Ocorrência'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const OcorrenciaFormScreen()),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.list_alt),
            title: const Text('Minhas Ocorrências'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => MapLista()),
              );
            },
          ),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Sair'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}