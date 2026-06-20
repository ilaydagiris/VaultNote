import 'package:flutter/material.dart';
import 'package:flutkit/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../main.dart' show LanguageButton;
import '../models/note.dart';
import '../providers/auth_provider.dart';
import '../providers/notes_provider.dart';
import '../theme.dart';
import '../widgets/note_card.dart';
import 'category_notes_screen.dart';
import 'note_edit_screen.dart';
import 'settings_screen.dart';
import 'trash_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  bool _selectionMode = false;
  final Set<String> _selected = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().uid;
      if (uid != null) {
        context.read<NotesProvider>().load(uid);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openNote(Note? note) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NoteEditScreen(note: note)),
    );
  }

  void _openCategory(String category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryNotesScreen(category: category),
      ),
    );
  }

  void _enterSelection(Note note) {
    setState(() {
      _selectionMode = true;
      _selected
        ..clear()
        ..add(note.id);
    });
  }

  void _toggleSelect(Note note) {
    setState(() {
      if (_selected.contains(note.id)) {
        _selected.remove(note.id);
      } else {
        _selected.add(note.id);
      }
      if (_selected.isEmpty) _selectionMode = false;
    });
  }

  void _exitSelection() {
    setState(() {
      _selectionMode = false;
      _selected.clear();
    });
  }

  void _selectAll(List<Note> visible) {
    setState(() {
      if (_selected.length == visible.length) {
        _selected.clear();
        _selectionMode = false;
      } else {
        _selected
          ..clear()
          ..addAll(visible.map((n) => n.id));
      }
    });
  }

  Future<void> _deleteSelected() async {
    final t = AppLocalizations.of(context)!;
    final provider = context.read<NotesProvider>();
    final ids = _selected.toList();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(t.deleteSelectedTitle),
        content: Text(t.deleteSelectedBody),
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
    if (ok == true) {
      for (final id in ids) {
        await provider.softDelete(id);
      }
      _exitSelection();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final notesProvider = context.watch<NotesProvider>();
    final allNotes = notesProvider.notes;
    final visibleNotes = _query.trim().isEmpty
        ? allNotes
        : allNotes.where((n) => n.matches(_query)).toList();

    return Scaffold(
      appBar: _selectionMode
          ? AppBar(
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: _exitSelection,
              ),
              title: Text('${_selected.length} ${t.selectedSuffix}'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.select_all),
                  tooltip: t.selectAll,
                  onPressed: () => _selectAll(visibleNotes),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: t.delete,
                  onPressed: _selected.isEmpty ? null : _deleteSelected,
                ),
              ],
            )
          : AppBar(
              title: Text(_tab == 0 ? t.myNotes : t.categoriesTab),
              actions: [
                const LanguageButton(),
                PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'settings') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const SettingsScreen()),
                      );
                    } else if (v == 'trash') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const TrashScreen()),
                      );
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'settings',
                      child: Row(children: [
                        const Icon(Icons.settings_outlined, size: 20),
                        const SizedBox(width: 12),
                        Text(t.settings),
                      ]),
                    ),
                    PopupMenuItem(
                      value: 'trash',
                      child: Row(children: [
                        const Icon(Icons.delete_outline, size: 20),
                        const SizedBox(width: 12),
                        Text(t.trash),
                      ]),
                    ),
                  ],
                ),
              ],
            ),
      body: IndexedStack(
        index: _tab,
        children: [
          _notesTab(t, notesProvider, visibleNotes),
          _categoriesTab(t, notesProvider, allNotes),
        ],
      ),
      bottomNavigationBar: _selectionMode
          ? null
          : Container(
              decoration: BoxDecoration(
                color: AppColors.of(context).surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(26)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(26)),
                child: NavigationBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  selectedIndex: _tab,
                  onDestinationSelected: (i) => setState(() => _tab = i),
                  destinations: [
                    NavigationDestination(
                      icon: const Icon(Icons.sticky_note_2_outlined),
                      selectedIcon: const Icon(Icons.sticky_note_2),
                      label: t.notesTab,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.folder_outlined),
                      selectedIcon: const Icon(Icons.folder),
                      label: t.categoriesTab,
                    ),
                  ],
                ),
              ),
            ),
      floatingActionButton: (_tab == 0 && !_selectionMode)
          ? FloatingActionButton(
              onPressed: () => _openNote(null),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _notesTab(
      AppLocalizations t, NotesProvider notesProvider, List<Note> notes) {
    final c = AppColors.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: t.searchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              isDense: true,
            ),
          ),
        ),
        Expanded(
          child: notesProvider.loading
              ? const Center(child: CircularProgressIndicator())
              : notes.isEmpty
                  ? Center(
                      child: Text(
                        _query.trim().isNotEmpty
                            ? t.noSearchResults
                            : t.noNotes,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: c.inkSoft, fontSize: 15),
                      ),
                    )
                  : NotesGrid(
                      notes: notes,
                      onTap: _selectionMode
                          ? _toggleSelect
                          : (n) => _openNote(n),
                      onLongPress: _selectionMode ? null : _enterSelection,
                      selectionMode: _selectionMode,
                      selectedIds: _selected,
                    ),
        ),
      ],
    );
  }

  Widget _categoriesTab(
      AppLocalizations t, NotesProvider notesProvider, List<Note> allNotes) {
    final c = AppColors.of(context);
    final Map<String, int> counts = {};
    int uncategorized = 0;
    for (final n in allNotes) {
      final cat = n.category.trim();
      if (cat.isEmpty) {
        uncategorized++;
      } else {
        counts[cat] = (counts[cat] ?? 0) + 1;
      }
    }
    final cats = counts.keys.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    if (notesProvider.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (cats.isEmpty && uncategorized == 0) {
      return Center(
        child: Text(t.noCategories,
            style: TextStyle(color: c.inkSoft, fontSize: 15)),
      );
    }

    final tiles = <Widget>[
      for (final cat in cats)
        _categoryTile(c, cat, counts[cat]!, () => _openCategory(cat),
            onLongPress: () => _categoryActions(cat)),
      if (uncategorized > 0)
        _categoryTile(c, t.uncategorized, uncategorized, () => _openCategory(''),
            icon: Icons.folder_off_outlined),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      children: tiles,
    );
  }

  Widget _categoryTile(AppColors c, String title, int count, VoidCallback onTap,
      {IconData icon = Icons.folder_outlined, VoidCallback? onLongPress}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: ListTile(
        leading: Icon(icon, color: kPrimary),
        title: Text(title,
            style: TextStyle(color: c.ink, fontWeight: FontWeight.w600)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$count', style: TextStyle(color: c.inkSoft, fontSize: 14)),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right, color: c.inkSoft),
          ],
        ),
        onTap: onTap,
        onLongPress: onLongPress,
      ),
    );
  }

  Future<void> _categoryActions(String category) async {
    final t = AppLocalizations.of(context)!;
    final provider = context.read<NotesProvider>();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('${t.deleteCategoryTitle} "$category"'),
        content: Text(t.deleteCategoryBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: Text(t.cancel)),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              provider.clearCategory(category);
            },
            child: Text(t.deleteCategoryKeepNotes),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Colors.red, minimumSize: const Size(88, 44)),
            onPressed: () {
              Navigator.pop(ctx);
              provider.deleteCategoryWithNotes(category);
            },
            child: Text(t.deleteCategoryWithNotes),
          ),
        ],
      ),
    );
  }
}
