import 'package:flutter/material.dart';
import '../models/project.dart';
import '../models/project_record.dart';
import '../utils/helpers.dart';
import '../services/canvas_storage.dart';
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
  late final List<Project> projects;
  final _storage = CanvasStorage();
  bool _loading = true;

  // canvases opened from the Projects tab
  final Map<String, Project> _canvasProjects = {};

  @override
  void initState() {
    super.initState();
    projects = [
      Project(id: 'p1', name: 'Biology Mind Map', type: 'Mind Map'),
      Project(id: 'p2', name: 'Biology Mind Map', type: 'Diagram'),
      Project(id: 'p3', name: 'Biology Mind Map', type: 'Blank Canvas'),
    ];
    _restore();
  }

  Future<void> _restore() async {
    try {
      final stored = await _storage.load();
      if (stored == null) {
        for (final p in projects) {
          await _storage.save(p);
        }
      } else {
        projects
          ..clear()
          ..addAll(stored.where((e) => !e.fromRecord).map((e) => e.project));
        for (final e in stored.where((e) => e.fromRecord)) {
          _canvasProjects[e.project.id] = e.project;
        }
      }
    } catch (e) {
      debugPrint('Canvas load failed: $e');
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _persist(Project project) async {
    try {
      await _storage.save(
        project,
        fromRecord: _canvasProjects.containsKey(project.id),
      );
    } catch (e) {
      debugPrint('Canvas save failed: $e');
      if (mounted) showMessage(context, 'Project could not be saved.');
    }
  }

  void openProject(Project project) {
    setState(() {
      activeProject = project;
      index = 1;
    });
  }

  // opens a Firestore project in the canvas tab
  void openRecordInCanvas(ProjectRecord record) {
    final project = _canvasProjects.putIfAbsent(
      record.id,
          () => Project(id: record.id, name: record.title, type: record.type),
    );
    project.name = record.title;
    openProject(project);
  }

  void createProject(String type) {
    final project = Project(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: '$type ${projects.where((p) => p.type == type).length + 1}',
      type: type,
    );
    setState(() {
      projects.insert(0, project);
      activeProject = project;
      index = 1;
    });
    if (appPreferences.autoSave) _persist(project);
  }

  void deleteProject(Project project) {
    setState(() {
      projects.remove(project);
      if (activeProject == project) {
        activeProject = projects.isEmpty ? null : projects.first;
      }
    });
    _storage.remove(project.id);
    showSuccess(context, 'Project deleted.');
  }

  void duplicateProject(Project project) {
    final copy = Project(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: '${project.name} Copy',
      type: project.type,
    );
    for (final item in project.items) {
      copy.items.add(CanvasItem(
        id: item.id + 100000,
        type: item.type,
        text: item.text,
        position: item.position,
        color: item.color,
        fontSize: item.fontSize,
        bold: item.bold,
        shape: item.shape,
        imagePath: item.imagePath,
      ));
    }
    for (final pair in project.connectors) {
      copy.connectors.add([pair[0] + 100000, pair[1] + 100000]);
    }
    for (final stroke in project.strokes) {
      copy.strokes.add(List<Offset>.from(stroke));
    }
    setState(() => projects.insert(0, copy));
    _persist(copy);
    showSuccess(context, 'Project duplicated.');
  }

  Future<void> renameProject(Project project) async {
    final controller = TextEditingController(text: project.name);
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Rename Project'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 50,
          decoration: const InputDecoration(labelText: 'Project name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null || result.isEmpty) return;
    setState(() {
      project.name = result;
      project.touch();
    });
    _persist(project);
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Notifications',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
              ),
              SizedBox(height: 16),
              ListTile(
                leading: Icon(Icons.check_circle_outline),
                title: Text('Welcome to Mind Map & Diagram'),
                subtitle: Text('Your frontend workspace is ready.'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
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
          CanvasTab(project: activeProject, onCreate: createProject, onSave: _persist),
          ProjectsTab(onOpenInCanvas: openRecordInCanvas),
          const ProfileTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) {
          if (value == 1 && activeProject == null) {
            createProject('Mind Map');
            return;
          }
          setState(() => index = value);
        },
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