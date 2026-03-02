import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/event_model.dart';
import '../providers/event_provider.dart';
import 'add_birthday_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Birthdays'),
      ),
      body: Consumer<EventProvider>(
        builder: (context, provider, child) {
          final birthdays = provider.birthdays;
          if (birthdays.isEmpty) {
            return const Center(
              child: Text('No birthdays yet. Add your first one.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: birthdays.length,
            separatorBuilder: (_, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final event = birthdays[index];
              return _BirthdayCard(event: event);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const AddBirthdayScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }
}

class _BirthdayCard extends StatelessWidget {
  const _BirthdayCard({required this.event});

  final EventModel event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCritical = event.importance == ImportanceLevel.critical;
    final cardColor = isCritical
        ? theme.colorScheme.errorContainer
        : theme.colorScheme.surfaceContainerHighest;
    final foreground = isCritical
        ? theme.colorScheme.onErrorContainer
        : theme.colorScheme.onSurface;

    return Card(
      color: cardColor,
      child: ListTile(
        leading: event.imagePath == null
            ? CircleAvatar(
                child: Text(
                  event.name.isNotEmpty ? event.name[0].toUpperCase() : '?',
                ),
              )
            : CircleAvatar(
                backgroundImage: FileImage(File(event.imagePath!)),
              ),
        title: Text(
          event.name,
          style: theme.textTheme.titleMedium?.copyWith(color: foreground),
        ),
        subtitle: Text(
          event.daysRemaining == 0
              ? 'Today'
              : '${event.daysRemaining} day(s) remaining',
          style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: () =>
              context.read<EventProvider>().deleteBirthday(event.id),
        ),
      ),
    );
  }
}
