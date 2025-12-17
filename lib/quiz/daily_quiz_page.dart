import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';

class DailyQuizPage extends StatefulWidget {
  const DailyQuizPage({super.key});

  @override
  State<DailyQuizPage> createState() => _DailyQuizPageState();
}

class _DailyQuizPageState extends State<DailyQuizPage> {
  List<Reference> pdfFiles = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadPdfFiles();
  }

  /// Fetch list of PDFs from Firebase Storage
  Future<void> _loadPdfFiles() async {
    setState(() => loading = true);

    try {
      final storageRef =
          FirebaseStorage.instance.ref().child('question_papers/biology');
      final listResult = await storageRef.listAll();

      setState(() {
        pdfFiles = listResult.items;
        loading = false;
      });

      print("✅ Found ${pdfFiles.length} PDFs:");
      for (var item in pdfFiles) {
        print(item.fullPath);
      }
    } catch (e) {
      setState(() => loading = false);
      print("❌ Error fetching PDFs: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching PDFs: $e")),
      );
    }
  }

  /// Download + Open PDF
  Future<void> _openPdf(Reference ref) async {
    try {
      final url = await ref.getDownloadURL();

      // Save to temporary directory
      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/${ref.name}';

      // Download PDF file
      final dio = Dio();
      await dio.download(url, filePath);

      // Open the file
      final result = await OpenFile.open(filePath);
      print("📂 Open file result: ${result.message}");
    } catch (e) {
      print("❌ Error opening PDF: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error opening PDF: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Previous Year Papers")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : pdfFiles.isEmpty
              ? const Center(child: Text("No previous year papers found"))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: pdfFiles.length,
                  itemBuilder: (context, index) {
                    final file = pdfFiles[index];
                    return Card(
                      child: ListTile(
                        title: Text(file.name),
                        trailing: const Icon(Icons.download),
                        onTap: () => _openPdf(file),
                      ),
                    );
                  },
                ),
    );
  }
}
