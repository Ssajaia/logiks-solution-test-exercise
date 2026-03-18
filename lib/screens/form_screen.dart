import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/api_object.dart';
import '../providers/objects_provider.dart';

class FormScreen extends ConsumerStatefulWidget {
  const FormScreen({super.key, this.existing});

  final ApiObject? existing;

  @override
  ConsumerState<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends ConsumerState<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  final List<_DataEntry> _entries = [];
  bool _loading = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
    if (widget.existing?.data != null) {
      _entries.addAll(
        widget.existing!.data!.entries.map(
          (e) => _DataEntry(
            key: TextEditingController(text: e.key),
            value: TextEditingController(text: e.value?.toString() ?? ''),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    for (final e in _entries) {
      e.key.dispose();
      e.value.dispose();
    }
    super.dispose();
  }

  Map<String, dynamic>? _buildData() {
    final filled = _entries.where((e) => e.key.text.trim().isNotEmpty);
    if (filled.isEmpty) return null;
    return {for (final e in filled) e.key.text.trim(): e.value.text.trim()};
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final name = _nameCtrl.text.trim();
      final data = _buildData();

      if (_isEdit) {
        await ref
            .read(objectsProvider.notifier)
            .updateObject(widget.existing!.id, name, data);
      } else {
        await ref.read(objectsProvider.notifier).create(name, data);
      }

      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Object' : 'New Object'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Text(
                  'Data Fields',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => setState(() => _entries.add(_DataEntry(
                        key: TextEditingController(),
                        value: TextEditingController(),
                      ))),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Field'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_entries.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'No data fields. Tap "Add Field" to add one.',
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.outline),
                ),
              ),
            ..._entries.asMap().entries.map((entry) {
              final i = entry.key;
              final e = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: e.key,
                        decoration: const InputDecoration(
                          labelText: 'Key',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: e.value,
                        decoration: const InputDecoration(
                          labelText: 'Value',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close,
                          color: Theme.of(context).colorScheme.error),
                      onPressed: () => setState(() => _entries.removeAt(i)),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isEdit ? 'Save Changes' : 'Create Object'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DataEntry {
  final TextEditingController key;
  final TextEditingController value;

  _DataEntry({required this.key, required this.value});
}
