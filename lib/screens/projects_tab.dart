import 'package:flutter/material.dart';
import '../models/project.dart';
import '../utils/helpers.dart';
import '../widgets/app_header.dart';
import '../widgets/app_search_bar.dart';
import '../widgets/project_card.dart';

class ProjectsTab extends StatefulWidget {
  final List<Project> projects;
  final ValueChanged<Project> onOpen;
  final ValueChanged<Project> onDelete;
  final ValueChanged<Project> onDuplicate;
  final ValueChanged<Project> onRename;
  final ValueChanged<String> onCreate;

  const ProjectsTab({
    super.key,
    required this.projects,
    required this.onOpen,
    required this.onDelete,
    required this.onDuplicate,
    required this.onRename,
    required this.onCreate,
  });

  @override
  State<ProjectsTab> createState() => _ProjectsTabState();
}

class _ProjectsTabState extends State<ProjectsTab> {
  String query = '';
  final controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final filtered = widget.projects.where((p) => '${p.name} ${p.type}'.toLowerCase().contains(query.toLowerCase())).toList();
    return SafeArea(
      child: Column(
        children: [
          Padding(padding: const EdgeInsets.fromLTRB(18, 14, 18, 10), child: AppHeader(onNotification: () => showMessage(context, 'Open notifications from Home.'), onProfile: () => showMessage(context, 'Use the Profile tab below.'))),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: Align(alignment: Alignment.centerLeft, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('My Projects', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)), Text('Manage and organize all your projects in one place.')]))),
          const SizedBox(height: 16),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: AppSearchBar(controller: controller, onChanged: (v) => setState(() => query = v), onFilter: () => _showFilter(context))),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(onPressed: () => _showCreate(context), icon: const Icon(Icons.add), label: const Text('New Project')),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('No projects found.'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
                    itemCount: filtered.length,
                    itemBuilder: (_, index) {
                      final p = filtered[index];
                      return ProjectCard(
                        project: p,
                        onOpen: () => widget.onOpen(p),
                        onDelete: () => _confirmDelete(p),
                        onRename: () => widget.onRename(p),
                        onDuplicate: () => widget.onDuplicate(p),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(Project project) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Project?'),
        content: Text('Delete "${project.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) widget.onDelete(project);
  }

  void _showFilter(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const ListTile(title: Text('Search tips', style: TextStyle(fontWeight: FontWeight.w900))),
          ListTile(leading: const Icon(Icons.psychology), title: const Text('Mind Map'), onTap: () { Navigator.pop(context); controller.text = 'Mind Map'; setState(() => query = 'Mind Map'); }),
          ListTile(leading: const Icon(Icons.account_tree), title: const Text('Diagram'), onTap: () { Navigator.pop(context); controller.text = 'Diagram'; setState(() => query = 'Diagram'); }),
          ListTile(leading: const Icon(Icons.description), title: const Text('Blank Canvas'), onTap: () { Navigator.pop(context); controller.text = 'Blank Canvas'; setState(() => query = 'Blank Canvas'); }),
          ListTile(leading: const Icon(Icons.clear), title: const Text('Clear filter'), onTap: () { Navigator.pop(context); controller.clear(); setState(() => query = ''); }),
        ]),
      ),
    );
  }

  void _showCreate(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Padding(padding: EdgeInsets.all(18), child: Text('Create New', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900))),
          for (final type in ['Mind Map', 'Diagram', 'Blank Canvas'])
            ListTile(title: Text(type), trailing: const Icon(Icons.chevron_right), onTap: () { Navigator.pop(context); widget.onCreate(type); }),
        ]),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
