// Bir notun parçası: metin, checkbox, görsel, dosya ya da ses.
class NoteBlock {
  final String type; // 'text' | 'checkbox' | 'image' | 'file' | 'audio'
  final String value; // metin ya da dosya/görsel/ses yolu

  // Metin öznitelikleri
  final bool bold;
  final bool italic;
  final double fontSize;
  final String highlight; // 'none' | 'yellow' | 'green' | 'pink' | 'blue'

  // Checkbox
  final bool checked;

  // Görsel
  final double imageScale;

  // Dosya
  final String fileName;

  const NoteBlock.text(
    this.value, {
    this.bold = false,
    this.italic = false,
    this.fontSize = 16,
    this.highlight = 'none',
  })  : type = 'text',
        checked = false,
        imageScale = 0.72,
        fileName = '';

  const NoteBlock.checkbox(this.value, {this.checked = false})
      : type = 'checkbox',
        bold = false,
        italic = false,
        fontSize = 16,
        highlight = 'none',
        imageScale = 0.72,
        fileName = '';

  const NoteBlock.image(this.value, {this.imageScale = 0.72})
      : type = 'image',
        bold = false,
        italic = false,
        fontSize = 16,
        highlight = 'none',
        checked = false,
        fileName = '';

  const NoteBlock.file(this.value, {this.fileName = ''})
      : type = 'file',
        bold = false,
        italic = false,
        fontSize = 16,
        highlight = 'none',
        checked = false,
        imageScale = 0.72;

  const NoteBlock.audio(this.value)
      : type = 'audio',
        bold = false,
        italic = false,
        fontSize = 16,
        highlight = 'none',
        checked = false,
        imageScale = 0.72,
        fileName = '';

  bool get isText => type == 'text';
  bool get isCheckbox => type == 'checkbox';
  bool get isImage => type == 'image';
  bool get isFile => type == 'file';
  bool get isAudio => type == 'audio';

  Map<String, dynamic> toJson() {
    switch (type) {
      case 'checkbox':
        return {'type': 'checkbox', 'value': value, 'checked': checked};
      case 'image':
        return {'type': 'image', 'value': value, 'imageScale': imageScale};
      case 'file':
        return {'type': 'file', 'value': value, 'fileName': fileName};
      case 'audio':
        return {'type': 'audio', 'value': value};
      default:
        return {
          'type': 'text',
          'value': value,
          'bold': bold,
          'italic': italic,
          'fontSize': fontSize,
          'highlight': highlight,
        };
    }
  }

  factory NoteBlock.fromJson(Map<String, dynamic> j) {
    final type = j['type'] as String;
    if (type == 'checkbox') {
      return NoteBlock.checkbox(
        j['value'] as String,
        checked: (j['checked'] as bool?) ?? false,
      );
    }
    if (type == 'image') {
      double scale;
      if (j['imageScale'] != null) {
        scale = (j['imageScale'] as num).toDouble();
      } else {
        final old = j['imageSize'] as String?;
        scale = old == 'small'
            ? 0.45
            : old == 'full'
                ? 1.0
                : 0.72;
      }
      return NoteBlock.image(j['value'] as String, imageScale: scale);
    }
    if (type == 'file') {
      return NoteBlock.file(j['value'] as String,
          fileName: (j['fileName'] as String?) ?? 'Dosya');
    }
    if (type == 'audio') {
      return NoteBlock.audio(j['value'] as String);
    }
    
    var bold = (j['bold'] as bool?) ?? false;
    var fontSize = (j['fontSize'] as num?)?.toDouble() ?? 16;
    var highlight = (j['highlight'] as String?) ?? 'none';
    final oldStyle = j['style'] as String?;
    if (oldStyle == 'heading') {
      bold = true;
      fontSize = 22;
    } else if (oldStyle == 'highlight') {
      highlight = 'yellow';
    }
    return NoteBlock.text(
      j['value'] as String,
      bold: bold,
      italic: (j['italic'] as bool?) ?? false,
      fontSize: fontSize,
      highlight: highlight,
    );
  }
}

class Note {
  final String id;
  final String title;
  final String category;
  final List<NoteBlock> blocks;
  final DateTime createdAt;
  final bool deleted;
  final DateTime? deletedAt;

  Note({
    required this.id,
    required this.title,
    this.category = '',
    required this.blocks,
    required this.createdAt,
    this.deleted = false,
    this.deletedAt,
  });

  Note copyWith({String? title, String? category, List<NoteBlock>? blocks}) =>
      Note(
        id: id,
        title: title ?? this.title,
        category: category ?? this.category,
        blocks: blocks ?? this.blocks,
        createdAt: createdAt,
        deleted: deleted,
        deletedAt: deletedAt,
      );

  
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return title.toLowerCase().contains(q) ||
        category.toLowerCase().contains(q) ||
        previewText.toLowerCase().contains(q);
  }

  String get previewText => blocks
      .where((b) => b.isText || b.isCheckbox)
      .map((b) => b.value.trim())
      .where((s) => s.isNotEmpty)
      .join('  ');

  String? get firstImagePath {
    for (final b in blocks) {
      if (b.isImage) return b.value;
    }
    return null;
  }

  bool get hasFiles => blocks.any((b) => b.isFile);
  bool get hasAudio => blocks.any((b) => b.isAudio);
  bool get hasChecklist => blocks.any((b) => b.isCheckbox);
}
