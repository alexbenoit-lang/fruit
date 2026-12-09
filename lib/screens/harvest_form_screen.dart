import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/tree_repository.dart';

class HarvestFormScreen extends StatefulWidget {
  final String treeId;

  const HarvestFormScreen({super.key, required this.treeId});

  @override
  State<HarvestFormScreen> createState() => _HarvestFormScreenState();
}

class _HarvestFormScreenState extends State<HarvestFormScreen> {
  final _repo = TreeRepository();
  final _notesController = TextEditingController();

  DateTime _date = DateTime.now().add(const Duration(days: 7));
  TimeOfDay _start = const TimeOfDay(hour: 10, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 12, minute: 0);
  int _maxParticipants = 10;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime({required bool isStart}) async {
    final initial = isStart ? _start : _end;
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    setState(() => isStart ? _start = picked : _end = picked);
  }

  Future<void> _save() async {
    final startsAt = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _start.hour,
      _start.minute,
    );
    final endsAt = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _end.hour,
      _end.minute,
    );
    if (!endsAt.isAfter(startsAt)) {
      setState(() => _error = "L'heure de fin doit être après l'heure de début.");
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _repo.createHarvestEvent(
        treeId: widget.treeId,
        startsAt: startsAt,
        endsAt: endsAt,
        maxParticipants: _maxParticipants,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = "Échec de la création : $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('d MMMM y', 'fr');
    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau créneau de récolte')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_today_outlined),
              title: Text(dateFormat.format(_date)),
              trailing: TextButton(
                onPressed: _pickDate,
                child: const Text('Changer'),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.login_outlined),
                    title: Text(_start.format(context)),
                    subtitle: const Text('Début'),
                    onTap: () => _pickTime(isStart: true),
                  ),
                ),
              ),
              Expanded(
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.logout_outlined),
                    title: Text(_end.format(context)),
                    subtitle: const Text('Fin'),
                    onTap: () => _pickTime(isStart: false),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            value: _maxParticipants,
            decoration: const InputDecoration(
              labelText: 'Nombre maximum de participants',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final n in [3, 5, 10, 20, 50])
                DropdownMenuItem(value: n, child: Text('$n')),
            ],
            onChanged: (value) => setState(() => _maxParticipants = value!),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Consignes (accès, matériel, règles du jardin…)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            label: const Text('Créer le créneau'),
          ),
        ],
      ),
    );
  }
}
