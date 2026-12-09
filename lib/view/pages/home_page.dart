import 'package:flutter/material.dart';

import 'about_page.dart';
import 'favorites_page.dart';
import 'product_form_page.dart';
import 'product_list_page.dart';

/// Tela principal: BottomNavigationBar com as abas Produtos, Favoritos e Sobre.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  static const List<String> _titles = ['Produtos', 'Favoritos', 'Sobre'];
  static const List<Widget> _pages = <Widget>[
    ProductListPage(),
    FavoritesPage(),
    AboutPage(),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  void _openNewProductForm() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ProductFormPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_selectedIndex])),
      // IndexedStack mantém a posição da rolagem de cada aba.
      body: IndexedStack(index: _selectedIndex, children: _pages),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _openNewProductForm,
              icon: const Icon(Icons.add),
              label: const Text('Novo produto'),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            activeIcon: Icon(Icons.inventory_2),
            label: 'Produtos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: 'Favoritos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info_outline),
            activeIcon: Icon(Icons.info),
            label: 'Sobre',
          ),
        ],
      ),
    );
  }
}
