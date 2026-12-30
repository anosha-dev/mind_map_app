import 'dart:async';
import 'package:flutter/material.dart';
import '../models/project.dart';
import '../models/project_record.dart';
import '../services/canvas_sync.dart';
import '../services/project_repository.dart';
import '../utils/helpers.dart';
import 'canvas_tab.dart';
import 'home_tab.dart';
import 'projects_tab.dart';
import 'profile_tab.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int index = 0;
  Project? activeProject;
  final List<Project> projects = [];

  final canvasSync = CanvasSync();
  final repo = ProjectRepository();
  StreamSubscription<List<ProjectRecord>>? subscription;

  final Map<String, Project> _canvasProjects = {};
  final Map<String, ProjectRecord> _records = {};

  @override
  void initState() {
    super.initState();
    subscription = repo.watchProjects().listen((records) {
      if (!mounted) return;
      setState(() {
        _records
          ..clear()
          ..addAll({for (final r in records) r.id: r});
        projects
          ..clear()
          ..addAll(records.map(_projectFor));
        if (activeProject != null && !_records.containsKey(activeProject!.id)) {
          activeProject = null;
        }
      });
    }, onError: (_) {
      if (mounted) showMessage(context, 'Could not load your projects.');
    });
  }

  @override
  void dispose() {
    subscription?.cancel();
    canvasSync.dispose();
    super.dispose();
  }

  Project _projectFor(ProjectRecord record) {
    final project = _canvasProjects.putIfAbsent(
      record.id,
          () => Project(id: record.id, name: record.title, type: record.type),
    );
    project.name = record.title;
    project.updatedAt = record.updatedAt ?? DateTime.now();
    return project;
  }

  Future<void> openProject(Project project) async {
    final ok = await canvasSync.open(project);
    if (!mounted) return;
    if (!ok) {
      showMessage(context, 'Could not load the diagram. Check your internet.');
      return;
    }
    setState(() {
      activeProject = project;
      index = 1;
    });
  }

  void openRecordInCanvas(ProjectRecord record) {
    openProject(_projectFor(record));
  }

  Future<Project> _newProject(String name, String type) async {
    final record = ProjectRecord(
      title: name,
      description: 'Created from the canvas',
      type: type,
      status: ProjectStatus.active,
      priority: 1,
      isFavorite: false,
    );
    final id = await repo.create(record);
    return _canvasProjects.putIfAbsent(
      id,
          () => Project(id: id, name: name, type: type),
    );
  }

  String _shortNumber() =>
      '${DateTime.now().millisecondsSinceEpoch % 100000}';

  Future<void> createProject(String type) async {
    try {
      final project = await _newProject('$type ${_shortNumber()}', type);
      if (mounted) await openProject(project);
    } catch (e) {
      if (mounted) showMessage(context, '$e');
    }
  }

  Future<void> deleteProject(Project project) async {
    try {
      await repo.delete(project.id);
      if (mounted) showSuccess(context, 'Project deleted.');
    } catch (e) {
      if (mounted) showMessage(context, '$e');
    }
  }

  Future<void> duplicateProject(Project project) async {
    if (!await canvasSync.open(project)) {
      if (mounted) showMessage(context, 'Could not load the diagram.');
      return;
    }
    try {
      final copy = await _newProject('Copy ${_shortNumber()}', project.type);
      copy.items.addAll(project.items.map((e) => e.copy()));
      copy.connectors.addAll(project.connectors.map((e) => List<int>.from(e)));
      copy.strokes.addAll(project.strokes.map((e) => List<Offset>.from(e)));
      if (mounted) await openProject(copy);
    } catch (e) {
      if (mounted) showMessage(context, '$e');
    }
  }

  Future<void> renameProject(Project project) async {
    final controller = TextEditingController(text: project.name);
    final result = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Rename Project'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 50,
          decoration: const InputDecoration(labelText: 'Project name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    final old = _records[project.id];
    if (!mounted || old == null || result == null) return;
    if (result.length < 2) {
      showMessage(context, 'Name must have at least 2 characters.');
      return;
    }
    try {
      await repo.update(ProjectRecord(
        id: old.id,
        title: result,
        description: old.description,
        type: old.type,
        status: old.status,
        priority: old.priority,
        isFavorite: old.isFavorite,
      ));
    } catch (e) {
      if (mounted) showMessage(context, '$e');
    }
  }

  void showNotifications() {
    if (!appPreferences.notifications) {
      showMessage(context, 'Notifications are disabled in Settings.');
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(22),
          child: ListTile(
            leading: Icon(Icons.check_circle_outline),
            title: Text('Welcome to Mind Map & Diagram'),
            subtitle: Text('Your workspace is ready.'),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: index,
        children: [
          HomeTab(
            projects: projects,
            onCreate: createProject,
            onOpen: openProject,
            onDelete: deleteProject,
            onDuplicate: duplicateProject,
            onRename: renameProject,
            onViewAll: () => setState(() => index = 2),
            onProfile: () => setState(() => index = 3),
            onNotification: showNotifications,
          ),
          CanvasTab(project: activeProject, onCreate: createProject),
          ProjectsTab(onOpenInCanvas: openRecordInCanvas),
          const ProfileTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.psychology_outlined),
            selectedIcon: Icon(Icons.psychology),
            label: 'Mind Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder),
            label: 'Projects',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}