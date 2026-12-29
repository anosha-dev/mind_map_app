import 'package:flutter/material.dart';
import '../models/project_record.dart';
import '../services/firestore_error.dart';
import '../services/project_repository.dart';
import '../utils/helpers.dart';
import '../widgets/app_header.dart';
import '../widgets/app_search_bar.dart';
import '../widgets/project_record_card.dart';
import 'project_form_screen.dart';

class ProjectsTab extends StatefulWidget {
  /// Opens a Firestore project in your existing canvas tab.
  final ValueChanged<ProjectRecord> onOpenInCanvas;

  const ProjectsTab({super.key, required this.onOpenInCanvas});

  @override
  State<ProjectsTab> createState() => _ProjectsTabState();
}

class _ProjectsTabState extends State<ProjectsTab> {
  final _repo = ProjectRepository();
  final _searchController = TextEditingController();
  late Stream<List<ProjectRecord>> _stream = _repo.watchProjects();

  String _query = '';
  ProjectStatus? _statusFilter; // null = All
  String? _typeFilter; // null = All types

  List<ProjectRecord> _apply(List<ProjectRecord> all) {
    final q = _query.trim().toLowerCase();
    return all.where((p) {
      final matchQuery = q.isEmpty ||
          '${p.title} ${p.description} ${p.type}'.toLowerCase().contains(q);
      final matchStatus = _statusFilter == null || p.status == _statusFilter;
      final matchType = _typeFilter == null || p.type == _typeFilter;
      return matchQuery && matchStatus && matchType;
    }).toList();
  }

  void _openForm([ProjectRecord? record]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProjectFormScreen(existing: record)),
    );
  }

  Future<void> _confirmDelete(ProjectRecord p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Project?'),
        content: Text('Delete "${p.title}"? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _repo.delete(p.id);
      if (!mounted) return;
      showSuccess(context, 'Project deleted.');
    } catch (e) {
      if (!mounted) return;
      showMessage(context, friendlyFirestoreError(e));
    }
  }

  void _showTypeFilter() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Filter by type',
                  style: TextStyle(fontWeight: FontWeight.w900)),
            ),
            for (final t in ProjectRecord.types)
              ListTile(
                title: Text(t),
                trailing: _typeFilter == t
                    ? const Icon(Icons.check, color: purple)
                    : null,
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _typeFilter = t);
                },
              ),
            ListTile(
              leading: const Icon(Icons.clear),
              title: const Text('Clear type filter'),
              onTap: () {
                Navigator.pop(ctx);
                setState(() => _typeFilter = null);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
            child: AppHeader(
              onNotification: () =>
                  showMessage(context, 'Open notifications from Home.'),
              onProfile: () =>
                  showMessage(context, 'Use the Profile tab below.'),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('My Projects',
                      style:
                      TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
                  Text('Manage and organize all your projects in one place.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: AppSearchBar(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              onFilter: _showTypeFilter,
            ),
          ),
          const SizedBox(height: 10),
          // status filter chips
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              children: [
                _statusChip('All', null),
                for (final s in ProjectStatus.values) _statusChip(s.label, s),
                if (_typeFilter != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InputChip(
                      label: Text(_typeFilter!),
                      onDeleted: () => setState(() => _typeFilter = null),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: () => _openForm(),
                icon: const Icon(Icons.add),
                label: const Text('New Project'),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: StreamBuilder<List<ProjectRecord>>(
              stream: _stream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _ErrorView(
                    message: friendlyFirestoreError(snapshot.error!),
                    onRetry: () =>
                        setState(() => _stream = _repo.watchProjects()),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final all = snapshot.data ?? [];
                if (all.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No projects yet.\nTap "New Project" to add your first one.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                final shown = _apply(all);
                if (shown.isEmpty) {
                  return const Center(
                      child: Text('No projects match your search or filter.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
                  itemCount: shown.length,
                  itemBuilder: (_, i) {
                    final p = shown[i];
                    return ProjectRecordCard(
                      record: p,
                      onTap: () => _openForm(p),
                      onEdit: () => _openForm(p),
                      onDelete: () => _confirmDelete(p),
                      onOpenCanvas: () => widget.onOpenInCanvas(p),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String label, ProjectStatus? value) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: _statusFilter == value,
      onSelected: (_) => setState(() => _statusFilter = value),
    ),
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}