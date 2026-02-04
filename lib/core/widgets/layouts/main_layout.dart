import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_colors.dart';

/// Layout principal de AmbuTrack Mobile
///
/// Contiene un BottomNavigationBar con las opciones principales:
/// - Home
/// - Checklist
/// - Partes
/// - Perfil
class MainLayout extends StatefulWidget {
  const MainLayout({required this.child, super.key});

  final Widget child;

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  // Mapeo de rutas a índices del BottomNavigationBar
  final Map<String, int> _routeToIndex = {
    '/': 0,
    '/checklist-ambulancia': 1,
    '/partes-diarios': 2,
    '/perfil': 3,
  };

  // Mapeo de índices a rutas
  final List<String> _indexToRoute = [
    '/',
    '/checklist-ambulancia',
    '/partes-diarios',
    '/perfil',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateCurrentIndex();
  }

  void _updateCurrentIndex() {
    final String location = GoRouterState.of(context).matchedLocation;
    setState(() {
      _currentIndex = _routeToIndex[location] ?? 0;
    });
  }

  void _onItemTapped(int index) {
    if (index != _currentIndex) {
      context.go(_indexToRoute[index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: widget.child),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondaryLight,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.checklist),
            label: 'Checklist',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: 'Partes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
