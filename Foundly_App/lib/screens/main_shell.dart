import 'package:flutter/material.dart';

import '../widgets/app_bottom_nav.dart';
import 'community.dart';
import 'mytags.dart';
import 'store.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final _pages = const <Widget>[
    CommunityScreen(),
    MyTagsScreen(),
    SizedBox.shrink(),
    StoreScreen(),
    ProfileScreen(),
  ];

  void _onTap(int i) {
    if (i == 2) {
      Navigator.pushNamed(context, '/scan-to-link');
      return;
    }
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: SafeArea(
        child: AppBottomNav(currentIndex: _index, onTap: _onTap),
      ),
    );
  }
}
