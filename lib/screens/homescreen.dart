import 'package:flutter/material.dart';
import 'package:noteflow/models/notemodel.dart';
import 'package:noteflow/screens/note%20editor%20screen.dart';
import 'package:noteflow/services/noteservices.dart';
import 'package:noteflow/services/themeservice.dart';
import 'package:noteflow/widgets/animated%20fab.dart';
import 'package:noteflow/widgets/note%20card.dart';
import 'package:provider/provider.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showSearch = false;
  bool _showOnlyFavorites = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final noteService = Provider.of<NoteService>(context);
    final themeService = Provider.of<ThemeService>(context);

    return Scaffold(
      appBar: _buildAppBar(noteService, themeService),
      body: _buildBody(noteService),
      floatingActionButton: AnimatedFAB(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NoteEditorScreen(
                note: null,
                onSave: (note) => noteService.addNote(note),
              ),
            ),
          );
        },
      ),
    );
  }

  AppBar _buildAppBar(NoteService noteService, ThemeService themeService) {
    return AppBar(
      title: _showSearch
          ? TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search notes...',
                border: InputBorder.none,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    setState(() {
                      _showSearch = false;
                      _searchController.clear();
                      noteService.setSearchQuery('');
                    });
                  },
                ),
              ),
              onChanged: (value) => noteService.setSearchQuery(value),
            )
          : const Text('NoteFlow'),
      actions: [
        if (!_showSearch)
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              setState(() {
                _showSearch = true;
              });
            },
          ),
        IconButton(
          icon: Icon(_showOnlyFavorites
              ? Icons.favorite
              : Icons.favorite_border),
          onPressed: () {
            setState(() {
              _showOnlyFavorites = !_showOnlyFavorites;
            });
            noteService.toggleShowFavorites();
          },
        ),
        PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'theme') {
              themeService.toggleThemeMode();
            } else if (value == 'settings') {
              // Navigate to settings screen
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'theme',
              child: ListTile(
                leading: Icon(Icons.color_lens),
                title: Text('Toggle Theme'),
              ),
            ),
            const PopupMenuItem(
              value: 'settings',
              child: ListTile(
                leading: Icon(Icons.settings),
                title: Text('Settings'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBody(NoteService noteService) {
    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(seconds: 1));
        // Refresh logic
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pinned Notes Section
              if (noteService.pinnedNotes.isNotEmpty) ...[
                const Text(
                  '📌 PINNED',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: noteService.pinnedNotes.length,
                  itemBuilder: (context, index) {
                    final note = noteService.pinnedNotes[index];
                    return NoteCard(
                      note: note,
                      onTap: () => _openNoteEditor(context, note),
                      onPin: () => noteService.togglePin(note.id),
                      onDelete: () => noteService.deleteNote(note.id),
                    );
                  },
                ),
                const SizedBox(height: 24),
              ],

              // Recent Notes Section
              const Text(
                '🔄 RECENT',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              noteService.recentNotes.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: noteService.recentNotes.length,
                      itemBuilder: (context, index) {
                        final note = noteService.recentNotes[index];
                        return NoteCard(
                          note: note,
                          onTap: () => _openNoteEditor(context, note),
                          onPin: () => noteService.togglePin(note.id),
                          onDelete: () => noteService.deleteNote(note.id),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      children: [
        const SizedBox(height: 80),
        Icon(
          Icons.note_add,
          size: 64,
          color: Theme.of(context).colorScheme.secondary.withOpacity(0.3),
        ),
        const SizedBox(height: 24),
        Text(
          'No notes yet',
          style: TextStyle(
            fontSize: 18,
            color: Theme.of(context).colorScheme.onBackground.withOpacity(0.5),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Tap the + button to create your first note',
          style: TextStyle(
            fontSize: 14,
            color: Theme.of(context).colorScheme.onBackground.withOpacity(0.4),
          ),
        ),
      ],
    );
  }

  void _openNoteEditor(BuildContext context, Note note) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NoteEditorScreen(
          note: note,
          onSave: (updatedNote) =>
              Provider.of<NoteService>(context, listen: false)
                  .updateNote(note.id, updatedNote),
        ),
      ),
    );
  }
}