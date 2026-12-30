import 'package:flutter/material.dart';
import '../models/project.dart';
import '../utils/helpers.dart';
import '../widgets/app_header.dart';
import '../widgets/app_search_bar.dart';
import '../widgets/project_card.dart';

class HomeTab extends StatefulWidget {
  final List<Project> projects;
  final ValueChanged<String> onCreate;
  final ValueChanged<Project> onOpen;
  final ValueChanged<Project> onDelete;
  final ValueChanged<Project> onDuplicate;
  final ValueChanged<Project> onRename;
  final VoidCallback onViewAll;
  final VoidCallback onProfile;
  final VoidCallback onNotification;

  const HomeTab({
    super.key,
    required this.projects,
    required this.onCreate,
    required this.onOpen,
    required this.onDelete,
    required this.onDuplicate,
    required this.onRename,
    required this.onViewAll,
    required this.onProfile,
    required this.onNotification,
  });

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final searchController = TextEditingController();
  String query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.projects
        .where((p) => '${p.name} ${p.type}'
        .toLowerCase()
        .contains(query.toLowerCase()))
        .toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeader(
                onNotification: widget.onNotification,
                onProfile: widget.onProfile),
            const SizedBox(height: 24),
            AnimatedBuilder(
              animation: appSession,
              builder: (_, __) => Text('Hello, ${appSession.name}!',
                  style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic)),
            ),
            const SizedBox(height: 3),
            const Text('Turn your ideas into beautiful diagrams\nand mind maps.',
                style: TextStyle(color: Color(0xFF5D5B78))),
            const SizedBox(height: 20),
            AppSearchBar(
              controller: searchController,
              onChanged: (v) => setState(() => query = v),
              onFilter: () => showMessage(
                  context, 'Search matches project name and project type.'),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                onPressed: () => _showCreateMenu(context),
                icon: const Icon(Icons.add),
                label: const Text('Create New',
                    style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                    child: _createTypeCard(
                        Icons.psychology_alt_outlined,
                        'Mind Map',
                        'Organise your thoughts and ideas',
                        const Color(0xFFFFE7E3))),
                const SizedBox(width: 10),
                Expanded(
                    child: _createTypeCard(
                        Icons.account_tree_outlined,
                        'Diagram',
                        'Create flowcharts, structure and more.',
                        const Color(0xFFDDEEFF))),
                const SizedBox(width: 10),
                Expanded(
                    child: _createTypeCard(
                        Icons.description_outlined,
                        'Blank Canvas',
                        'Start from scratch and be creative',
                        const Color(0xFFDFF5E5))),
              ],
            ),
            const SizedBox(height: 25),
            Row(
              children: [
                const Icon(Icons.access_time, size: 26),
                const SizedBox(width: 7),
                const Expanded(
                    child: Text('Recent Projects',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800))),
                TextButton(
                    onPressed: widget.onViewAll,
                    child: const Text('View All >')),
              ],
            ),
            const SizedBox(height: 8),
            if (filtered.isEmpty)
              const Center(
                  child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('No projects found.')))
            else
              ...filtered.take(3).map((p) => ProjectCard(
                project: p,
                onOpen: () => widget.onOpen(p),
                onDelete: () => _confirmDelete(p),
                onRename: () => widget.onRename(p),
                onDuplicate: () => widget.onDuplicate(p),
              )),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(Project project) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Delete Project?'),
        content: Text('Delete "${project.name}" and its diagram?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) widget.onDelete(project);
  }

  void _showCreateMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Create New',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              _createChoice(sheet, 'Mind Map', Icons.psychology_alt_outlined),
              _createChoice(sheet, 'Diagram', Icons.account_tree_outlined),
              _createChoice(sheet, 'Blank Canvas', Icons.description_outlined),
            ],
          ),
        ),
      ),
    );
  }

  Widget _createChoice(BuildContext sheet, String title, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: purple),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        Navigator.pop(sheet);
        widget.onCreate(title);
      },
    );
  }

  Widget _createTypeCard(
      IconData icon, String title, String subtitle, Color color) {
    return InkWell(
      onTap: () => widget.onCreate(title),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 175,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white, width: 2)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: purple, size: 35),
            const SizedBox(height: 8),
            Text(title,
                style: const TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.w900,
                    fontSize: 16)),
            const SizedBox(height: 4),
            Expanded(
                child: Text(subtitle,
                    style: const TextStyle(
                        color: Colors.black87, fontSize: 11))),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}