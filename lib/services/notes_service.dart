import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/note.dart';

// Notları Cloud Firestore'da kullanıcı bazında saklar:

class NotesService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('notes');

  // Değişiklikler otomatik yansır, offline çalışır
  Stream<List<Note>> streamNotes(String uid) {
    return _col(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(_fromDoc).toList());
  }

  Note _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final data = d.data();
    return Note(
      id: d.id,
      title: (data['title'] as String?) ?? '',
      category: (data['category'] as String?) ?? '',
      blocks: _decodeBlocks(data['blocks']),
      createdAt: _toDate(data['createdAt']),
      deleted: (data['deleted'] as bool?) ?? false,
      deletedAt: _toDateOrNull(data['deletedAt']),
    );
  }

  List<NoteBlock> _decodeBlocks(dynamic raw) {
    try {
      final list = raw is String ? jsonDecode(raw) : raw;
      if (list is List &&
          list.every((e) =>
              e is Map && e['type'] != null && e['value'] != null)) {
        final blocks = list
            .map((e) => NoteBlock.fromJson((e as Map).cast<String, dynamic>()))
            .toList();
        if (blocks.isNotEmpty) return blocks;
      }
    } catch (_) {}
    return [const NoteBlock.text('')];
  }

  DateTime _toDate(dynamic v) {
    if (v is Timestamp) return v.toDate();
    if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
    return DateTime.now();
  }

  DateTime? _toDateOrNull(dynamic v) {
    if (v == null) return null;
    if (v is Timestamp) return v.toDate();
    if (v is String) return DateTime.tryParse(v);
    return null;
  }

  String _encode(List<NoteBlock> blocks) =>
      jsonEncode(blocks.map((b) => b.toJson()).toList());

  Future<void> addNote(
      String uid, String title, List<NoteBlock> blocks, String category) async {
    await _col(uid).add({
      'title': title,
      'category': category,
      'blocks': _encode(blocks),
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'deleted': false,
    });
  }

  Future<void> updateNote(String uid, Note note) async {
    await _col(uid).doc(note.id).set({
      'title': note.title,
      'category': note.category,
      'blocks': _encode(note.blocks),
      'createdAt': note.createdAt.toUtc().toIso8601String(),
      'deleted': note.deleted,
      'deletedAt': note.deletedAt?.toUtc().toIso8601String(),
    });
  }

  // Çöp kutusuna taşı (soft delete).
  Future<void> softDelete(String uid, String id) async {
    await _col(uid).doc(id).update({
      'deleted': true,
      'deletedAt': DateTime.now().toUtc().toIso8601String(),
    });
  }

  // Çöp kutusundan geri al.
  Future<void> restore(String uid, String id) async {
    await _col(uid).doc(id).update({
      'deleted': false,
      'deletedAt': null,
    });
  }

  // Bir notun kategorisini değiştirir (kategori silerken kullanılır).
  Future<void> setCategory(String uid, String id, String category) async {
    await _col(uid).doc(id).update({'category': category});
  }

  // Kalıcı sil.
  Future<void> remove(String uid, String id) async {
    await _col(uid).doc(id).delete();
  }
}
