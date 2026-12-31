import 'package:material_ui/material_ui.dart';

import '../providers/app_state.dart';
import '../widgets/responsive_page_body.dart';

class RoutinesScreen extends StatefulWidget {
  const RoutinesScreen({super.key, required this.state});

  final AppState state;

  @override
  State<RoutinesScreen> createState() => _RoutinesScreenState();
}

class _RoutinesScreenState extends State<RoutinesScreen> {
  String _selectedCategory = 'All';
  static const _categories = ['All', 'Sensory', 'Speech', 'Health', 'Evening'];

  @override
  Widget build(BuildContext context) {
    final routines = widget.state.routines
        .where(
          (item) =>
              _selectedCategory == 'All' || item.category == _selectedCategory,
        )
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Daily Routines')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddRoutineDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Routine'),
      ),
      body: ResponsivePageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in _categories)
                  ChoiceChip(
                    label: Text(category),
                    selected: _selectedCategory == category,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = category),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: routines.isEmpty
                  ? const Center(
                      child: Text('No routines in this category yet.'),
                    )
                  : ListView.separated(
                      itemCount: routines.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = routines[index];
                        return Card(
                          child: CheckboxListTile(
                            value: item.isCompleted,
                            onChanged: (_) =>
                                widget.state.toggleRoutine(item.id),
                            title: Text(
                              item.title,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                decoration: item.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            subtitle: Text(
                              item.notes.isEmpty
                                  ? '${item.timeLabel} • ${item.category}'
                                  : '${item.timeLabel} • ${item.category}\n${item.notes}',
                            ),
                            isThreeLine: item.notes.isNotEmpty,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddRoutineDialog(BuildContext context) async {
    final titleController = TextEditingController();
    final timeController = TextEditingController(text: '04:00 PM');
    final notesController = TextEditingController();
    String category = 'Sensory';

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New Daily Routine'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Routine title'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: timeController,
                  decoration: const InputDecoration(labelText: 'Time'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: const [
                    DropdownMenuItem(value: 'Sensory', child: Text('Sensory')),
                    DropdownMenuItem(value: 'Speech', child: Text('Speech')),
                    DropdownMenuItem(value: 'Health', child: Text('Health')),
                    DropdownMenuItem(value: 'Evening', child: Text('Evening')),
                  ],
                  onChanged: (value) {
                    if (value != null) setDialogState(() => category = value);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (titleController.text.trim().isEmpty) return;
                Navigator.pop(context, true);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      widget.state.addRoutine(
        title: titleController.text,
        timeLabel: timeController.text,
        category: category,
        notes: notesController.text,
      );
    }

    titleController.dispose();
    timeController.dispose();
    notesController.dispose();
  }
}
