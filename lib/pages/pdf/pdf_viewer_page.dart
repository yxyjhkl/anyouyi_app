import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import '../../theme/app_theme.dart';
import '../../data/pdf_source.dart';

class PdfViewerPage extends StatelessWidget {
  const PdfViewerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pdfs = pdfFiles;
    return Scaffold(
      appBar: AppBar(title: const Text('产品条款原文')),
      body: pdfs.isEmpty
          ? const Center(child: Text('未找到PDF文件', style: TextStyle(color: AppTheme.greyText)))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: pdfs.length,
              itemBuilder: (_, i) => _buildPdfCard(context, pdfs[i]),
            ),
    );
  }

  Widget _buildPdfCard(BuildContext context, PdfInfo pdf) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: AppTheme.lightGreen, borderRadius: BorderRadius.circular(8)),
          child: const Icon(Icons.picture_as_pdf, color: Colors.red, size: 28),
        ),
        title: Text(pdf.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _openPdf(context, pdf),
      ),
    );
  }

  void _openPdf(BuildContext context, PdfInfo pdf) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => _PdfReaderPage(pdf: pdf),
    ));
  }
}

class _PdfReaderPage extends StatefulWidget {
  final PdfInfo pdf;
  const _PdfReaderPage({required this.pdf});

  @override
  State<_PdfReaderPage> createState() => _PdfReaderPageState();
}

class _PdfReaderPageState extends State<_PdfReaderPage> {
  String? _filePath;
  bool _ready = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _preparePdf();
  }

  Future<void> _preparePdf() async {
    setState(() { _error = null; _ready = false; });
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/${widget.pdf.name}.pdf');
      if (!await file.exists()) {
        final data = await rootBundle.load(widget.pdf.path);
        await file.writeAsBytes(data.buffer.asUint8List());
      }
      setState(() {
        _filePath = file.path;
        _ready = true;
      });
    } catch (e) {
      setState(() { _error = e.toString(); });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.pdf.name)),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppTheme.greyText),
              const SizedBox(height: 12),
              const Text('加载失败', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.darkText)),
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(fontSize: 12, color: AppTheme.greyText), textAlign: TextAlign.center),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _preparePdf,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('重新加载'),
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGreen, foregroundColor: Colors.white),
              ),
            ],
          ),
        ),
      );
    }
    if (!_ready) {
      return const Center(child: CircularProgressIndicator());
    }
    return PDFView(
      filePath: _filePath!,
      autoSpacing: true,
      pageSnap: true,
      swipeHorizontal: true,
      enableSwipe: true,
    );
  }
}
