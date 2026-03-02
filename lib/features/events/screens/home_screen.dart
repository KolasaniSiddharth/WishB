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
      appBar: AppBar(title: const Text('Birthdays')),
      body: Stack(
        children: const [
          _BirthdaysContent(),
          _LoadingOverlay(),
          _ErrorBanner(),
        ],
      ),
      floatingActionButton: Tooltip(
        message: 'Add birthday',
        child: Semantics(
          label: 'Add birthday',
          button: true,
          child: FloatingActionButton.extended(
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
        ),
      ),
    );
  }
}

class _BirthdaysContent extends StatelessWidget {
  const _BirthdaysContent();

  @override
  Widget build(BuildContext context) {
    return Selector<EventProvider, List<EventModel>>(
      selector: (_, provider) => provider.birthdays,
      builder: (context, birthdays, _) {
        if (birthdays.isEmpty) {
          return const _EmptyBirthdaysState();
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          itemCount: birthdays.length,
          separatorBuilder: (_, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final event = birthdays[index];
            return _BirthdayCard(event: event);
          },
        );
      },
    );
  }
}

class _LoadingOverlay extends StatelessWidget {
  const _LoadingOverlay();

  @override
  Widget build(BuildContext context) {
    return Selector<EventProvider, bool>(
      selector: (_, provider) => provider.isLoading,
      builder: (context, isLoading, _) {
        return IgnorePointer(
          ignoring: !isLoading,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: isLoading
                ? Container(
                    color: Colors.black.withValues(alpha: 0.08),
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(),
                  )
                : const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}

class _EmptyBirthdaysState extends StatelessWidget {
  const _EmptyBirthdaysState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Semantics(
          label: 'No birthdays available. Add your first birthday reminder.',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cake_outlined,
                size: 72,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 14),
              Text(
                'No birthdays yet',
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'Add your first reminder and WishB will keep track of it.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner();

  @override
  Widget build(BuildContext context) {
    return Selector<EventProvider, String?>(
      selector: (_, provider) => provider.errorMessage,
      builder: (context, errorMessage, _) {
        return IgnorePointer(
          ignoring: errorMessage == null,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: errorMessage == null
                ? const SizedBox.shrink()
                : Align(
                    alignment: Alignment.topCenter,
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                        child: Material(
                          borderRadius: BorderRadius.circular(12),
                          color: Theme.of(context).colorScheme.errorContainer,
                          child: ListTile(
                            dense: true,
                            leading: Icon(
                              Icons.error_outline,
                              color: Theme.of(
                                context,
                              ).colorScheme.onErrorContainer,
                            ),
                            title: Text(
                              errorMessage,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onErrorContainer,
                                  ),
                            ),
                            trailing: IconButton(
                              tooltip: 'Dismiss error',
                              icon: Icon(
                                Icons.close,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onErrorContainer,
                              ),
                              onPressed: () {
                                context.read<EventProvider>().clearError();
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        );
      },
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
    final daysRemaining = event.daysRemaining;
    final cardColor = isCritical
        ? theme.colorScheme.errorContainer
        : theme.colorScheme.surfaceContainerHighest;
    final foreground = isCritical
        ? theme.colorScheme.onErrorContainer
        : theme.colorScheme.onSurface;

    return Semantics(
      label:
          '${event.name}, ${daysRemaining == 0 ? "birthday today" : "$daysRemaining days remaining"}',
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.98, end: 1),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        builder: (context, scale, child) {
          return Transform.scale(scale: scale, child: child);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          child: Card(
            color: cardColor,
            elevation: 2,
            shadowColor: theme.colorScheme.shadow.withValues(alpha: 0.08),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 6,
              ),
              leading: event.imagePath == null
                  ? CircleAvatar(
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Text(
                        event.name.isNotEmpty
                            ? event.name[0].toUpperCase()
                            : '?',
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
                daysRemaining == 0
                    ? 'Today'
                    : '$daysRemaining day(s) remaining',
                style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
              ),
              trailing: IconButton(
                tooltip: 'Delete ${event.name}',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  try {
                    await context.read<EventProvider>().deleteBirthday(
                      event.id,
                    );
                  } catch (error) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(error.toString())));
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
