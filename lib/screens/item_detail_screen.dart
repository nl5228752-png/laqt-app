import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/saved_item.dart';

class ItemDetailScreen extends StatefulWidget {
  final SavedItem item;
  final Future<void> Function(String itemId)? onDelete;
  final Future<SavedItem> Function(SavedItem item)? onAnalyze;

  const ItemDetailScreen({
    super.key,
    required this.item,
    this.onDelete,
    this.onAnalyze,
  });

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  late SavedItem _currentItem;
  bool _isAnalyzing = false;

  @override
  void initState() {
    super.initState();
    _currentItem = widget.item;
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'video':
        return Icons.play_circle_fill_rounded;
      case 'link':
        return Icons.link_rounded;
      case 'image':
        return Icons.image_rounded;
      case 'audio':
        return Icons.mic_rounded;
      default:
        return Icons.note_alt_rounded;
    }
  }

  Color _getColorForType(String type) {
    switch (type) {
      case 'video':
        return Colors.red.shade600;
      case 'link':
        return Colors.blue.shade600;
      case 'image':
        return Colors.purple.shade600;
      case 'audio':
        return Colors.amber.shade700;
      default:
        return Colors.teal.shade600;
    }
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم نسخ $label إلى الحافظة بنجاح')),
    );
  }

  Future<void> _reanalyze() async {
    final onAnalyze = widget.onAnalyze;
    if (onAnalyze == null) return;
    setState(() => _isAnalyzing = true);
    try {
      final updatedItem = await onAnalyze(_currentItem);
      if (!mounted) return;
      setState(() {
        _currentItem = updatedItem;
        _isAnalyzing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تحليل المحتوى وحفظ النتيجة محلياً.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isAnalyzing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تعذر التحليل: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل المحتوى المحفوظ'),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy_rounded),
            tooltip: 'نسخ النص',
            onPressed: () => _copyToClipboard(_currentItem.rawContent, 'النص كامل'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
            tooltip: 'حذف العنصر',
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('حذف المحتوى'),
                  content: const Text('هل أنت تأكد من رغبتك في حذف هذا العنصر من المخزن الموحد؟'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('إلغاء'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                      onPressed: () async {
                        try {
                          await widget.onDelete?.call(_currentItem.id);
                        } catch (error) {
                          if (ctx.mounted) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(
                                content: Text('تعذر حذف العنصر محلياً: $error'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                          return;
                        }
                        Navigator.pop(ctx); // Close dialog
                        Navigator.pop(context); // Close detail screen
                      },
                      child: const Text('حذف'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: _getColorForType(_currentItem.contentType).withOpacity(0.15),
                      child: Icon(
                        _getIconForType(_currentItem.contentType),
                        color: _getColorForType(_currentItem.contentType),
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _currentItem.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(Icons.access_time_rounded, size: 14, color: Colors.grey.shade600),
                              const SizedBox(width: 4),
                              Text(
                                '${_currentItem.createdAt.year}/${_currentItem.createdAt.month}/${_currentItem.createdAt.day}',
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.green.shade200),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.offline_pin_rounded, size: 12, color: Colors.green),
                                    SizedBox(width: 4),
                                    Text('محفوظ محلياً', style: TextStyle(color: Colors.green, fontSize: 11)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            if (_currentItem.summary.trim().isEmpty &&
                widget.onAnalyze != null) ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _isAnalyzing ? null : _reanalyze,
                  icon: _isAnalyzing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_awesome_rounded),
                  label: Text(
                    _isAnalyzing
                        ? 'جارٍ التحليل بواسطة Gemini...'
                        : 'إعادة المحاولة مع Gemini',
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // AI Summary Card
            Card(
              color: primaryColor.withOpacity(0.06),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: primaryColor.withOpacity(0.2)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome_rounded, color: primaryColor),
                        const SizedBox(width: 8),
                        Text(
                          'الملخص الذكي (Gemini AI)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Text(
                      _currentItem.summary,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.6,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Tags Section
            if (_currentItem.autoTags.isNotEmpty) ...[
              const Text(
                'الوسوم والتصنيفات الذكية:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _currentItem.autoTags.map((tag) {
                  return Chip(
                    avatar: const Icon(Icons.label_rounded, size: 14),
                    label: Text('#$tag'),
                    backgroundColor: Colors.grey.shade100,
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
            ],

            // Full Content / Transcript Section
            const Text(
              'النص الكامل / المحتوى الاستخراجي:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: SelectableText(
                _currentItem.rawContent,
                style: const TextStyle(fontSize: 14, height: 1.6),
              ),
            ),
            const SizedBox(height: 24),

            // Action Button: Open Original Link if link/video
            if (_currentItem.contentType == 'link' || _currentItem.contentType == 'video')
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('فتح الرابط: ${_currentItem.rawContent}')),
                    );
                  },
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: const Text('فتح الرابط الأصلي في المتصفح'),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
