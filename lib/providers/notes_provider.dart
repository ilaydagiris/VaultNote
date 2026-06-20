import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/note.dart';
import '../services/notes_service.dart';

class NotesProvider extends ChangeNotifier {
  final NotesService _service = NotesService();

  // Silinenlerin saklanma süresi
  static const trashRetention = Duration(days: 30);

  List<Note> _all = [];
  String? _uid;
  bool _loading = false;
  StreamSubscription? _sub;

  // Aktif notlar
  List<Note> get notes => _all.where((n) => !n.deleted).toList();

  // Çöp kutusundaki notlar, en son silinen üstte olacak
  List<Note> get trashedNotes {
    final list = _all.where((n) => n.deleted).toList();
    list.sort((a, b) =>
        (b.deletedAt ?? b.createdAt).compareTo(a.deletedAt ?? a.createdAt));
    return list;
  }

  bool get loading => _loading;

  void load(String uid) {
    if (_uid == uid && _sub != null) return;
    _uid = uid;
    _loading = true;
    notifyListeners();

    _sub?.cancel();
    _sub = _service.streamNotes(uid).listen(
      (list) {
        _all = list;
        _loading = false;
        _purgeExpired();
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Firestore notes error: $e');
        _loading = false;
        notifyListeners();
      },
    );
  }

  // 30 günü geçen çöp notları kalıcı siler
  void _purgeExpired() {
    if (_uid == null) return;
    final cutoff = DateTime.now().subtract(trashRetention);
    for (final n in _all) {
      if (n.deleted && n.deletedAt != null && n.deletedAt!.isBefore(cutoff)) {
        _service.remove(_uid!, n.id);
      }
    }
  }

  // Silinene kaç gün kaldığını döndürür
  int daysLeft(Note note) {
    if (note.deletedAt == null) return trashRetention.inDays;
    final gone = DateTime.now().difference(note.deletedAt!);
    final left = trashRetention.inDays - gone.inDays;
    return left < 0 ? 0 : left;
  }

  Future<void> addNote(
      String title, List<NoteBlock> blocks, String category) async {
    if (_uid == null) return;
    await _service.addNote(_uid!, title, blocks, category);
  }

  Future<void> updateNote(Note note) async {
    if (_uid == null) return;
    await _service.updateNote(_uid!, note);
  }

  // çöp kutusu
  Future<void> softDelete(String id) async {
    if (_uid == null) return;
    await _service.softDelete(_uid!, id);
  }

  Future<void> restore(String id) async {
    if (_uid == null) return;
    await _service.restore(_uid!, id);
  }

  Future<void> deleteForever(String id) async {
    if (_uid == null) return;
    await _service.remove(_uid!, id);
  }

  Future<void> emptyTrash() async {
    if (_uid == null) return;
    for (final n in trashedNotes) {
      await _service.remove(_uid!, n.id);
    }
  }

  // kategori işlemleri
  Future<void> clearCategory(String category) async {
    if (_uid == null) return;
    final target = category.trim();
    for (final n in notes) {
      if (n.category.trim() == target) {
        await _service.setCategory(_uid!, n.id, '');
      }
    }
  }

  Future<void> deleteCategoryWithNotes(String category) async {
    if (_uid == null) return;
    final target = category.trim();
    for (final n in notes) {
      if (n.category.trim() == target) {
        await _service.softDelete(_uid!, n.id);
      }
    }
  }

  void clear() {
    _sub?.cancel();
    _sub = null;
    _all = [];
    _uid = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
