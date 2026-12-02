import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controller.dart';
import 'pages/compose_page.dart';
import 'pages/explore_page.dart';
import 'pages/feed_page.dart';
import 'pages/profile_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(SocialApp(prefs: prefs));
}

class SocialApp extends StatelessWidget {
  /// [prefs] enables persistence; leave null for an in-memory app (tests).
  const SocialApp({super.key, this.prefs});

  final SharedPreferences? prefs;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Social',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: HomeShell(prefs: prefs),
    );
  }
}

/// Bottom-navigation shell: Home, Explore and Profile tabs.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.prefs});

  final SharedPreferences? prefs;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final SocialController _controller =
      SocialController(prefs: widget.prefs);
  int _index = 0;

  static const List<String> _titles = <String>['Flutter Social', 'Explore', 'Profile'];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _compose() {
    Navigator.of(context).push(MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => ComposePage(controller: _controller),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          FeedPage(controller: _controller),
          ExplorePage(controller: _controller),
          ProfilePage(controller: _controller, user: SocialController.me, isTab: true),
        ],
      ),
      floatingActionButton: _index == 2
          ? null
          : FloatingActionButton(
              onPressed: _compose,
              tooltip: 'New post',
              child: const Icon(Icons.edit),
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Explore'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
