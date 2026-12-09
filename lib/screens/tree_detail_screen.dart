import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/harvest.dart';
import '../models/tree.dart';
import '../services/auth_service.dart';
import '../services/tree_repository.dart';
import 'harvest_form_screen.dart';

class TreeDetailScreen extends StatefulWidget {
  final String treeId;

  const TreeDetailScreen({super.key, required this.treeId});

  @override
  State<TreeDetailScreen> createState() => _TreeDetailScreenState();
}

class _TreeDetailScreenState extends State<TreeDetailScreen> {
  final _repo = TreeRepository();

  Tree? _tree;
  List<HarvestEvent> _events = [];
  List<TreeReport> _reports = [];
  final Map<String, int> _participationCounts = {};
  final Map<String, bool> _isParticipating = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final tree = await _repo.fetchTree(widget.treeId);
      final events = await _repo.fetchHarvestEvents(widget.treeId);
      final reports = await _repo.fetchReports(widget.treeId);
      final counts = <String, int>{};
      final participating = <String, bool>{};
      for (final event in events) {
        counts[event.id] = await _repo.participationCount(event.id);
        participating[event.id] = await _repo.isParticipating(event.id);
      }
      if (!mounted) return;
      setState(() {
        _tree = tree;
        _events = events;
        _reports = reports;
        _participationCounts
          ..clear()
          ..addAll(counts);
        _isParticipating
          ..clear()
          ..addAll(participating);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Impossible de charger la fiche : $e';
        _loading = false;
      });
    }
  }

  Future<void> _toggleParticipation(HarvestEvent event) async {
    if (AuthService.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Connectez-vous pour participer.')),
      );
      return;
    }
    final joined = _isParticipating[event.id] ?? false;
    try {
      if (joined) {
        await _repo.leaveHarvestEvent(event.id);
      } else {
        await _repo.joinHarvestEvent(event.id);
      }
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  Future<void> _addReport(ReportType type) async {
    if (AuthService.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Connectez-vous pour signaler.')),
      );
      return;
    }
    try {
      await _repo.addReport(widget.treeId, type);
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tree = _tree;
    return Scaffold(
      appBar: AppBar(title: const Text('Fiche arbre')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : tree == null
                  ? const Center(child: Text('Arbre introuvable'))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text(
                          '${tree.status.emoji} ${tree.fruitType}',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Statut : ${tree.status.label} · '
                          'Ajouté le ${DateFormat('d MMMM y', 'fr').format(tree.createdAt)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (tree.harvestPeriod != null) ...[
                          const SizedBox(height: 8),
                          Text('🗓️ Récolte : ${tree.harvestPeriod}'),
                        ],
                        if (tree.description != null &&
                            tree.description!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(tree.description!),
                        ],
                        const SizedBox(height: 16),
                        Text(
                          'Signaler l\u2019état des fruits',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final type in ReportType.values)
                              OutlinedButton(
                                onPressed: () => _addReport(type),
                                child: Text('${type.emoji} ${type.label}'),
                              ),
                          ],
                        ),
                        if (_reports.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          for (final report in _reports.take(5))
                            ListTile(
                              dense: true,
                              leading: Text(report.reportType.emoji),
                              title: Text(report.reportType.label),
                              subtitle: report.note == null
                                  ? null
                                  : Text(report.note!),
                              trailing: Text(
                                DateFormat('d MMM', 'fr')
                                    .format(report.createdAt),
                              ),
                            ),
                        ],
                        const Divider(height: 32),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Créneaux de récolte',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (AuthService.currentUser?.id == tree.createdBy)
                              FilledButton.tonalIcon(
                                icon: const Icon(Icons.event),
                                label: const Text('Ouvrir un créneau'),
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          HarvestFormScreen(treeId: tree.id),
                                    ),
                                  );
                                  _load();
                                },
                              ),
                          ],
                        ),
                        if (_events.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              'Aucun créneau pour le moment. '
                              'Le propriétaire peut en ouvrir un.',
                            ),
                          )
                        else
                          for (final event in _events)
                            Card(
                              child: ListTile(
                                title: Text(
                                  DateFormat('d MMMM y à HH:mm', 'fr')
                                      .format(event.startsAt),
                                ),
                                subtitle: Text(
                                  '${_participationCounts[event.id] ?? 0} / '
                                  '${event.maxParticipants} participants'
                                  '${event.notes == null ? '' : ' · ${event.notes}'}',
                                ),
                                trailing: _isParticipating[event.id] == true
                                    ? FilledButton.tonal(
                                        onPressed: () =>
                                            _toggleParticipation(event),
                                        child: const Text('Annuler'),
                                      )
                                    : FilledButton(
                                        onPressed: () =>
                                            _toggleParticipation(event),
                                        child: const Text('Participer'),
                                      ),
                              ),
                            ),
                      ],
                    ),
    );
  }
}
