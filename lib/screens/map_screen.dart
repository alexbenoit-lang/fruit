import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/tree.dart';
import '../services/tree_repository.dart';
import 'add_tree_screen.dart';
import 'tree_detail_screen.dart';

const defaultCenter = LatLng(48.8627, 2.3499); // Paris

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _repo = TreeRepository();
  final _mapController = MapController();

  List<Tree> _trees = [];
  TreeStatus? _filter;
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
      final trees = await _repo.fetchTrees(status: _filter);
      if (!mounted) return;
      setState(() {
        _trees = trees;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Impossible de charger les arbres : $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fruits Partagés'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _load)],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Tous'),
                  selected: _filter == null,
                  onSelected: (_) {
                    setState(() => _filter = null);
                    _load();
                  },
                ),
                const SizedBox(width: 6),
                for (final status in TreeStatus.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      label: Text('${status.emoji} ${status.label}'),
                      selected: _filter == status,
                      onSelected: (_) {
                        setState(() => _filter = status);
                        _load();
                      },
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: defaultCenter,
                    initialZoom: 12,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'fr.fruitspartages.app',
                    ),
                    MarkerLayer(
                      markers: [
                        for (final tree in _trees)
                          Marker(
                            point: tree.position,
                            width: 44,
                            height: 44,
                            child: GestureDetector(
                              onTap: () => _openTree(tree),
                              child: _TreeMarker(tree: tree),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                if (_loading)
                  const Positioned.fill(
                    child: ColoredBox(
                      color: Colors.black26,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
                if (_error != null)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 12,
                    child: Card(
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(_error!),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('Ajouter un arbre'),
        onPressed: () async {
          final center = _mapController.camera.center;
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddTreeScreen(initialPosition: center),
            ),
          );
          _load();
        },
      ),
    );
  }

  Future<void> _openTree(Tree tree) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TreeDetailScreen(treeId: tree.id)),
    );
    _load();
  }
}

class _TreeMarker extends StatelessWidget {
  final Tree tree;

  const _TreeMarker({required this.tree});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF4C7A34), width: 2),
        boxShadow: const [BoxShadow(blurRadius: 3, color: Colors.black26)],
      ),
      alignment: Alignment.center,
      child: Text(tree.status.emoji, style: const TextStyle(fontSize: 18)),
    );
  }
}
