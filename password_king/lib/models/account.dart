import 'package:uuid/uuid.dart';

class Account {
  final String id;
  final String description;
  final String login;
  final String password;
  final String notes;

  Account({
    String? id,
    required this.description,
    required this.login,
    required this.password,
    this.notes = '',
  }) : id = id ?? const Uuid().v4();

  // Per salvare in JSON / CSV
  Map<String, dynamic> toJson() => {
        'id': id,
        'description': description,
        'login': login,
        'password': password,
        'notes': notes,
      };

  factory Account.fromJson(Map<String, dynamic> json) => Account(
        id: json['id'],
        description: json['description'],
        login: json['login'],
        password: json['password'],
        notes: json['notes'] ?? '',
      );

  // Per CSV
  List<dynamic> toCsvRow() => [description, login, password, notes];

  factory Account.fromCsvRow(List<dynamic> row) => Account(
        description: row[0].toString(),
        login: row.length > 1 ? row[1].toString() : '',
        password: row.length > 2 ? row[2].toString() : '',
        notes: row.length > 3 ? row[3].toString() : '',
      );
}