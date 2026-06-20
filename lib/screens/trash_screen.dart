import 'package:flutter/material.dart';
import 'package:flutkit/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../models/note.dart';
import '../providers/notes_provider.dart';
import '../theme.dart';
import '../widgets/note_card.dart';

class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final c = AppColors.of(context);
    final provider = context.watch<NotesProvider>();
    final trashed = provider.trashedNotes;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.trash),
        actions: [
          if (trashed.isNotEmpty)
            TextButton(
              onPressed: () => _confirmEmpty(context),
              child: Text(t.emptyTrash,
                  style: const TextStyle(color: Colors.red)),
            ),
        ],
      ),
      body: trashed.isEmpty
          ? Center(
              child: Text(t.trashEmpty,
                  style: TextStyle(color: c.inkSoft, fontSize: 15)),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 12, left: 4),
                  child: Text(t.trashHint,
                      style: TextStyle(color: c.inkSoft, fontSize: 13)),
                ),
                for (final n in trashed) _trashTile(context, c, t, provider, n),
              ],
            ),
    );
  }

  Widget _trashTile(BuildContext context, AppColors c, AppLocalizations t,
      NotesProvider provider, Note note) {
    final left = provider.daysLeft(note);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note.title.isEmpty ? note.previewText : note.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: c.ink,
                      fontWeight: FontWeight.w600,
                      fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text('${t.daysLeftPrefix} $left ${t.daysLeftSuffix}',
                    style: TextStyle(color: c.inkSoft, fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.restore, color: kPrimary),
            tooltip: t.restore,
            onPressed: () => provider.restore(note.id),
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever, color: Colors.red),
            tooltip: t.deleteForever,
            onPressed: () => _confirmForever(context, provider, note.id),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmForever(
      BuildContext context, NotesProvider provider, String id) async {
    final t = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(t.deleteForeverTitle),
        content: Text(t.deleteForeverBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(t.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Colors.red, minimumSize: const Size(88, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t.deleteForever),
          ),
        ],
      ),
    );
    if (ok == true) await provider.deleteForever(id);
  }

  Future<void> _confirmEmpty(BuildContext context) async {
    final t = AppLocalizations.of(context)!;
    final provider = context.read<NotesProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(t.emptyTrash),
        content: Text(t.emptyTrashBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(t.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Colors.red, minimumSize: const Size(88, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t.emptyTrash),
          ),
        ],
      ),
    );
    if (ok == true) await provider.emptyTrash();
  }
}
