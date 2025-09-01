import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  final String currency;
  final double dailyLimit;
  final void Function(String, double) onSaved;
  SettingsScreen({required this.currency, required this.dailyLimit, required this.onSaved});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late String currency;
  late TextEditingController limitCtrl;

  @override
  void initState() {
    super.initState();
    currency = widget.currency;
    limitCtrl = TextEditingController(text: widget.dailyLimit.toString());
  }

  Future _save() async {
    final prefs = await SharedPreferences.getInstance();
    final parsed = double.tryParse(limitCtrl.text) ?? 0.0;
    await prefs.setString('currency', currency);
    await prefs.setDouble('dailyLimit', parsed);
    widget.onSaved(currency, parsed);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Preferências salvas')));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            value: currency,
            items: ['R\$', '\$', '€'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => currency = v ?? 'R\$'),
            decoration: InputDecoration(labelText: 'Moeda padrão'),
          ),
          TextField(
            controller: limitCtrl,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: 'Limite diário (${currency})'),
          ),
          SizedBox(height: 16),
          ElevatedButton(onPressed: _save, child: Text('Salvar')),
        ],
      ),
    );
  }
}
