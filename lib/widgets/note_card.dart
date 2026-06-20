import 'dart:io';

import 'package:flutter/material.dart';

import '../models/note.dart';
import '../theme.dart';
import '../utils/media_store.dart';

String formatNoteDate(DateTime d) {
  final local = d.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(local.day)}.${two(local.month)}.${local.year}';
}

class NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool selectionMode;
  final bool selected;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    this.onLongPress,
    this.selectionMode = false,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final image = note.firstImagePath;
    final preview = note.previewText;
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Stack(
        children: [
          Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(minHeight: 150),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(20),
          border: selected ? Border.all(color: kPrimary, width: 2) : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (image != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(MediaStore.resolve(image)),
                  width: double.infinity,
                  height: 150,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (note.category.trim().isNotEmpty) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: c.primarySoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  note.category,
                  style: const TextStyle(
                    color: kPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            Text(
              note.title,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: c.ink,
              ),
            ),
            if (preview.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                preview,
                maxLines: 12,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: c.inkSoft, fontSize: 15, height: 1.4),
              ),
            ],
            if (note.hasFiles || note.hasAudio || note.hasChecklist) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  if (note.hasChecklist)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Icon(Icons.check_box_outlined,
                          size: 16, color: c.inkSoft),
                    ),
                  if (note.hasFiles)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child:
                          Icon(Icons.attach_file, size: 16, color: c.inkSoft),
                    ),
                  if (note.hasAudio)
                    Icon(Icons.mic, size: 16, color: c.inkSoft),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.schedule, size: 13, color: c.inkSoft),
                const SizedBox(width: 4),
                Text(formatNoteDate(note.createdAt),
                    style: TextStyle(color: c.inkSoft, fontSize: 12)),
              ],
            ),
          ],
        ),
          ),
          if (selectionMode)
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? kPrimary : c.surface,
                  border: Border.all(
                      color: selected ? kPrimary : c.border, width: 2),
                ),
                child: selected
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}

// İki sütunlu not gösterimi
class NotesGrid extends StatelessWidget {
  final List<Note> notes;
  final void Function(Note) onTap;
  final void Function(Note)? onLongPress;
  final bool selectionMode;
  final Set<String> selectedIds;

  const NotesGrid({
    super.key,
    required this.notes,
    required this.onTap,
    this.onLongPress,
    this.selectionMode = false,
    this.selectedIds = const {},
  });

  @override
  Widget build(BuildContext context) {
    final left = <Note>[];
    final right = <Note>[];
    for (var i = 0; i < notes.length; i++) {
      (i.isEven ? left : right).add(notes[i]);
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              children: left
                  .map((n) => NoteCard(
                        note: n,
                        onTap: () => onTap(n),
                        onLongPress:
                            onLongPress == null ? null : () => onLongPress!(n),
                        selectionMode: selectionMode,
                        selected: selectedIds.contains(n.id),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              children: right
                  .map((n) => NoteCard(
                        note: n,
                        onTap: () => onTap(n),
                        onLongPress:
                            onLongPress == null ? null : () => onLongPress!(n),
                        selectionMode: selectionMode,
                        selected: selectedIds.contains(n.id),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
