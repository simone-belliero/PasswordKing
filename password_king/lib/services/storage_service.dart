import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import '../models/account.dart';

class StorageService {
  final _secureStorage = const FlutterSecureStorage();
  static const String _key = 'accounts_data';

  // Salva lista account in modo sicuro (criptato)
  Future<void> saveAccounts(List<Account> accounts) async {
    final jsonList = accounts.map((a) => a.toJson()).toList();
    final jsonString = jsonEncode(jsonList);
    await _secureStorage.write(key: _key, value: jsonString);
  }

  // Carica lista account
  Future<List<Account>> loadAccounts() async {
    final jsonString = await _secureStorage.read(key: _key);
    if (jsonString == null) return [];

    final jsonList = jsonDecode(jsonString) as List;
    return jsonList.map((json) => Account.fromJson(json)).toList();
  }

  // EXPORT CSV
  Future<String> exportToCsv() async {
    final accounts = await loadAccounts();
    if (accounts.isEmpty) return "";

    List<List<dynamic>> csvData = [
      ['Descrizione', 'Login', 'Password', 'Note'],
    ];

    for (var account in accounts) {
      csvData.add(account.toCsvRow());
    }

    final csvString = const ListToCsvConverter().convert(csvData);

    // Salva nella cartella Download
    final directory = await getExternalStorageDirectory(); // o getApplicationDocumentsDirectory()
    final downloadDir = Directory('/storage/emulated/0/Download');
    
    if (!await downloadDir.exists()) {
      await downloadDir.create(recursive: true);
    }

    final fileName = "password_king_export_${DateTime.now().millisecondsSinceEpoch}.csv";
    final file = File('${downloadDir.path}/$fileName');
    
    await file.writeAsString(csvString);

    print("✅ File salvato in: ${file.path}");
    return file.path;
  }

  // IMPORT CSV
  Future<int> importFromCsv(String filePath) async {
    try {
      final file = File(filePath);
      String csvString = await file.readAsString();

      final csvData = const CsvToListConverter().convert(csvString);

      List<Account> imported = [];
      for (var row in csvData.skip(1)) {
        if (row.isNotEmpty) {
          imported.add(Account.fromCsvRow(row));
        }
      }

      final existing = await loadAccounts();
      final Map<String, Account> allMap = { for (var a in existing) a.description.toLowerCase() + a.login.toLowerCase(): a };

      int added = 0;
      for (var acc in imported) {
        String key = (acc.description + acc.login).toLowerCase();
        
        if (!allMap.containsKey(key)) {
          // Nuovo account
          allMap[key] = acc;
          added++;
        } else {
          // Esiste già → aggiorna (opzionale)
          allMap[key] = acc;   // ← se vuoi aggiornare i dati esistenti
        }
      }

      final allAccounts = allMap.values.toList();
      await saveAccounts(allAccounts);

      print("✅ Import completato: $added nuovi account aggiunti");
      return added;

    } catch (e) {
      print("❌ Errore import: $e");
      rethrow;
    }
  }
}