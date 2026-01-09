import 'package:flutter/material.dart';
import 'screens/portfolio_screen.dart';
import 'screens/jobs_screen.dart';
import 'screens/history_screen.dart';
import 'screens/image_viewer.dart';
import 'screens/before_after_viewer.dart';
import 'services/ad_manager.dart';
import 'screens/premium_screen.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AdManager.instance.initialize();
  runApp(const MuaApp());
}

class MuaApp extends StatelessWidget {
  const MuaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFB980F0),
      brightness: Brightness.light,
    );
    return MaterialApp(
      title: 'MUA - Makeup Artist',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colorScheme,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFAF5FF),
        fontFamily: 'Roboto',
        appBarTheme: AppBarTheme(
          backgroundColor: colorScheme.primaryContainer,
          foregroundColor: colorScheme.onPrimaryContainer,
          centerTitle: true,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(20),
            ),
          ),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          selectedItemColor: colorScheme.primary,
          unselectedItemColor: Colors.grey[600],
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 8,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: colorScheme.primary,
          foregroundColor: Colors.white,
          elevation: 4,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      home: const SplashScreen(),
      onGenerateRoute: (RouteSettings settings) {
        if (settings.name == '/home') {
          return MaterialPageRoute<void>(
            builder: (_) => const _RootTabs(),
          );
        }
        if (settings.name == '/viewer') {
          final String path = settings.arguments as String;
          return MaterialPageRoute<void>(
            builder: (_) => ImageViewerScreen(path: path),
            settings: settings,
          );
        }
        if (settings.name == '/beforeAfter') {
          final Object? args = settings.arguments;
          if (args != null) {
            final dynamic d = args;
            // Expecting object with title, before, after fields
            return MaterialPageRoute<void>(
              builder: (_) => BeforeAfterViewer(
                title: d.title as String,
                before: d.before as String?,
                after: d.after as String,
              ),
              settings: settings,
            );
          }
        }
        if (settings.name == '/premium') {
          return MaterialPageRoute<void>(
            builder: (_) => const PremiumScreen(),
            settings: settings,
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
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (int value) => setState(() => _index = value),
          elevation: 8,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: scheme.primary,
          unselectedItemColor: Colors.grey[600],
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.event_note_rounded),
              activeIcon: Icon(Icons.event_note_rounded),
              label: 'Boking',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.photo_library_rounded),
              activeIcon: Icon(Icons.photo_library_rounded),
              label: 'Portfolio',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history_rounded),
              activeIcon: Icon(Icons.history_rounded),
              label: 'Riwayat',
            ),
          ],
        ),
      ),
    );
  }
}
