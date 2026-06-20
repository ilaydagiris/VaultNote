import 'package:flutter/material.dart';
import 'package:flutkit/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../providers/notes_provider.dart';
import '../theme.dart';
import '../widgets/note_card.dart';
import 'note_edit_screen.dart';

class CategoryNotesScreen extends StatelessWidget {
  final String category;

  const CategoryNotesScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final c = AppColors.of(context);
    final notesProvider = context.watch<NotesProvider>();
    final target = category.trim();
    final notes = notesProvider.notes
        .where((n) => n.category.trim() == target)
        .toList();
    final title = target.isEmpty ? t.uncategorized : category;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: notes.isEmpty
          ? Center(
              child: Text(t.noNotes,
                  style: TextStyle(color: c.inkSoft, fontSize: 15)),
            )
          : Padding(
              padding: const EdgeInsets.only(top: 8),
              child: NotesGrid(
                notes: notes,
                onTap: (n) => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => NoteEditScreen(note: n)),
                ),
                onLongPress: (n) => _confirmDelete(context, n.id),
              ),
            ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, String id) async {
    final t = AppLocalizations.of(context)!;
    final provider = context.read<NotesProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(t.moveToTrashTitle),
        content: Text(t.moveToTrashBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(t.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Colors.red, minimumSize: const Size(88, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t.delete),
          ),
        ],
      ),
    );
    if (ok == true) await provider.softDelete(id);
  }
}
