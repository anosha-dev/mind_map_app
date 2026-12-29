import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/project_record.dart';
import '../services/project_repository.dart';
import '../utils/helpers.dart';
import '../utils/validators.dart';

class ProjectFormScreen extends StatefulWidget {
  /// null  -> Create mode,  not null -> Edit mode (fields pre-filled)
  final ProjectRecord? existing;
  const ProjectFormScreen({super.key, this.existing});

  @override
  State<ProjectFormScreen> createState() => _ProjectFormScreenState();
}

class _ProjectFormScreenState extends State<ProjectFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = ProjectRepository();

  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _priority;
  String? _type;
  late ProjectStatus _status;
  late bool _favorite;

  bool _saving = false;
  String? _serverTitleError; // set when a duplicate title is found

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    _description = TextEditingController(text: e?.description ?? '');
    _priority = TextEditingController(text: e == null ? '' : '${e.priority}');
    _type = e?.type;
    _status = e?.status ?? ProjectStatus.active;
    _favorite = e?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _priority.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _serverTitleError = null);
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    final record = ProjectRecord(
      id: widget.existing?.id ?? '',
      title: _title.text,
      description: _description.text,
      type: _type!,
      status: _status,
      priority: int.parse(_priority.text.trim()),
      isFavorite: _favorite,
    );

    try {
      if (_isEdit) {
        await _repo.update(record);
      } else {
        await _repo.create(record);
      }
      if (!mounted) return;
      showSuccess(context, _isEdit ? 'Project updated.' : 'Project added.');
      Navigator.pop(context);
    } on DuplicateTitleException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _serverTitleError = e.message;
      });
      _formKey.currentState!.validate(); // shows the message under the field
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Project' : 'New Project')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              TextFormField(
                controller: _title,
                enabled: !_saving,
                textInputAction: TextInputAction.next,
                maxLength: 50,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  prefixIcon: Icon(Icons.title),
                ),
                onChanged: (_) {
                  if (_serverTitleError != null) {
                    setState(() => _serverTitleError = null);
                  }
                },
                validator: (v) => Validators.title(v) ?? _serverTitleError,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _description,
                enabled: !_saving,
                maxLength: 200,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes),
                ),
                validator: Validators.description,
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _type,
                decoration: const InputDecoration(
                  labelText: 'Type',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: ProjectRecord.types
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: _saving ? null : (v) => setState(() => _type = v),
                validator: (v) => Validators.requiredChoice(v, 'type'),
              ),
              const SizedBox(height: 18),
              const Text('Status', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              SegmentedButton<ProjectStatus>(
                segments: ProjectStatus.values
                    .map((s) => ButtonSegment(value: s, label: Text(s.label)))
                    .toList(),
                selected: {_status},
                onSelectionChanged: _saving
                    ? null
                    : (s) => setState(() => _status = s.first),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _priority,
                enabled: !_saving,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(2),
                ],
                decoration: const InputDecoration(
                  labelText: 'Priority (1 - 5)',
                  prefixIcon: Icon(Icons.flag_outlined),
                ),
                validator: Validators.priority,
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Mark as favorite'),
                value: _favorite,
                onChanged: _saving ? null : (v) => setState(() => _favorite = v),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 50,
                child: FilledButton(
                  onPressed: _saving ? null : _save, // disabled while saving
                  child: _saving
                      ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: Colors.white),
                  )
                      : Text(_isEdit ? 'Update Project' : 'Save Project',
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}