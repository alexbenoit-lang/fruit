import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/tree.dart';
import '../services/tree_repository.dart';

const fruitTypes = [
  'Pommier',
  'Poirier',
  'Cerisier',
  'Prunier',
  'Pêcher',
  'Abricotier',
  'Noyer',
  'Figuier',
  'Châtaignier',
  'Mûrier / ronces',
  'Framboisier',
  'Autre',
];

class AddTreeScreen extends StatefulWidget {
  final LatLng initialPosition;

  const AddTreeScreen({super.key, required this.initialPosition});

  @override
  State<AddTreeScreen> createState() => _AddTreeScreenState();
}

class _AddTreeScreenState extends State<AddTreeScreen> {
  final _repo = TreeRepository();
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _periodController = TextEditingController();

  late LatLng _position = widget.initialPosition;
  String _fruitType = fruitTypes.first;
  TreeStatus _status = TreeStatus.private;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _descriptionController.dispose();
    _periodController.dispose();
    super.dispose();
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _error = null);
    try {
      final permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() => _error = 'Permission de localisation refusée.');
        return;
      }
      final position = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      setState(
        () => _position = LatLng(position.latitude, position.longitude),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Localisation indisponible : $e');
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _repo.createTree(
        status: _status,
        fruitType: _fruitType,
        latitude: _position.latitude,
        longitude: _position.longitude,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        harvestPeriod: _periodController.text.trim().isEmpty
            ? null
            : _periodController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Arbre ajouté, merci ! 🌳')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = "Échec de l'enregistrement : $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter un arbre')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<TreeStatus>(
              segments: [
                for (final status in TreeStatus.values)
                  ButtonSegment(
                    value: status,
                    label: Text('${status.emoji} ${status.label}'),
                  ),
              ],
              selected: {_status},
              onSelectionChanged: (selection) =>
                  setState(() => _status = selection.first),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _fruitType,
              decoration: const InputDecoration(
                labelText: 'Type de fruit',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final type in fruitTypes)
                  DropdownMenuItem(value: type, child: Text(type)),
              ],
              onChanged: (value) => setState(() => _fruitType = value!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _periodController,
              decoration: const InputDecoration(
                labelText: 'Période de récolte (ex : septembre à octobre)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description, accès, consignes…',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.location_on_outlined),
                title: Text(
                  'Position : ${_position.latitude.toStringAsFixed(5)}, '
                  '${_position.longitude.toStringAsFixed(5)}',
                ),
                subtitle: const Text(
                  "Par défaut : centre de la carte. Ajustez avec votre position GPS.",
                ),
                trailing: TextButton(
                  onPressed: _saving ? null : _useCurrentLocation,
                  child: const Text('Ma position'),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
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
              label: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}
