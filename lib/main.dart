import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/expenses_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String currency = 'R\$';
  double dailyLimit = 0.0;
  bool loaded = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      currency = prefs.getString('currency') ?? 'R\$';
      dailyLimit = prefs.getDouble('dailyLimit') ?? 0.0;
      loaded = true;
    });
  }

  void _updatePrefs(String newCurrency, double newLimit) {
    setState(() {
      currency = newCurrency;
      dailyLimit = newLimit;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!loaded) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }
    return MaterialApp(
      title: 'Controle de Gasto',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: HomePage(
        currency: currency,
        dailyLimit: dailyLimit,
        onPrefsChanged: _updatePrefs,
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final String currency;
  final double dailyLimit;
  final void Function(String, double) onPrefsChanged;
  const HomePage({
    Key? key,
    required this.currency,
    required this.dailyLimit,
    required this.onPrefsChanged,
  }) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      ExpensesScreen(currency: widget.currency),
      SettingsScreen(
        currency: widget.currency,
        dailyLimit: widget.dailyLimit,
        onSaved: (c, d) => widget.onPrefsChanged(c, d),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Controle de Gasto - Viagem')),
      body: pages[index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Despesas'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Configurações'),
        ],
      ),
    );
  }
}