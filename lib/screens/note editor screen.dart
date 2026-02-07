import 'package:flutter/material.dart';
import 'package:noteflow/models/notemodel.dart';
import 'package:noteflow/services/noteservices.dart';
import 'package:noteflow/services/themeservice.dart';
import 'package:noteflow/widgets/check%20list%20item.dart';
import 'package:provider/provider.dart';


class NoteEditorScreen extends StatefulWidget {
  final Note? note;
  final Function(Note) onSave;

  const NoteEditorScreen({
    super.key,
    required this.note,
    required this.onSave,
  });

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late Note _currentNote;
  List<String> _tags = [];
  final TextEditingController _tagController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _currentNote = widget.note ??
        Note(
          title: '',
          content: '',
        );
    _titleController = TextEditingController(text: _currentNote.title);
    _contentController = TextEditingController(text: _currentNote.content);
    _tags = List.from(_currentNote.tags);
    
    // Start auto-save timer
    _startAutoSave();
  }

  void _startAutoSave() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 2));
      if (mounted && (_titleController.text.isNotEmpty || _contentController.text.isNotEmpty)) {
        _saveNote();
      }
      return mounted;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagController.dispose();
    // Final save
    _saveNote();
    super.dispose();
  }

  void _saveNote() {
    final updatedNote = Note(
      id: _currentNote.id,
      title: _titleController.text.trim().isEmpty ? 'Untitled' : _titleController.text.trim(),
      content: _contentController.text,
      createdAt: _currentNote.createdAt,
      isPinned: _currentNote.isPinned,
      isFavorite: _currentNote.isFavorite,
      isDailyNote: _currentNote.isDailyNote,
      tags: _tags,
      checklistItems: _currentNote.checklistItems,
      dailyNoteDate: _currentNote.dailyNoteDate,
    );
    
    widget.onSave(updatedNote);
    _currentNote = updatedNote;
  }

  void _addChecklistItem(String text) {
    setState(() {
      _currentNote.checklistItems.insert(0, ChecklistItem(text: text));
    });
    _saveNote();
  }

  void _toggleChecklistItem(int index) {
    setState(() {
      _currentNote.checklistItems[index].toggle();
      // Move completed items to bottom
      final completed = _currentNote.checklistItems.where((item) => item.isCompleted).toList();
      final incomplete = _currentNote.checklistItems.where((item) => !item.isCompleted).toList();
      _currentNote.checklistItems = [...incomplete, ...completed];
    });
    _saveNote();
  }

  void _removeChecklistItem(int index) {
    setState(() {
      _currentNote.checklistItems.removeAt(index);
    });
    _saveNote();
  }

  void _addTag(String tag) {
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
      });
      _saveNote();
      _tagController.clear();
    }
  }

  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
    });
    _saveNote();
  }

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);
    final noteService = Provider.of<NoteService>(context);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _titleController,
          style: TextStyle(
            fontSize: themeService.fontSize + 4,
            fontWeight: FontWeight.w600,
          ),
          decoration: const InputDecoration(
            hintText: 'Note title...',
            border: InputBorder.none,
          ),
          onChanged: (_) => _saveNote(),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _currentNote.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _currentNote.isFavorite ? Colors.red : null,
            ),
            onPressed: () {
              noteService.toggleFavorite(_currentNote.id);
              setState(() {
                _currentNote.isFavorite = !_currentNote.isFavorite;
              });
              _saveNote();
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () => _showMoreOptions(context, noteService),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Tags section
            if (_tags.isNotEmpty) ...[
              Wrap(
                spacing: 8,
                children: _tags.map((tag) {
                  return Chip(
                    label: Text(tag),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () => _removeTag(tag),
                    backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],

            // Add tag input
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _tagController,
                    decoration: const InputDecoration(
                      hintText: 'Add tag (e.g., #work)',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    onSubmitted: (value) => _addTag(value),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _addTag(_tagController.text),
                  child: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Content editor
            Expanded(
              child: TextField(
                controller: _contentController,
                maxLines: null,
                expands: true,
                style: TextStyle(
                  fontSize: themeService.fontSize,
                  height: themeService.lineSpacing,
                ),
                decoration: const InputDecoration(
                  hintText: 'Start writing...\n\nTip: Type "- " to start a bullet point',
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  // Check for bullet point
                  final lines = value.split('\n');
                  if (lines.isNotEmpty) {
                    final lastLine = lines.last;
                    if (lastLine.startsWith('- ') && lastLine.length > 2) {
                      final itemText = lastLine.substring(2);
                      if (itemText.isNotEmpty) {
                        _addChecklistItem(itemText);
                        // Remove the bullet from content
                        _contentController.text = lines.sublist(0, lines.length - 1).join('\n');
                        _contentController.selection = TextSelection.fromPosition(
                          TextPosition(offset: _contentController.text.length),
                        );
                      }
                    }
                  }
                  _saveNote();
                },
              ),
            ),

            // Checklist section
            if (_currentNote.checklistItems.isNotEmpty) ...[
              const Divider(height: 32),
              Text(
                'Checklist',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: _currentNote.checklistItems.length,
                  itemBuilder: (context, index) {
                    final item = _currentNote.checklistItems[index];
                    return ChecklistItemWidget(
                      item: item,
                      onToggle: () => _toggleChecklistItem(index),
                      onDelete: () => _removeChecklistItem(index),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          const Spacer(),
          Text(
            'Last edited: ${_formatTime(_currentNote.updatedAt)}',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.push_pin),
            onPressed: () {
              final noteService = Provider.of<NoteService>(context, listen: false);
              noteService.togglePin(_currentNote.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _currentNote.isPinned ? 'Note unpinned' : 'Note pinned',
                  ),
                ),
              );
              setState(() {
                _currentNote.isPinned = !_currentNote.isPinned;
              });
              _saveNote();
            },
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);
    
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    return '${time.day}/${time.month}/${time.year}';
  }

  void _showMoreOptions(BuildContext context, NoteService noteService) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text('Delete Note'),
              onTap: () {
                Navigator.pop(context);
                _deleteNote(context, noteService);
              },
            ),
            ListTile(
              leading: const Icon(Icons.content_copy),
              title: const Text('Duplicate'),
              onTap: () {
                Navigator.pop(context);
                _duplicateNote(noteService);
              },
            ),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Share'),
              onTap: () {
                Navigator.pop(context);
                // Share functionality would go here
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Share feature coming soon!')),
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _deleteNote(BuildContext context, NoteService noteService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Note'),
        content: const Text('Are you sure you want to delete this note?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              noteService.deleteNote(_currentNote.id);
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close editor
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _duplicateNote(NoteService noteService) {
    final duplicatedNote = Note(
      title: '${_currentNote.title} (Copy)',
      content: _currentNote.content,
      tags: List.from(_currentNote.tags),
      checklistItems: _currentNote.checklistItems
          .map((item) => ChecklistItem(text: item.text, isCompleted: item.isCompleted))
          .toList(),
    );
    
    noteService.addNote(duplicatedNote);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Note duplicated')),
    );
  }
}