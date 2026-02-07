import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:noteflow/models/notemodel.dart';
import 'package:shared_preferences/shared_preferences.dart';


class NoteService extends ChangeNotifier {
  List<Note> _notes = [];
  List<Note> _filteredNotes = [];
  String _searchQuery = '';
  bool _showOnlyFavorites = false;
  String? _selectedTag;

  List<Note> get notes => _notes;
  List<Note> get filteredNotes => _filteredNotes;
  List<Note> get pinnedNotes => _notes.where((note) => note.isPinned).toList();
  List<Note> get recentNotes => _notes
      .where((note) => !note.isPinned && !note.isDailyNote)
      .toList()
    ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  NoteService() {
    _loadNotes();
    _checkDailyNote();
  }

  void _checkDailyNote() async {
    final today = DateTime.now();
    final todayStr = "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
    
    final hasTodayNote = _notes.any((note) =>
        note.isDailyNote && note.dailyNoteDate == todayStr);
    
    if (!hasTodayNote) {
      final yesterday = today.subtract(const Duration(days: 1));
      final yesterdayNote = Note.dailyNote(yesterday);
      _notes.insert(0, yesterdayNote);
      final todayNote = Note.dailyNote(today);
      _notes.insert(0, todayNote);
      await _saveNotes();
      notifyListeners();
    }
  }

  void _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final notesJson = prefs.getStringList('notes') ?? [];
    _notes = notesJson.map((json) => Note.fromJson(jsonDecode(json))).toList();
    _updateFilteredNotes();
    notifyListeners();
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final notesJson = _notes.map((note) => jsonEncode(note.toJson())).toList();
    await prefs.setStringList('notes', notesJson);
  }

  void addNote(Note note) {
    _notes.insert(0, note);
    _updateFilteredNotes();
    _saveNotes();
    notifyListeners();
  }

  void updateNote(String id, Note updatedNote) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index != -1) {
      updatedNote.updatedAt = DateTime.now();
      _notes[index] = updatedNote;
      _updateFilteredNotes();
      _saveNotes();
      notifyListeners();
    }
  }

  void deleteNote(String id) {
    _notes.removeWhere((note) => note.id == id);
    _updateFilteredNotes();
    _saveNotes();
    notifyListeners();
  }

  void togglePin(String id) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index != -1) {
      _notes[index].isPinned = !_notes[index].isPinned;
      _updateFilteredNotes();
      _saveNotes();
      notifyListeners();
    }
  }

  void toggleFavorite(String id) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index != -1) {
      _notes[index].isFavorite = !_notes[index].isFavorite;
      _saveNotes();
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _updateFilteredNotes();
    notifyListeners();
  }

  void toggleShowFavorites() {
    _showOnlyFavorites = !_showOnlyFavorites;
    _updateFilteredNotes();
    notifyListeners();
  }

  void setSelectedTag(String? tag) {
    _selectedTag = tag;
    _updateFilteredNotes();
    notifyListeners();
  }

  void _updateFilteredNotes() {
    List<Note> filtered = _notes;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((note) =>
          note.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          note.content.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          note.tags.any((tag) => tag.toLowerCase().contains(_searchQuery.toLowerCase()))).toList();
    }

    // Apply favorites filter
    if (_showOnlyFavorites) {
      filtered = filtered.where((note) => note.isFavorite).toList();
    }

    // Apply tag filter
    if (_selectedTag != null) {
      filtered = filtered.where((note) => note.tags.contains(_selectedTag)).toList();
    }

    _filteredNotes = filtered;
  }

  Note? getDailyNote(DateTime date) {
    final dateStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    try {
      return _notes.firstWhere(
        (note) => note.isDailyNote && note.dailyNoteDate == dateStr,
      );
    } catch (e) {
      return null;
    }
  }

  List<String> getAllTags() {
    final allTags = <String>{};
    for (final note in _notes) {
      allTags.addAll(note.tags);
    }
    return allTags.toList();
  }
}