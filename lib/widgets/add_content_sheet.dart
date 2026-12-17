import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/saved_item.dart';

class AddContentSheet extends StatefulWidget {
  final Future<String> Function(SavedItem item) onItemAdded;

  const AddContentSheet({super.key, required this.onItemAdded});

  static void show(
    BuildContext context, {
    required Future<String> Function(SavedItem item) onItemAdded,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: AddContentSheet(onItemAdded: onItemAdded),
      ),
    );
  }

  @override
  State<AddContentSheet> createState() => _AddContentSheetState();
}

class _AddContentSheetState extends State<AddContentSheet> {
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  String _selectedType = 'link';
  bool _isProcessing = false;

  @override
  void dispose() {
    _contentController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  void _handleSave() async {
    final rawText = _contentController.text.trim();
    if (rawText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال الرابط أو النص أولاً')),
      );
      return;
    }

    setState(() => _isProcessing = true);

    String generatedTitle = _titleController.text.trim();
    if (generatedTitle.isEmpty) {
      if (_selectedType == 'link' || _selectedType == 'video') {
        generatedTitle = 'محتوى مقتطع: ${rawText.length > 30 ? rawText.substring(0, 30) : rawText}';
      } else {
        generatedTitle = rawText.split('\n').first;
      }
    }

    final newItem = SavedItem(
      id: const Uuid().v4(),
      title: generatedTitle,
      rawContent: rawText,
      summary: '',
      contentType: _selectedType,
      autoTags: const [],
      createdAt: DateTime.now(),
      isSynced: false,
    );

    late final String statusMessage;
    try {
      statusMessage = await widget.onItemAdded(newItem);
    } catch (error) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تعذر حفظ العنصر محلياً: $error'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(statusMessage),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.flash_on_rounded, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'لقط جديد إلى المخزن الموحد',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTypeChip('رابط', 'link', Icons.link_rounded),
                _buildTypeChip('فيديو', 'video', Icons.play_circle_fill_rounded),
                _buildTypeChip('ملاحظة', 'note', Icons.note_alt_rounded),
                _buildTypeChip('صورة', 'image', Icons.image_rounded),
                _buildTypeChip('صوت', 'audio', Icons.mic_rounded),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              hintText: 'عنوان تعريفي (اختياري)',
              prefixIcon: Icon(Icons.title_rounded),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _contentController,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'ألصق الرابط أو انسخ النص أو اكتب الملاحظة هنا...',
              prefixIcon: Icon(Icons.paste_rounded),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'عند الضغط على التحليل، يُرسل النص إلى Google Gemini. إذا لم يكن المفتاح محفوظاً، سيُحفظ المحتوى محلياً فقط.',
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _isProcessing ? null : _handleSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: _isProcessing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome_rounded),
              label: Text(
                _isProcessing
                    ? 'جارٍ الحفظ والتحليل...'
                    : 'حفظ وتحليل بـ Gemini ⚡',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeChip(String label, String value, IconData icon) {
    final isSelected = _selectedType == value;
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: FilterChip(
        avatar: Icon(icon, size: 18, color: isSelected ? Colors.white : primary),
        label: Text(label),
        selected: isSelected,
        selectedColor: primary,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        onSelected: (bool selected) {
          if (selected) {
            setState(() => _selectedType = value);
          }
        },
      ),
    );
  }
}
