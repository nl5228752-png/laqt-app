import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;
import '../../data/models/saved_item_model.dart';
import '../providers/vault_providers.dart';

class ItemDetailScreen extends ConsumerWidget {
  final SavedItemModel item;

  const ItemDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formattedDate = intl.DateFormat('yyyy/MM/dd - hh:mm a').format(item.createdAt);

    return Scaffold(
      appBar: AppBar(
        title: Text(item.title ?? 'تفاصيل المحتوى'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('حذف العنصر'),
                  content: const Text('هل أنت أحدث برغبتك في حذف هذا العنصر من المخزن الموحد؟'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('إلغاء'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: const Text('حذف', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await ref.read(vaultNotifierProvider.notifier).deleteItem(item.userId, item.id);
                if (context.mounted) {
                  Navigator.pop(context);
                }
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  avatar: Icon(_getTypeIcon(item.contentType), size: 18),
                  label: Text(_getTypeLabel(item.contentType)),
                ),
                Text(
                  formattedDate,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (item.title != null && item.title!.isNotEmpty) ...[
              Text(
                item.title!,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 16),
            ],

            if (item.summary != null && item.summary!.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.blue.shade100),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.auto_awesome_rounded, color: Colors.blue, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'ملخص الذكاء الاصطناعي',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.summary!,
                      style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.black87),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            if (item.autoTags.isNotEmpty) ...[
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: item.autoTags
                    .map((tag) => Chip(
                          label: Text('# $tag'),
                          backgroundColor: Colors.grey.shade100,
                        ))
                    .toList(),
              ),
              const SizedBox(height: 20),
            ],

            const Text(
              'المحتوى الأصلي:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
              ),
              child: SelectableText(
                item.rawContent,
                style: const TextStyle(fontSize: 15, height: 1.4),
              ),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: item.rawContent));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم نسخ النص الحافظة!', textAlign: TextAlign.right),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                icon: const Icon(Icons.copy_rounded),
                label: const Text('نسخ المحتوى الأصلي'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'link':
        return Icons.link_rounded;
      case 'image':
        return Icons.image_rounded;
      case 'audio':
        return Icons.mic_rounded;
      default:
        return Icons.article_rounded;
    }
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'link':
        return 'رابط web';
      case 'image':
        return 'صورة';
      case 'audio':
        return 'صوت';
      default:
        return 'نص';
    }
  }
}
