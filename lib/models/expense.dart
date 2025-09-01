class Expense {
  int? id;
  String description;
  double value;
  String date; // ISO yyyy-mm-dd

  Expense({
    this.id,
    required this.description,
    required this.value,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'description': description,
      'value': value,
      'date': date,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as int?,
      description: map['description'] as String,
      value: (map['value'] as num).toDouble(),
      date: map['date'] as String,
    );
  }
}
