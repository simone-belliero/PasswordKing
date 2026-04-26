import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/account.dart';
import '../providers/account_provider.dart';

class AccountFormScreen extends StatefulWidget {
  final Account? account; // null = nuovo account

  const AccountFormScreen({super.key, this.account});

  @override
  State<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends State<AccountFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _descController;
  late TextEditingController _loginController;
  late TextEditingController _pwController;
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _descController = TextEditingController(text: widget.account?.description);
    _loginController = TextEditingController(text: widget.account?.login);
    _pwController = TextEditingController(text: widget.account?.password);
    _notesController = TextEditingController(text: widget.account?.notes);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.account != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Modifica Account" : "Nuovo Account"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: "Descrizione *"),
                validator: (value) => value!.isEmpty ? "Obbligatorio" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _loginController,
                decoration: const InputDecoration(labelText: "Login / Email"),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _pwController,
                decoration: const InputDecoration(labelText: "Password"),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: "Note"),
                maxLines: 4,
              ),
              const SizedBox(height: 40),

              // Pulsante Salva
              ElevatedButton(
                onPressed: () => _saveAccount(context),
                child: Text(isEditing ? "SALVA MODIFICHE" : "CREA ACCOUNT"),
              ),

              // Pulsante Elimina (solo in modifica)
              if (isEditing) ...[
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => _deleteAccount(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Colors.redAccent),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("ELIMINA ACCOUNT", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _saveAccount(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    final account = Account(
      id: widget.account?.id,
      description: _descController.text.trim(),
      login: _loginController.text.trim(),
      password: _pwController.text.trim(),
      notes: _notesController.text.trim(),
    );

    final provider = context.read<AccountProvider>();

    if (widget.account == null) {
      provider.addAccount(account);
    } else {
      provider.updateAccount(account);
    }

    Navigator.pop(context);
  }

  void _deleteAccount(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Conferma eliminazione"),
        content: const Text("Vuoi davvero eliminare questo account?\nL'operazione non può essere annullata."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annulla"),
          ),
          TextButton(
            onPressed: () {
              final provider = context.read<AccountProvider>();
              provider.deleteAccount(widget.account!.id);
              Navigator.pop(context); // chiudi dialog
              Navigator.pop(context); // chiudi form
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("ELIMINA", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}