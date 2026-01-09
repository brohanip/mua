import 'package:flutter/material.dart';
import 'screens/portfolio_screen.dart';
import 'screens/jobs_screen.dart';
import 'screens/history_screen.dart';
import 'screens/image_viewer.dart';
import 'screens/before_after_viewer.dart';
import 'services/ad_manager.dart';
import 'screens/premium_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AdManager.instance.initialize();
  runApp(const MuaApp());
}

class MuaApp extends StatelessWidget {
  const MuaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = ColorScheme.fromSeed(seedColor: const Color(0xFFB980F0));
    return MaterialApp(
      title: 'MUA - Makeup Artist',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colorScheme,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFDF8FF),
        fontFamily: 'Roboto',
        appBarTheme: AppBarTheme(
          backgroundColor: colorScheme.primaryContainer,
          foregroundColor: colorScheme.onPrimaryContainer,
          centerTitle: true,
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          selectedItemColor: colorScheme.primary,
          unselectedItemColor: Colors.grey[600],
          type: BottomNavigationBarType.fixed,
        ),
      ),
      home: const _RootTabs(),
      onGenerateRoute: (RouteSettings settings) {
        if (settings.name == '/viewer') {
          final String path = settings.arguments as String;
          return MaterialPageRoute<void>(
            builder: (_) => ImageViewerScreen(path: path),
          );
        }
        if (settings.name == '/beforeAfter') {
          final Object? args = settings.arguments;
          if (args is dynamic) {
            final dynamic d = args;
            // Expecting object with title, before, after fields
            return MaterialPageRoute<void>(
              builder: (_) => BeforeAfterViewer(
                title: d.title as String,
                before: d.before as String?,
                after: d.after as String,
              ),
            );
          }
        }
        if (settings.name == '/premium') {
          return MaterialPageRoute<void>(
            builder: (_) => const PremiumScreen(),
          );
        }
        return null;
      },
    );
  }
}

class _RootTabs extends StatefulWidget {
  const _RootTabs({super.key});

  @override
  State<_RootTabs> createState() => _RootTabsState();
}

class _RootTabsState extends State<_RootTabs> {
  int _index = 0;

  final List<Widget> _pages = const <Widget>[
    JobsScreen(),
    PortfolioScreen(),
    HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (int value) => setState(() => _index = value),
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.event_note_rounded), label: 'Boking'),
          BottomNavigationBarItem(icon: Icon(Icons.photo_library_rounded), label: 'Portfolio'),
          BottomNavigationBarItem(icon: Icon(Icons.history_rounded), label: 'Riwayat'),
        ],
      ),
    );
  }
}
