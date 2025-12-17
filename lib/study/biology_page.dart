import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class BiologyPage extends StatefulWidget {
  const BiologyPage({super.key});

  @override
  State<BiologyPage> createState() => _BiologyPageState();
}

class _BiologyPageState extends State<BiologyPage> {
  final FirebaseStorage storage = FirebaseStorage.instance;
  List<Reference> items = [];
  List<Reference> folders = [];
  String currentPath = 'concept_cards/Biology/';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    listFilesAndFolders(currentPath);
  }

  Future<void> listFilesAndFolders(String path) async {
    setState(() => isLoading = true);
    final result = await storage.ref(path).listAll();

    setState(() {
      folders = result.prefixes;
      items = result.items;
      currentPath = path;
      isLoading = false;
    });
  }

  void openJsonFile(Reference fileRef) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
    );

    try {
      final url = await fileRef.getDownloadURL();
      final response = await http.get(Uri.parse(url));
      final data = jsonDecode(response.body) as List;

      Navigator.pop(context); // Close loading dialog

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FlashcardPage(
            flashcards: data.map((e) => e as Map<String, dynamic>).toList(),
            title: fileRef.name.replaceAll('.json', ''),
          ),
        ),
      );
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading file: $e')),
      );
    }
  }

  String _getBreadcrumb() {
    final segments = currentPath.split('/').where((s) => s.isNotEmpty).toList();
    return segments.length > 2 ? segments.sublist(2).join(' > ') : 'Home';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Biology',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1F36),
              ),
            ),
            Text(
              _getBreadcrumb(),
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF8F9BB3),
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        leading: currentPath != 'concept_cards/Biology/'
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1A1F36)),
                onPressed: () {
                  final segments = currentPath.split('/');
                  final newPath =
                      '${segments.sublist(0, segments.length - 2).join('/')}/';
                  listFilesAndFolders(newPath);
                },
              )
            : null,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C5CE7)),
              ),
            )
          : folders.isEmpty && items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.folder_open, size: 80, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text(
                        'No content found',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (folders.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12, left: 4),
                        child: Text(
                          'FOLDERS',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF8F9BB3),
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      ...folders.map((folder) => _buildFolderCard(folder)),
                      const SizedBox(height: 24),
                    ],
                    if (items.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12, left: 4),
                        child: Text(
                          'CONCEPT CARDS',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF8F9BB3),
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      ...items.map((file) => _buildFileCard(file)),
                    ],
                  ],
                ),
    );
  }

  Widget _buildFolderCard(Reference folder) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C5CE7), Color(0xFF8B7FE8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C5CE7).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => listFilesAndFolders(folder.fullPath),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.folder_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    folder.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFileCard(Reference file) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => openJsonFile(file),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C5CE7).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.description_rounded,
                    color: Color(0xFF6C5CE7),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    file.name.replaceAll('.json', ''),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1A1F36),
                    ),
                  ),
                ),
                const Icon(
                  Icons.play_arrow_rounded,
                  color: Color(0xFF6C5CE7),
                  size: 28,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FlashcardPage extends StatefulWidget {
  final List<Map<String, dynamic>> flashcards;
  final String title;

  const FlashcardPage({
    super.key,
    required this.flashcards,
    required this.title,
  });

  @override
  State<FlashcardPage> createState() => _FlashcardPageState();
}

class _FlashcardPageState extends State<FlashcardPage> {
  late PageController _pageController;
  int currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1A1F36)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1F36),
              ),
            ),
            Text(
              '${currentPage + 1} of ${widget.flashcards.length}',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF8F9BB3),
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      body: widget.flashcards.isEmpty
          ? const Center(child: Text('No flashcards found'))
          : Column(
              children: [
                // Progress indicator
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (currentPage + 1) / widget.flashcards.length,
                      backgroundColor: const Color(0xFFE4E9F2),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF6C5CE7),
                      ),
                      minHeight: 6,
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() => currentPage = index);
                    },
                    itemCount: widget.flashcards.length,
                    itemBuilder: (context, index) {
                      final card = widget.flashcards[index];
                      return _buildFlashcard(card);
                    },
                  ),
                ),
                // Navigation buttons
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: currentPage > 0
                              ? () => _pageController.previousPage(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  )
                              : null,
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Previous'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6C5CE7),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: const Color(0xFFE4E9F2),
                            disabledForegroundColor: const Color(0xFF8F9BB3),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed:
                              currentPage < widget.flashcards.length - 1
                                  ? () => _pageController.nextPage(
                                        duration: const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                      )
                                  : null,
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text('Next'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6C5CE7),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: const Color(0xFFE4E9F2),
                            disabledForegroundColor: const Color(0xFF8F9BB3),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildFlashcard(Map<String, dynamic> card) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Concept number badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C5CE7), Color(0xFF8B7FE8)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Concept ${card['concept_number']}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Title
              Text(
                card['concept_title'] ?? '',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1F36),
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 20),

              // Divider
              Container(
                height: 2,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C5CE7), Colors.transparent],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),

              // Explanation
              if (card['explanation'] != null) ...[
                const Row(
                  children: [
                    Icon(Icons.lightbulb_outline,
                        color: Color(0xFF6C5CE7), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Explanation',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6C5CE7),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  card['explanation'],
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF4A5568),
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Images
              if (card['images'] != null &&
                  (card['images'] as List).isNotEmpty) ...[
                const Row(
                  children: [
                    Icon(Icons.image_outlined,
                        color: Color(0xFF6C5CE7), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Visual References',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6C5CE7),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...(card['images'] as List).map((imgUrl) => Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFE4E9F2),
                          width: 2,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.network(
                        imgUrl,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(
                          padding: const EdgeInsets.all(32),
                          color: const Color(0xFFF5F7FA),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.broken_image,
                                  color: Color(0xFF8F9BB3)),
                              SizedBox(width: 8),
                              Text(
                                'Image unavailable',
                                style: TextStyle(color: Color(0xFF8F9BB3)),
                              ),
                            ],
                          ),
                        ),
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            height: 200,
                            alignment: Alignment.center,
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF6C5CE7),
                              ),
                            ),
                          );
                        },
                      ),
                    )),
              ],

              // Tables
              if (card['tables'] != null &&
                  (card['tables'] as List).isNotEmpty) ...[
                const Row(
                  children: [
                    Icon(Icons.table_chart_outlined,
                        color: Color(0xFF6C5CE7), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Data Tables',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6C5CE7),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...(card['tables'] as List).map((tblUrl) => Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFE4E9F2),
                          width: 2,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.network(
                        tblUrl,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(
                          padding: const EdgeInsets.all(32),
                          color: const Color(0xFFF5F7FA),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.broken_image,
                                  color: Color(0xFF8F9BB3)),
                              SizedBox(width: 8),
                              Text(
                                'Table unavailable',
                                style: TextStyle(color: Color(0xFF8F9BB3)),
                              ),
                            ],
                          ),
                        ),
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            height: 200,
                            alignment: Alignment.center,
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF6C5CE7),
                              ),
                            ),
                          );
                        },
                      ),
                    )),
              ],
            ],
          ),
        ),
      ),
    );
  }
}