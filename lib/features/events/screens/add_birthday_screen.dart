import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/event_model.dart';
import '../providers/event_provider.dart';

class AddBirthdayScreen extends StatefulWidget {
  const AddBirthdayScreen({super.key});

  @override
  State<AddBirthdayScreen> createState() => _AddBirthdayScreenState();
}

class _AddBirthdayScreenState extends State<AddBirthdayScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _uuid = const Uuid();
  final _picker = ImagePicker();
  DateTime? _selectedDate;
  ImportanceLevel _selectedImportance = ImportanceLevel.medium;
  String? _selectedImagePath;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Add Birthday')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            children: [
              Text(
                'Create Birthday Reminder',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                'Add a name, date, and optional image.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Name',
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerLowest,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Tooltip(
                message: 'Pick birthday date',
                child: Semantics(
                  label: 'Select birthday date',
                  button: true,
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_outlined),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    label: Text(
                      _selectedDate == null
                          ? 'Select Birthday Date'
                          : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<ImportanceLevel>(
                initialValue: _selectedImportance,
                decoration: InputDecoration(
                  labelText: 'Importance',
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerLowest,
                  prefixIcon: const Icon(Icons.flag_outlined),
                ),
                items: ImportanceLevel.values
                    .map(
                      (level) => DropdownMenuItem<ImportanceLevel>(
                        value: level,
                        child: Text(level.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedImportance = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              Tooltip(
                message: 'Pick profile image',
                child: Semantics(
                  label: 'Pick optional birthday image',
                  button: true,
                  child: OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.image_outlined),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    label: Text(
                      _selectedImagePath == null
                          ? 'Pick Optional Image'
                          : 'Image selected',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Tooltip(
                message: 'Save birthday reminder',
                child: Semantics(
                  label: 'Save birthday reminder',
                  button: true,
                  child: FilledButton(
                    onPressed: _saveBirthday,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: const Text('Save Birthday'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year + 20),
    );
    if (selected != null) {
      setState(() => _selectedDate = selected);
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _selectedImagePath = pickedFile.path);
    }
  }

  Future<void> _saveBirthday() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select birthday date.')),
      );
      return;
    }

    final event = EventModel(
      id: _uuid.v4(),
      name: _nameController.text.trim(),
      date: _selectedDate!,
      importance: _selectedImportance,
      imagePath: _selectedImagePath,
    );

    try {
      await context.read<EventProvider>().addBirthday(event);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}
