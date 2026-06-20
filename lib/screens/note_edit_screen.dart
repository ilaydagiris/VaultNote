import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutkit/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';

import '../models/note.dart';
import '../providers/notes_provider.dart';
import '../services/ai_service.dart';
import '../utils/media_store.dart';
import '../theme.dart';

const Map<String, Color> kHighlightColors = {
  'yellow': Color(0xFFFFF59D),
  'green': Color(0xFFB9F6CA),
  'pink': Color(0xFFF8BBD0),
  'blue': Color(0xFFB3E5FC),
};

const double _minFont = 12;
const double _maxFont = 34;
const double _minScale = 0.25;

class _Block {
  final String type;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  String? path;

  bool bold;
  bool italic;
  double fontSize;
  String highlight;
  double imageScale;
  String fileName;
  bool checked = false;

  _Block.text(
    String text, {
    this.bold = false,
    this.italic = false,
    this.fontSize = 16,
    this.highlight = 'none',
  })  : type = 'text',
        controller = TextEditingController(text: text),
        focusNode = FocusNode(),
        path = null,
        imageScale = 0.72,
        fileName = '';

  _Block.image(String imagePath, {this.imageScale = 0.72})
      : type = 'image',
        controller = null,
        focusNode = null,
        path = imagePath,
        bold = false,
        italic = false,
        fontSize = 16,
        highlight = 'none',
        fileName = '';

  _Block.file(String filePath, {this.fileName = ''})
      : type = 'file',
        controller = null,
        focusNode = null,
        path = filePath,
        bold = false,
        italic = false,
        fontSize = 16,
        highlight = 'none',
        imageScale = 0.72;

  _Block.audio(String audioPath)
      : type = 'audio',
        controller = null,
        focusNode = null,
        path = audioPath,
        bold = false,
        italic = false,
        fontSize = 16,
        highlight = 'none',
        imageScale = 0.72,
        fileName = '';

  _Block.checkbox(String text, {bool checked = false})
      : type = 'checkbox',
        controller = TextEditingController(text: text),
        focusNode = FocusNode(),
        path = null,
        bold = false,
        italic = false,
        fontSize = 16,
        highlight = 'none',
        imageScale = 0.72,
        fileName = '' {
    this.checked = checked;
  }

  bool get isText => type == 'text';
  bool get isCheckbox => type == 'checkbox';
  bool get isImage => type == 'image';
  bool get isFile => type == 'file';
  bool get isAudio => type == 'audio';
}

class NoteEditScreen extends StatefulWidget {
  final Note? note;
  const NoteEditScreen({super.key, this.note});

  @override
  State<NoteEditScreen> createState() => _NoteEditScreenState();
}

class _NoteEditScreenState extends State<NoteEditScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _categoryController;
  final List<_Block> _blocks = [];
  _Block? _focusedBlock;
  _Block? _selectedImage;
  bool _aiBusy = false;

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  bool _recording = false;
  _Block? _playingBlock;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _categoryController =
        TextEditingController(text: widget.note?.category ?? '');

    final source = widget.note?.blocks;
    if (source == null || source.isEmpty) {
      _blocks.add(_newText(''));
    } else {
      for (final b in source) {
        if (b.isImage) {
          _blocks.add(_Block.image(b.value, imageScale: b.imageScale));
        } else if (b.isFile) {
          _blocks.add(_Block.file(b.value, fileName: b.fileName));
        } else if (b.isAudio) {
          _blocks.add(_Block.audio(b.value));
        } else if (b.isCheckbox) {
          _blocks.add(_newCheckbox(b.value, checked: b.checked));
        } else {
          _blocks.add(_newText(b.value,
              bold: b.bold,
              italic: b.italic,
              fontSize: b.fontSize,
              highlight: b.highlight));
        }
      }
      if (_blocks.first.isText == false) _blocks.insert(0, _newText(''));
      if (_blocks.last.isText == false) _blocks.add(_newText(''));
    }
    _focusedBlock =
        _blocks.firstWhere((b) => b.isText, orElse: () => _blocks.first);

    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playingBlock = null);
    });
  }

  _Block _newText(String text,
      {bool bold = false,
      bool italic = false,
      double fontSize = 16,
      String highlight = 'none'}) {
    final b = _Block.text(text,
        bold: bold, italic: italic, fontSize: fontSize, highlight: highlight);
    b.focusNode!.addListener(() {
      if (b.focusNode!.hasFocus && mounted) {
        setState(() {
          _focusedBlock = b;
          _selectedImage = null;
        });
      }
    });
    return b;
  }

  _Block _newCheckbox(String text, {bool checked = false}) {
    final b = _Block.checkbox(text, checked: checked);
    b.focusNode!.addListener(() {
      if (b.focusNode!.hasFocus && mounted) {
        setState(() {
          _focusedBlock = b;
          _selectedImage = null;
        });
      }
    });
    return b;
  }

  void _addCheckbox() {
    final cb = _newCheckbox('');
    final target = _focusedBlock;
    final idx = (target != null && _blocks.contains(target))
        ? _blocks.indexOf(target)
        : _blocks.length - 1;
    setState(() => _blocks.insert(idx + 1, cb));
    WidgetsBinding.instance
        .addPostFrameCallback((_) => cb.focusNode?.requestFocus());
  }

  // Checkbox içinde entera basınca doluysa yeni checkbox, boşsa metne dön
  void _onCheckboxChanged(_Block b, String val) {
    if (!val.contains('\n')) return;
    final i = val.indexOf('\n');
    final before = val.substring(0, i);
    final after = val.substring(i + 1);
    b.controller!.text = before;
    b.controller!.selection = TextSelection.collapsed(offset: before.length);
    if (before.trim().isEmpty && after.trim().isEmpty) {
      _convertCheckboxToText(b);
      return;
    }
    final nb = _newCheckbox(after);
    final at = _blocks.indexOf(b);
    setState(() => _blocks.insert(at + 1, nb));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      nb.focusNode?.requestFocus();
      nb.controller?.selection = const TextSelection.collapsed(offset: 0);
    });
  }

  void _convertCheckboxToText(_Block b) {
    final at = _blocks.indexOf(b);
    if (at < 0) return;
    final tb = _newText('');
    setState(() => _blocks[at] = tb);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      tb.focusNode?.requestFocus();
      b.controller?.dispose();
      b.focusNode?.dispose();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    for (final b in _blocks) {
      b.controller?.dispose();
      b.focusNode?.dispose();
    }
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }

  // imlecin olduğu yere blok ekle
  void _insertAtCursor(_Block block) {
    final target = (_focusedBlock != null && _focusedBlock!.isText)
        ? _focusedBlock!
        : _blocks.lastWhere((b) => b.isText, orElse: () {
            final tb = _newText('');
            _blocks.add(tb);
            return tb;
          });
    final idx = _blocks.indexOf(target);
    final ctrl = target.controller!;
    final text = ctrl.text;
    final sel = ctrl.selection;
    final offset = (sel.baseOffset >= 0 && sel.baseOffset <= text.length)
        ? sel.baseOffset
        : text.length;
    ctrl.text = text.substring(0, offset);
    final afterBlock = _newText(text.substring(offset),
        bold: target.bold,
        italic: target.italic,
        fontSize: target.fontSize,
        highlight: target.highlight);
    _blocks.insert(idx + 1, block);
    _blocks.insert(idx + 2, afterBlock);
    _focusedBlock = afterBlock;
    _selectedImage = null;
  }

  String _ext(String path) {
    final i = path.lastIndexOf('.');
    return i >= 0 ? path.substring(i) : '';
  }

  Future<String> _persist(String src, String prefix) async {
    final dir = await getApplicationDocumentsDirectory();
    final dest =
        '${dir.path}/${prefix}_${DateTime.now().millisecondsSinceEpoch}${_ext(src)}';
    await File(src).copy(dest);
    return dest;
  }

  // metin biçimleme
  void _toggleBold() {
    final b = _focusedBlock;
    if (b == null || !b.isText) return;
    setState(() => b.bold = !b.bold);
    b.focusNode?.requestFocus();
  }

  void _toggleItalic() {
    final b = _focusedBlock;
    if (b == null || !b.isText) return;
    setState(() => b.italic = !b.italic);
    b.focusNode?.requestFocus();
  }

  void _changeFont(double delta) {
    final b = _focusedBlock;
    if (b == null || !b.isText) return;
    setState(() =>
        b.fontSize = (b.fontSize + delta).clamp(_minFont, _maxFont).toDouble());
    b.focusNode?.requestFocus();
  }

  void _tapColor(String key) {
    final b = _focusedBlock;
    if (b == null || !b.isText) return;
    setState(() => b.highlight = (b.highlight == key) ? 'none' : key);
    b.focusNode?.requestFocus();
  }

  // görsel
  Future<void> _addImage() async {
    final t = AppLocalizations.of(context)!;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(t.fromGallery),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(t.fromCamera),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    final picked =
        await ImagePicker().pickImage(source: source, imageQuality: 80);
    if (picked == null || !mounted) return;
    final dest = await _persist(picked.path, 'img');
    if (!mounted) return;
    setState(() => _insertAtCursor(_Block.image(dest)));
  }

  void _selectImage(_Block image) {
    FocusScope.of(context).unfocus();
    setState(() => _selectedImage = image);
  }

  void _setImageScale(double scale) {
    final b = _selectedImage;
    if (b == null) return;
    setState(() => b.imageScale = scale.clamp(_minScale, 1.0).toDouble());
  }

  void _removeBlock(_Block b) {
    setState(() {
      _blocks.remove(b);
      if (identical(_selectedImage, b)) _selectedImage = null;
      if (identical(_playingBlock, b)) {
        _player.stop();
        _playingBlock = null;
      }
    });
  }

  // dosya
  Future<void> _addFile() async {
    final result = await FilePicker.pickFiles();
    if (result == null || result.files.isEmpty || !mounted) return;
    final picked = result.files.first;
    if (picked.path == null) return;
    final dest = await _persist(picked.path!, 'file');
    if (!mounted) return;
    setState(() => _insertAtCursor(_Block.file(dest, fileName: picked.name)));
  }

  Future<void> _openFile(_Block b) async {
    final t = AppLocalizations.of(context)!;
    final res = await OpenFilex.open(MediaStore.resolve(b.path!));
    if (res.type != ResultType.done && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.fileOpenFail)));
    }
  }

  // ses
  Future<void> _toggleRecord() async {
    final t = AppLocalizations.of(context)!;
    if (_recording) {
      final path = await _recorder.stop();
      if (!mounted) return;
      setState(() {
        _recording = false;
        if (path != null) _insertAtCursor(_Block.audio(path));
      });
    } else {
      final ok = await _recorder.hasPermission();
      if (!ok) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(t.micDenied)));
        }
        return;
      }
      final dir = await getApplicationDocumentsDirectory();
      final path =
          '${dir.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(RecordConfig(), path: path);
      if (mounted) setState(() => _recording = true);
    }
  }

  Future<void> _playAudio(_Block b) async {
    if (identical(_playingBlock, b)) {
      await _player.stop();
      if (mounted) setState(() => _playingBlock = null);
      return;
    }
    await _player.stop();
    await _player.play(DeviceFileSource(MediaStore.resolve(b.path!)));
    if (mounted) setState(() => _playingBlock = b);
  }

  Future<void> _runAi() async {
    setState(() => _aiBusy = true);
    final allText = _blocks
        .where((b) => b.isText)
        .map((b) => b.controller!.text)
        .join('\n')
        .trim();
    final result =
        await AiService().improveNote(_titleController.text.trim(), allText);
    if (!mounted) return;
    setState(() {
      final target = (_focusedBlock != null && _focusedBlock!.isText)
          ? _focusedBlock!
          : _blocks.firstWhere((b) => b.isText, orElse: () {
              final tb = _newText('');
              _blocks.insert(0, tb);
              return tb;
            });
      target.controller!.text = result;
      _aiBusy = false;
    });
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final noteBlocks = <NoteBlock>[];
    for (final b in _blocks) {
      if (b.isImage) {
        noteBlocks.add(NoteBlock.image(MediaStore.basename(b.path!),
            imageScale: b.imageScale));
      } else if (b.isFile) {
        noteBlocks.add(NoteBlock.file(MediaStore.basename(b.path!),
            fileName: b.fileName));
      } else if (b.isAudio) {
        noteBlocks.add(NoteBlock.audio(MediaStore.basename(b.path!)));
      } else if (b.isCheckbox) {
        noteBlocks.add(NoteBlock.checkbox(b.controller!.text,
            checked: b.checked));
      } else {
        noteBlocks.add(NoteBlock.text(b.controller!.text,
            bold: b.bold,
            italic: b.italic,
            fontSize: b.fontSize,
            highlight: b.highlight));
      }
    }
    final hasContent = title.isNotEmpty ||
        noteBlocks.any((b) =>
            b.isImage ||
            b.isFile ||
            b.isAudio ||
            b.value.trim().isNotEmpty);
    if (!hasContent) {
      Navigator.pop(context);
      return;
    }

    String firstText = '';
    for (final b in noteBlocks) {
      if (b.isText && b.value.trim().isNotEmpty) {
        firstText = b.value.trim();
        break;
      }
    }
    final finalTitle = title.isEmpty
        ? (firstText.isEmpty ? 'Not' : firstText.split('\n').first)
        : title;

    final provider = context.read<NotesProvider>();
    final category = _categoryController.text.trim();
    if (widget.note == null) {
      unawaited(provider.addNote(finalTitle, noteBlocks, category));
    } else {
      unawaited(provider.updateNote(widget.note!
          .copyWith(title: finalTitle, category: category, blocks: noteBlocks)));
    }
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final t = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(t.deleteNoteTitle),
        content: Text(t.deleteNoteBody),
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
    if (ok == true && widget.note != null) {
      if (!mounted) return;
      unawaited(context.read<NotesProvider>().softDelete(widget.note!.id));
      Navigator.pop(context);
    }
  }

  Widget _iconToggle(IconData icon, bool active, VoidCallback onTap) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: active ? c.primarySoft : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: active ? kPrimary : c.border),
          ),
          child: Icon(icon, size: 20, color: active ? kPrimary : c.inkSoft),
        ),
      ),
    );
  }

  Widget _colorDot(String key, Color? color, bool active) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: GestureDetector(
        onTap: () => _tapColor(key),
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: color ?? Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
                color: active ? kPrimary : const Color(0xFFCBD5E1),
                width: active ? 2.5 : 1),
          ),
          child: color == null
              ? const Icon(Icons.format_color_reset, size: 16, color: kInkSoft)
              : null,
        ),
      ),
    );
  }

  Widget _sizeChip(double scale, String label, bool active) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: ChoiceChip(
        label: Text(label),
        selected: active,
        onSelected: (_) => _setImageScale(scale),
        selectedColor: c.primarySoft,
        labelStyle:
            TextStyle(color: active ? kPrimary : c.inkSoft, fontSize: 13),
      ),
    );
  }

  Widget _miniAction(IconData icon, VoidCallback onTap, bool active) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _aiBusy ? null : onTap,
        child: Container(
          width: 48,
          height: 44,
          decoration: BoxDecoration(
            color: active ? Colors.red.withValues(alpha: 0.12) : null,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: active ? Colors.red : c.border),
          ),
          child: Icon(icon, color: active ? Colors.red : kPrimary),
        ),
      ),
    );
  }

  Widget _contextToolbar(AppLocalizations t) {
    final c = AppColors.of(context);
    if (_selectedImage != null) {
      final b = _selectedImage!;
      bool near(double v) => (b.imageScale - v).abs() < 0.03;
      return Row(
        children: [
          Text('${t.sizeLabel}:', style: TextStyle(color: c.inkSoft)),
          const SizedBox(width: 6),
          _sizeChip(0.45, t.sizeSmall, near(0.45)),
          _sizeChip(0.72, t.sizeMedium, near(0.72)),
          _sizeChip(1.0, t.sizeFull, near(1.0)),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _removeBlock(b),
          ),
        ],
      );
    }

    final b = _focusedBlock;
    if (b == null || !b.isText) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _iconToggle(Icons.format_bold, b.bold, _toggleBold),
          _iconToggle(Icons.format_italic, b.italic, _toggleItalic),
          _iconToggle(Icons.text_decrease, false, () => _changeFont(-2)),
          _iconToggle(Icons.text_increase, false, () => _changeFont(2)),
          const SizedBox(width: 10),
          _colorDot('none', null, b.highlight == 'none'),
          ...kHighlightColors.entries
              .map((e) => _colorDot(e.key, e.value, b.highlight == e.key)),
        ],
      ),
    );
  }

  Widget _imageBlock(_Block b) {
    final selected = identical(_selectedImage, b);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: LayoutBuilder(
        builder: (ctx, c) {
          final maxW = c.maxWidth;
          final w = (b.imageScale.clamp(_minScale, 1.0)) * maxW;
          return Row(
            children: [
              SizedBox(
                width: w,
                child: GestureDetector(
                  onTap: () => _selectImage(b),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: selected ? kPrimary : Colors.transparent,
                              width: 2.5),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.file(
                            File(MediaStore.resolve(b.path!)),
                            width: double.infinity,
                            fit: BoxFit.fitWidth,
                            errorBuilder: (_, __, ___) =>
                                const SizedBox.shrink(),
                          ),
                        ),
                      ),
                      if (selected)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: GestureDetector(
                            onTap: () => _removeBlock(b),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle),
                              child: const Icon(Icons.close,
                                  color: Colors.white, size: 20),
                            ),
                          ),
                        ),
                      if (selected)
                        Positioned(
                          right: -6,
                          bottom: -6,
                          child: GestureDetector(
                            onPanUpdate: (d) {
                              setState(() {
                                b.imageScale = ((w + d.delta.dx) / maxW)
                                    .clamp(_minScale, 1.0)
                                    .toDouble();
                              });
                            },
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: kPrimary,
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: const Icon(Icons.open_in_full,
                                  size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
            ],
          );
        },
      ),
    );
  }

  Widget _fileBlock(_Block b) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: c.surfaceAlt,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.insert_drive_file_outlined, color: kPrimary),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () => _openFile(b),
                child: Text(
                  b.fileName.isEmpty ? 'Dosya' : b.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: c.ink, decoration: TextDecoration.underline),
                ),
              ),
            ),
            GestureDetector(
              onTap: () => _removeBlock(b),
              child: Icon(Icons.close, size: 20, color: c.inkSoft),
            ),
          ],
        ),
      ),
    );
  }

  Widget _audioBlock(_Block b) {
    final c = AppColors.of(context);
    final t = AppLocalizations.of(context)!;
    final playing = identical(_playingBlock, b);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: c.primarySoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            IconButton(
              icon: Icon(playing ? Icons.pause_circle : Icons.play_circle,
                  color: kPrimary, size: 30),
              onPressed: () => _playAudio(b),
            ),
            Icon(Icons.mic, size: 18, color: c.inkSoft),
            const SizedBox(width: 6),
            Expanded(
                child: Text(t.audioLabel,
                    style: TextStyle(color: c.ink))),
            GestureDetector(
              onTap: () => _removeBlock(b),
              child: Icon(Icons.close, size: 20, color: c.inkSoft),
            ),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }

  Widget _checkboxBlock(_Block b) {
    final t = AppLocalizations.of(context)!;
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 30,
            height: 30,
            child: Checkbox(
              value: b.checked,
              onChanged: (v) => setState(() => b.checked = v ?? false),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: TextField(
              controller: b.controller,
              focusNode: b.focusNode,
              maxLines: null,
              minLines: 1,
              onChanged: (val) => _onCheckboxChanged(b, val),
              style: TextStyle(
                fontSize: 16,
                height: 1.3,
                color: b.checked ? c.inkSoft : c.ink,
                decoration: b.checked
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
                decorationColor: c.inkSoft,
              ),
              decoration: InputDecoration(
                isCollapsed: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 4),
                hintText: t.checklistItem,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = AppLocalizations.of(context)!;
    final isEditing = widget.note != null;
    final firstTextIndex = _blocks.indexWhere((b) => b.isText);

    final children = <Widget>[
      TextField(
        controller: _titleController,
        style: TextStyle(
            fontSize: 22, fontWeight: FontWeight.bold, color: c.ink),
        decoration: InputDecoration(
          hintText: t.noteTitle,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
      TextField(
        controller: _categoryController,
        style: TextStyle(color: c.inkSoft, fontSize: 14),
        decoration: InputDecoration(
          hintText: t.categoryHint,
          filled: false,
          isCollapsed: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 6),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          icon: Icon(Icons.label_outline, size: 18, color: c.inkSoft),
        ),
      ),
      const Divider(),
    ];

    for (var i = 0; i < _blocks.length; i++) {
      final b = _blocks[i];
      if (b.isImage) {
        children.add(_imageBlock(b));
      } else if (b.isFile) {
        children.add(_fileBlock(b));
      } else if (b.isAudio) {
        children.add(_audioBlock(b));
      } else if (b.isCheckbox) {
        children.add(_checkboxBlock(b));
      } else {
        Widget field = TextField(
          controller: b.controller,
          focusNode: b.focusNode,
          maxLines: null,
          minLines: 1,
          style: TextStyle(
            fontSize: b.fontSize,
            fontWeight: b.bold ? FontWeight.bold : FontWeight.normal,
            fontStyle: b.italic ? FontStyle.italic : FontStyle.normal,
            color: b.highlight != 'none' ? kInk : c.ink,
            height: 1.4,
          ),
          decoration: InputDecoration(
            hintText: i == firstTextIndex ? t.noteContent : null,
            filled: false,
            isCollapsed: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 3),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
        );
        if (b.highlight != 'none') {
          field = Container(
            margin: const EdgeInsets.symmetric(vertical: 2),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: kHighlightColors[b.highlight],
              borderRadius: BorderRadius.circular(6),
            ),
            child: field,
          );
        }
        children.add(field);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? t.editNote : t.newNote),
        actions: [
          if (isEditing)
            IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: t.delete,
                onPressed: _delete),
          IconButton(
              icon: const Icon(Icons.check), tooltip: t.save, onPressed: _save),
        ],
      ),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
          if (_selectedImage != null) {
            setState(() => _selectedImage = null);
          }
        },
        behavior: HitTestBehavior.opaque,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: children,
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_recording)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      const Icon(Icons.fiber_manual_record,
                          color: Colors.red, size: 14),
                      const SizedBox(width: 6),
                      Text(t.recording,
                          style: const TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              _contextToolbar(t),
              const SizedBox(height: 8),
              Row(
                children: [
                  _miniAction(
                      Icons.add_photo_alternate_outlined, _addImage, false),
                  _miniAction(Icons.attach_file, _addFile, false),
                  _miniAction(_recording ? Icons.stop : Icons.mic_none,
                      _toggleRecord, _recording),
                  _miniAction(
                      _focusedBlock?.isCheckbox == true
                          ? Icons.check_box
                          : Icons.check_box_outlined,
                      _addCheckbox,
                      false),
                  const SizedBox(width: 4),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _aiBusy ? null : _runAi,
                      icon: _aiBusy
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.auto_awesome),
                      label: Text(_aiBusy ? t.aiWorking : t.aiImprove),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}