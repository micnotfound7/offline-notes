import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/note.dart';
import '../services/notes_dao.dart';
import '../services/theme_provider.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _presetCategories = ['Work', 'Personal', 'Ideas', 'Study', 'Others'];

  List<Note> _notes = [];
  List<Note> _filteredNotes = [];
  final _searchController = TextEditingController();
  String? _selectedCategory;
  bool _showFavoritesOnly = false;
  List<String> _availableCategories = [];

  @override
  void initState() {
    super.initState();
    _loadNotes();
    _searchController.addListener(_updateFilter);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    final notes = await NotesDao.getAll();
    final dynamicCategories =
        notes
            .where((note) => note.category != null)
            .map((note) => note.category!)
            .toSet()
            .toList()
          ..removeWhere((category) => _presetCategories.contains(category));

    setState(() {
      _notes = notes;
      _availableCategories = [
        ..._presetCategories,
        ...dynamicCategories..sort(),
      ];
      _updateFilter();
    });
  }

  void _updateFilter() {
    final query = _searchController.text.toLowerCase();
    var filtered = _notes;

    if (query.isNotEmpty) {
      filtered = filtered.where((note) {
        return note.title.toLowerCase().contains(query) ||
            note.content.toLowerCase().contains(query);
      }).toList();
    }

    if (_showFavoritesOnly) {
      filtered = filtered.where((note) => note.isFavorite).toList();
    } else if (_selectedCategory != null) {
      filtered = filtered
          .where((note) => note.category == _selectedCategory)
          .toList();
    }

    setState(() => _filteredNotes = filtered);
  }

  Future<void> _addNote() async {
    final result = await showDialog<Note>(
      context: context,
      builder: (ctx) => const _NoteDialog(),
    );
    if (result != null) {
      await NotesDao.insert(result);
      _loadNotes();
    }
  }

  Future<void> _editNote(Note note) async {
    final result = await showDialog<Note>(
      context: context,
      builder: (ctx) => _NoteDialog(note: note),
    );
    if (result != null) {
      await NotesDao.update(result);
      _loadNotes();
    }
  }

  Future<void> _deleteNote(int id) async {
    await NotesDao.delete(id);
    _loadNotes();
  }

  Future<void> _toggleFav(Note note) async {
    await NotesDao.toggleFavorite(note.id!, !note.isFavorite);
    _loadNotes();
  }

  void _filterByCategory(String? category) {
    setState(() {
      _selectedCategory = category;
      _showFavoritesOnly = false;
    });
    _updateFilter();
  }

  void _toggleFavoritesFilter() {
    setState(() {
      _showFavoritesOnly = !_showFavoritesOnly;
      _selectedCategory = null;
    });
    _updateFilter();
  }

  // ✅ NEW: Category Icons
  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'work':
        return Icons.work;
      case 'personal':
        return Icons.person;
      case 'ideas':
        return Icons.lightbulb;
      case 'study':
        return Icons.school;
      default:
        return Icons.label;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Row(
  children: const [
    Icon(Icons.note, size: 22),
    SizedBox(width: 8),
    Text('Offline Notes'),
  ],
),
        actions: [
          IconButton(
            icon: Icon(
              themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: () => themeProvider.toggleTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SettingsScreen(themeProvider: themeProvider),
              ),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          // Sidebar
          SizedBox(
            width: 250,
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color: Theme.of(context).dividerColor,
                  ),
                ),
              ),
              child: ListView(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Divider(
                          color: Theme.of(context).colorScheme.onPrimary.withOpacity(0.3),
                          thickness: 1,
                        ),
                        const SizedBox(height: 12),

                        // ✅ Categories with icon
                        Row(
                          children: [
                            Icon(
                              Icons.category,
                              color: Theme.of(context).colorScheme.onPrimary,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Categories',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // ✅ All Notes
                  ListTile(
                    leading: Icon(
                      Icons.notes,
                      color: _selectedCategory == null && !_showFavoritesOnly
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    title: const Text('All Notes'),
                    trailing: _selectedCategory == null && !_showFavoritesOnly
                        ? const Icon(Icons.check, size: 18)
                        : null,
                    onTap: () {
                      setState(() {
                        _selectedCategory = null;
                        _showFavoritesOnly = false;
                      });
                      _updateFilter();
                    },
                  ),

                  // ✅ Favorites
                  ListTile(
                    leading: Icon(
                      Icons.star,
                      color: _showFavoritesOnly
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    title: const Text('Favorites'),
                    trailing: _showFavoritesOnly
                        ? const Icon(Icons.check, size: 18)
                        : null,
                    onTap: () => _toggleFavoritesFilter(),
                  ),

                  const Divider(),

                  // ✅ Categories List
                  ..._availableCategories.map(
                    (category) => ListTile(
                      leading: Icon(
                        _getCategoryIcon(category),
                        color: _selectedCategory == category
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                      title: Text(category),
                      trailing: _selectedCategory == category
                          ? const Icon(Icons.check, size: 18)
                          : null,
                      onTap: () => _filterByCategory(category),
                    ),
                  ),

                  if (_availableCategories.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'No categories yet',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Content Area (UNCHANGED)
          Expanded(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search notes...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _updateFilter();
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onChanged: (_) => _updateFilter(),
                  ),
                ),
                Expanded(
                  child: _filteredNotes.isEmpty
                      ? Center(
                          child: Text(
                            _selectedCategory == null &&
                                    _searchController.text.isEmpty
                                ? 'No notes yet. Tap + to add one!'
                                : 'No notes found',
                          ),
                        )
                      : ListView.builder(
                          itemCount: _filteredNotes.length,
                          itemBuilder: (ctx, i) {
                            final note = _filteredNotes[i];
                            return Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              child: ListTile(
                                title: Text(
                                  note.title,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(
                                      note.content,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    if (note.category != null)
                                      Chip(
                                        label: Text(note.category!),
                                        visualDensity: VisualDensity.compact,
                                        backgroundColor: Theme.of(
                                          context,
                                        ).colorScheme.primaryContainer,
                                      )
                                    else
                                      Text(
                                        'No category',
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                  ],
                                ),
                                leading: IconButton(
                                  icon: Icon(
                                    note.isFavorite ? Icons.star : Icons.star_border,
                                    color: note.isFavorite ? Colors.amber : null,
                                  ),
                                  onPressed: () => _toggleFav(note),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      onPressed: () => _editNote(note),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () => _deleteNote(note.id!),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _NoteDialog extends StatefulWidget {
  final Note? note;

  const _NoteDialog({this.note});

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  static const List<String> _presetCategories = ['Work', 'Personal', 'Ideas', 'Study', 'Others'];

  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleCtrl.text = widget.note!.title;
      _contentCtrl.text = widget.note!.content;
      _categoryCtrl.text = widget.note!.category ?? '';
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    _categoryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.note == null ? 'New Note' : 'Edit Note'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contentCtrl,
              decoration: const InputDecoration(
                labelText: 'Content',
                border: OutlineInputBorder(),
              ),
              maxLines: 5,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _categoryCtrl,
              decoration: const InputDecoration(
                labelText: 'Category (optional)',
                hintText: 'e.g., Work, Personal, Ideas',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _presetCategories.map((category) {
                  final selected = _categoryCtrl.text == category;
                  return ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    onSelected: (isSelected) {
                      setState(() {
                        _categoryCtrl.text = isSelected ? category : '';
                      });
                    },
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_titleCtrl.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Title is required')),
              );
              return;
            }
            Navigator.pop(
              context,
              Note(
                id: widget.note?.id,
                title: _titleCtrl.text,
                content: _contentCtrl.text,
                isFavorite: widget.note?.isFavorite ?? false,
                createdAt: widget.note?.createdAt,
                category: _categoryCtrl.text.isEmpty
                    ? null
                    : _categoryCtrl.text,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}