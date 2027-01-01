import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:read_pdf_text/read_pdf_text.dart';
import 'package:flutter/material.dart';

import '../widgets/studymate_logo.dart';
import 'quiz_generation_screen.dart';

class QuizConfigurationScreen extends StatefulWidget {
  final String subjectCode;
  final String subjectName;

  const QuizConfigurationScreen({
    super.key,
    required this.subjectCode,
    required this.subjectName,
  });

  @override
  State<QuizConfigurationScreen> createState() =>
      _QuizConfigurationScreenState();
}

class _QuizConfigurationScreenState extends State<QuizConfigurationScreen> {
  static const Color primary = Color(0xFF7656D6);
  static const Color background = Color(0xFFF8F6FF);
  static const Color darkText = Color(0xFF292342);
  static const int maxPdfSize = 15 * 1024 * 1024;

  final TextEditingController _notesController = TextEditingController();

  String selectedSource = 'general';
  String selectedDifficulty = 'Mixed';
  int selectedQuestionCount = 10;
  PlatformFile? _selectedPdf;
  Uint8List? _selectedPdfBytes;
  String? _extractedPdfText;
  bool _isPickingPdf = false;
  bool _isExtractingPdf = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickPdf() async {
    if (_isPickingPdf) return;

    setState(() => _isPickingPdf = true);

    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (file == null) return;

      final fileSize = await file.length();
      if (fileSize == null || fileSize == 0) {
        _showMessage('Unable to read this PDF. Please choose another file.');
        return;
      }

      if (fileSize > maxPdfSize) {
        _showMessage('Please choose a PDF smaller than 15 MB.');
        return;
      }

      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        _showMessage('This PDF appears to be empty. Please choose another file.');
        return;
      }

      if (!mounted) return;
      setState(() {
        _selectedPdf = file;
        _selectedPdfBytes = bytes;
        _extractedPdfText = null;
      });
    } catch (e) {
      _showMessage('Could not open the selected PDF. Please try again.');
    } finally {
      if (mounted) setState(() => _isPickingPdf = false);
    }
  }

  void _removePdf() {
    setState(() {
      _selectedPdf = null;
      _selectedPdfBytes = null;
      _extractedPdfText = null;
    });
  }

  Future<void> _extractPdfText() async {
    if (_selectedPdf == null) return;

    final path = _selectedPdf!.path;
    if (path == null || path.isEmpty) {
      _showMessage('Unable to access this PDF file. Please select it again.');
      return;
    }

    setState(() => _isExtractingPdf = true);

    try {
      final text = await ReadPdfText.getPDFtext(path);
      if (!mounted) return;

      final cleanedText = text.trim();
      if (cleanedText.isEmpty) {
        setState(() => _extractedPdfText = null);
        _showMessage(
          'No selectable text was found. This may be a scanned PDF and may require OCR.',
        );
        return;
      }

      setState(() => _extractedPdfText = cleanedText);
      _showMessage('Successfully extracted ${cleanedText.length} characters.');
    } catch (e) {
      _showMessage('Could not extract text from this PDF. Please try another file.');
    } finally {
      if (mounted) setState(() => _isExtractingPdf = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  void _continue() {
    String? studyContent;
    String? pdfFileName;

    if (selectedSource == 'text') {
      studyContent = _notesController.text.trim();

      if (studyContent.isEmpty) {
        _showMessage('Please enter or paste your study notes first.');
        return;
      }

      if (studyContent.length < 30) {
        _showMessage('Please provide a little more detail in your notes.');
        return;
      }
    } else if (selectedSource == 'pdf') {
      if (_selectedPdf == null || _selectedPdfBytes == null) {
        _showMessage('Please select a PDF file first.');
        return;
      }

      if (_extractedPdfText == null || _extractedPdfText!.trim().isEmpty) {
        _showMessage('Please extract the text from your PDF first.');
        return;
      }

      studyContent = _extractedPdfText!.trim();
      pdfFileName = _selectedPdf!.name;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuizGenerationScreen(
          subjectCode: widget.subjectCode,
          subjectName: widget.subjectName,
          source: selectedSource,
          difficulty: selectedDifficulty,
          questionCount: selectedQuestionCount,
          studyContent: studyContent,
          pdfFileName: pdfFileName,
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _sourceCard({
    required String value,
    required String title,
    required String description,
    required IconData icon,
  }) {
    final isSelected = selectedSource == value;

    return GestureDetector(
      onTap: () => setState(() => selectedSource = value),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? primary : const Color(0xFFE3DDF5),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: const Color(0xFFEEE9FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: darkText,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: isSelected ? primary : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _choiceChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: const Color(0xFFEEE9FF),
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? primary : darkText,
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
      ),
      side: BorderSide(
        color: selected ? primary : const Color(0xFFE3DDF5),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _notesInput() {
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3DDF5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Study Notes',
            style: TextStyle(
              color: darkText,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Paste or type the notes you want to use for your quiz.',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notesController,
            minLines: 7,
            maxLines: 12,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'Start typing or paste your study notes here...',
              hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
              filled: true,
              fillColor: background,
              contentPadding: const EdgeInsets.all(13),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE3DDF5)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE3DDF5)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: primary, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, size: 15, color: primary),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'For better quiz questions, include the important topics and explanations from your notes.',
                  style: TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pdfInput() {
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3DDF5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Upload Your PDF Notes',
            style: TextStyle(
              color: darkText,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Choose lecture slides or study notes in PDF format. Maximum file size: 15 MB.',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 13),
          if (_selectedPdf == null)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _isPickingPdf ? null : _pickPdf,
                icon: _isPickingPdf
                    ? const SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: primary,
                  ),
                )
                    : const Icon(Icons.upload_file_rounded),
                label: Text(_isPickingPdf ? 'Opening files...' : 'Choose PDF'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primary,
                  side: const BorderSide(color: primary),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEEE9FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.picture_as_pdf_rounded,
                    color: Color(0xFFE05A66),
                    size: 30,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedPdf!.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: darkText,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _formatFileSize(_selectedPdfBytes!.length),
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _removePdf,
                    tooltip: 'Remove PDF',
                    icon: const Icon(Icons.close_rounded, color: Colors.grey),
                  ),
                ],
              ),
            ),
          if (_selectedPdf != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isExtractingPdf ? null : _extractPdfText,
                icon: _isExtractingPdf
                    ? const SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.text_snippet_rounded),
                label: Text(
                  _isExtractingPdf ? 'Extracting text...' : 'Extract PDF Text',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            if (_extractedPdfText != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEE9FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            color: Colors.green, size: 17),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Text extracted • ${_extractedPdfText!.length} characters',
                            style: const TextStyle(
                              color: darkText,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _extractedPdfText!.length > 400
                          ? '${_extractedPdfText!.substring(0, 400)}...'
                          : _extractedPdfText!,
                      maxLines: 6,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: darkText,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: darkText),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Quiz Configuration',
          style: TextStyle(color: darkText, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const Center(child: StudyMateLogo(size: 58)),
            const SizedBox(height: 17),
            const Text(
              'Customise Your Quiz',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: darkText,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              '${widget.subjectCode.isEmpty ? '' : '${widget.subjectCode} • '}${widget.subjectName}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 25),
            _sectionTitle(
              '1. Choose Quiz Source',
              'Decide what material should be used to prepare questions.',
            ),
            _sourceCard(
              value: 'general',
              title: 'General Quiz',
              description: 'Questions based on the selected subject.',
              icon: Icons.auto_stories_rounded,
            ),
            const SizedBox(height: 10),
            _sourceCard(
              value: 'pdf',
              title: 'Upload PDF Notes',
              description: 'Use your lecture slides or PDF study notes.',
              icon: Icons.picture_as_pdf_rounded,
            ),
            if (selectedSource == 'pdf') _pdfInput(),
            const SizedBox(height: 10),
            _sourceCard(
              value: 'text',
              title: 'Enter Notes',
              description: 'Paste or type your own study materials.',
              icon: Icons.edit_note_rounded,
            ),
            if (selectedSource == 'text') _notesInput(),
            const SizedBox(height: 25),
            _sectionTitle(
              '2. Select Difficulty',
              'Choose how challenging the questions should be.',
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['Easy', 'Medium', 'Hard', 'Mixed']
                  .map(
                    (level) => _choiceChip(
                  label: level,
                  selected: selectedDifficulty == level,
                  onTap: () => setState(() => selectedDifficulty = level),
                ),
              )
                  .toList(),
            ),
            const SizedBox(height: 25),
            _sectionTitle(
              '3. Number of Questions',
              'Choose how many questions you want to answer.',
            ),
            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: [5, 10, 15, 20]
                  .map(
                    (count) => _choiceChip(
                  label: '$count Questions',
                  selected: selectedQuestionCount == count,
                  onTap: () =>
                      setState(() => selectedQuestionCount = count),
                ),
              )
                  .toList(),
            ),
            const SizedBox(height: 28),
            SizedBox(
              height: 53,
              child: ElevatedButton(
                onPressed: _continue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  'Continue',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
