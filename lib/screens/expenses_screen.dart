import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../db/expense_db.dart';

class ExpensesScreen extends StatefulWidget {
  final String currency;
  ExpensesScreen({required this.currency});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  List<Expense> expenses = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future _load() async {
    final list = await ExpenseDatabase.instance.getAllExpenses();
    setState(() => expenses = list);
  }

  Future _addDialog() async {
    final descCtrl = TextEditingController();
    final valueCtrl = TextEditingController();
    DateTime date = DateTime.now();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Nova despesa'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: descCtrl, decoration: InputDecoration(labelText: 'Descrição')),
              TextField(controller: valueCtrl, keyboardType: TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: 'Valor (${widget.currency})')),
              Row(
                children: [
                  Text('Data: ${DateFormat('yyyy-MM-dd').format(date)}'),
                  TextButton(onPressed: () async {
                    final picked = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2000), lastDate: DateTime(2100));
                    if (picked != null) setState(() => date = picked);
                  }, child: Text('Alterar'))
                ],
              )
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancelar')),
          ElevatedButton(onPressed: () async {
            final desc = descCtrl.text.trim();
            final val = double.tryParse(valueCtrl.text) ?? 0.0;
            if (desc.isEmpty) return;
            final e = Expense(description: desc, value: val, date: DateFormat('yyyy-MM-dd').format(date));
            await ExpenseDatabase.instance.insertExpense(e);
            await _load();
            Navigator.pop(context);
          }, child: Text('Salvar'))
        ],
      ),
    );
  }

  Future _delete(int id) async {
    await ExpenseDatabase.instance.deleteExpense(id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: expenses.isEmpty
          ? Center(child: Text('Nenhuma despesa registrada'))
          : ListView.builder(
              itemCount: expenses.length,
              itemBuilder: (context, i) {
                final e = expenses[i];
                return ListTile(
                  title: Text(e.description),
                  subtitle: Text(e.date),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('${widget.currency} ${e.value.toStringAsFixed(2)}'),
                    IconButton(icon: Icon(Icons.delete), onPressed: () => _delete(e.id!)),
                  ]),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addDialog,
        child: Icon(Icons.add),
      ),
    );
  }
}
