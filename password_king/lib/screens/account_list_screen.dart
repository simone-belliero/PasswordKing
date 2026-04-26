import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/account_provider.dart';
import 'account_form_screen.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart'; // Aggiungi questa dipendenza se vuoi
import '../services/storage_service.dart';
import 'dart:io';

class AccountListScreen extends StatefulWidget {
  const AccountListScreen({super.key});

  @override
  State<AccountListScreen> createState() => _AccountListScreenState();
}

class _AccountListScreenState extends State<AccountListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Consumer<AccountProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text("Lista Accounts"),
            actions: [
              IconButton(
                icon: const Icon(Icons.import_export),
                onPressed: () => _showImportExportMenu(context, provider),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: TextField(
                  controller: _searchController,
                  onChanged: provider.search,
                  decoration: const InputDecoration(
                    hintText: "Cerca in tutti i campi...",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              Expanded(
                child: provider.accounts.isEmpty
                    ? const Center(
                        child: Text("Nessun account salvato", 
                                    style: TextStyle(color: Colors.grey, fontSize: 16)))
                    : ListView.builder(
                        itemCount: provider.accounts.length,
                        itemBuilder: (context, index) {
                            final account = provider.accounts[index];
                            return ListTile(
                            leading: const CircleAvatar(
                                backgroundColor: Color(0xFF2A2A2A),
                                child: Icon(Icons.key, color: Colors.orangeAccent),
                            ),
                            title: Text(account.description),
                            subtitle: Text(account.login, style: const TextStyle(color: Colors.grey)),
                            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                builder: (_) => AccountFormScreen(account: account),
                                ),
                            ).then((_) => provider.loadAccounts()),
                            );
                        },
                        ),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AccountFormScreen()),
            ).then((_) => provider.loadAccounts()),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  void _showImportExportMenu(BuildContext context, AccountProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                "Gestione Backup",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.download, color: Colors.orangeAccent),
              title: const Text("Esporta CSV", style: TextStyle(color: Colors.white)),
              onTap: () async {
                Navigator.pop(bottomSheetContext);
                _exportCsv(context);   // ← separata
              },
            ),
            ListTile(
              leading: const Icon(Icons.upload, color: Colors.orangeAccent),
              title: const Text("Importa CSV", style: TextStyle(color: Colors.white)),
              onTap: () async {
                Navigator.pop(bottomSheetContext);
                _importCsv(context, provider);   // ← separata
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // === FUNZIONI SEPARATE ===
  Future<void> _exportCsv(BuildContext context) async {
    try {
      final storage = StorageService();
      final path = await storage.exportToCsv();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("✅ File salvato in Download/\n$path"),
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: "APRI",
              onPressed: () {
                // Qui puoi aggiungere apertura con file manager se vuoi
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Errore: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _importCsv(BuildContext context, AccountProvider provider) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result == null || result.files.isEmpty) return;

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Importazione in corso...")),
        );
      }

      final storage = StorageService();
      final count = await storage.importFromCsv(result.files.single.path!);

      await provider.loadAccounts();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("$count account importati con successo!"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print("❌ ERRORE IMPORT: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Errore durante l'import: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAccountOptions(BuildContext context, Account, AccountProvider provider) {
    // Qui puoi mostrare dialog con modifica / elimina / copia password
    // Per brevità lo implementiamo nel prossimo messaggio se vuoi
  }
}