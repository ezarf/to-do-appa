import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/note.dart';
import '../database/database_helper.dart';
import '../widgets/loading_indicator.dart';
import 'add_edit_note_screen.dart';
import 'note_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  List<Note> _notes = [];
  bool _isLoading = true;
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat(reverse: true);
    _loadNotes();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    setState(() => _isLoading = true);
    try {
      final notes = await _databaseHelper.getNotes();
      setState(() {
        _notes = notes;
        _isLoading = false;
      });
    } catch (e) {
      _showError('Gagal memuat catatan: $e');
      setState(() => _isLoading = false);
    }
  }

  void _addNote() async {
    final result = await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const AddEditNoteScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeIn),
            child: child,
          );
        },
      ),
    );
    if (result != null) _loadNotes();
  }

  void _viewNote(Note note) async {
    final result = await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => NoteDetailScreen(note: note),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return ScaleTransition(
            scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
            child: child,
          );
        },
      ),
    );
    if (result != null) _loadNotes();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: AppBar(
              title: const Text(
                'CatatanKu ✍️',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                    letterSpacing: 0.5),
              ),
              backgroundColor: Colors.white.withOpacity(0.2),
              elevation: 0,
              centerTitle: true,
              foregroundColor: Colors.black87,
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  tooltip: 'Segarkan',
                  onPressed: _loadNotes,
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE3F2FD), Color(0xFFFFF3E0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          _isLoading
              ? const Center(child: LoadingIndicator())
              : _notes.isEmpty
                  ? _buildEmptyState()
                  : RefreshIndicator(
                      onRefresh: _loadNotes,
                      child: AnimatedListView(
                        notes: _notes,
                        onTap: _viewNote,
                        onDelete: (note) async {
                          await _databaseHelper.deleteNote(note.id!);
                          setState(() => _notes.remove(note));
                        },
                        onToggleComplete: (note, value) async {
                          final updated = Note(
                            id: note.id,
                            title: note.title,
                            description: note.description,
                            createdAt: note.createdAt,
                            updatedAt: DateTime.now(),
                            isCompleted: value,
                            color: note.color,
                            label: note.label,
                            imagePath: note.imagePath,
                          );
                          await _databaseHelper.updateNote(updated);
                          setState(() {
                            final index =
                                _notes.indexWhere((n) => n.id == note.id);
                            if (index != -1) _notes[index] = updated;
                          });
                        },
                      ),
                    ),

          Positioned(
            bottom: 24,
            right: 24,
            child: GestureDetector(
              onTap: _addNote,
              child: AnimatedScale(
                duration: const Duration(milliseconds: 200),
                scale: 1,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2196F3), Color(0xFF64B5F6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blueAccent.withOpacity(0.4),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.add, color: Colors.white, size: 26),
                      SizedBox(width: 8),
                      Text(
                        'Tambah Catatan',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: 1 + 0.05 * _controller.value,
            child: Transform.rotate(
              angle: 0.05 * _controller.value,
              child: child,
            ),
          );
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(Icons.note_add_rounded,
                  size: 70, color: Colors.blueAccent),
            ),
            const SizedBox(height: 24),
            const Text(
              'Belum ada catatan 😴',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap tombol di kanan bawah untuk menambah catatan baru!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// -----------------------
/// AnimatedListView + NoteCard
/// -----------------------

class AnimatedListView extends StatelessWidget {
  final List<Note> notes;
  final Function(Note) onTap;
  final Function(Note) onDelete;
  final Function(Note, bool) onToggleComplete;

  const AnimatedListView({
    super.key,
    required this.notes,
    required this.onTap,
    required this.onDelete,
    required this.onToggleComplete,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: Duration(milliseconds: 350 + index * 80),
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 16 * (1 - value)),
                child: child,
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: NoteCard(
              note: note,
              onTap: () => onTap(note),
              onDelete: () => onDelete(note),
              onToggleComplete: (v) => onToggleComplete(note, v),
            ),
          ),
        );
      },
    );
  }
}

class NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final Function(bool) onToggleComplete;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onDelete,
    required this.onToggleComplete,
  });

  String _shortDescription(String? desc) {
    if (desc == null || desc.isEmpty) return '';
    if (desc.length <= 80) return desc;
    return '${desc.substring(0, 80)}...';
  }

  @override
  Widget build(BuildContext context) {
    final Color? bg = (note.color != null)
        ? Color(int.tryParse(note.color!.replaceAll('#', '0xFF')) ?? 0xFFFFFFFF)
        : null;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 2,
      child: ListTile(
        onTap: onTap,
        leading: Checkbox(
          value: note.isCompleted ?? false,
          onChanged: (v) {
            onToggleComplete(v ?? false);
          },
        ),
        title: Text(
          note.title ?? '(Tanpa judul)',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: (note.isCompleted ?? false)
                ? TextDecoration.lineThrough
                : TextDecoration.none,
          ),
        ),
        subtitle: Text(
          _shortDescription(note.description),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (bg != null)
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: bg,
                  shape: BoxShape.circle,
                ),
              ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
