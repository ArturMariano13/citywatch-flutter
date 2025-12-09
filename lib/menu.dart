import 'package:flutter/material.dart';
import 'package:projeto20252firebase/screens/ocorrencia_form_screen.dart';
import 'screens/mapa_list.dart';
import 'screens/vocesabia.dart';
import 'screens/home.dart';
import 'screens/image_labeling.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MenuOptions extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return MenuOptionsState();
  }
}

class MenuOptionsState extends State<MenuOptions> {
  int paginaAtual = 0;
  PageController? pc;

  // Lista de todas as telas (deve estar na mesma ordem dos itens do Drawer)
  final List<Widget> _screens = [
    Home(),
    VoceSabiaList(),
    MapLista(),
    OcorrenciaFormScreen(),
  ];

    // Estrutura de dados para os itens do Drawer
    final List<Map<String, dynamic>> _drawerItems = [
    {'title': 'Home', 'icon': Icons.home, 'pageIndex': 0},
    {'title': 'Você Sabia', 'icon': Icons.lightbulb_outline, 'pageIndex': 1},
    {'title': 'Lista de locais', 'icon': Icons.map, 'pageIndex': 2},
    {'title': 'Reportar Ocorrência', 'icon': Icons.chat, 'pageIndex': 3}
  ];

  @override
  void initState() {
    super.initState();
    pc = PageController(initialPage: paginaAtual);
  }

  void setPaginaAtual(int pagina) {
    setState(() {
      paginaAtual = pagina;
    });
  }

  // Função para navegar e fechar o Drawer
  void _onDrawerItemTap(int index) {
    // 1. Navega para a página
    pc?.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeIn,
    );
    // 2. Define o novo índice
    setPaginaAtual(index);
    // 3. Fecha o Drawer
    Navigator.of(context).pop();
  }

  // Função de Logout (Usando FirebaseAuth diretamente, conforme correção anterior)
  Future<void> _signOut(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } catch (e) {
      if (context.mounted) {
        // ... (Mostrar erro)
      }
    }
  }

  // Constrói o item individual do Drawer, com destaque para a página atual
  Widget _buildDrawerItem(
      {required String title, required IconData icon, required int index}) {
    return ListTile(
      leading: Icon(icon, color: paginaAtual == index ? Colors.teal : Colors.black54),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: paginaAtual == index ? FontWeight.bold : FontWeight.normal,
          color: paginaAtual == index ? Colors.teal : Colors.black,
        ),
      ),
      selected: paginaAtual == index,
      onTap: () => _onDrawerItemTap(index),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // A AppBar agora mostra o título da página atual e o ícone do Drawer
      appBar: AppBar(
        title: Text(_drawerItems[paginaAtual]['title']),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),

      // Implementação do Menu Sanduíche (Drawer)
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            // Cabeçalho estilizado do Drawer
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.teal,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Navegação',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Selecione uma tela',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            // Itens de navegação gerados a partir da lista
            ..._drawerItems.map((item) {
              return _buildDrawerItem(
                title: item['title']!,
                icon: item['icon']!,
                index: item['pageIndex']!,
              );
            }).toList(),

            const Divider(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Text('Desenvolvido em Flutter', style: TextStyle(color: Colors.grey)),
            ),
          ],
        ),
      ),

      // O corpo continua usando o PageView para troca de telas
      body: PageView(
        controller: pc,
        children: _screens,
        onPageChanged: setPaginaAtual,
      ),

      // O BottomNavigationBar foi removido.
    );
  }
}
