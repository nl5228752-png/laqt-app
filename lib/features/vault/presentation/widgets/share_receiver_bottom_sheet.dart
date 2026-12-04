import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/network/supabase_client.dart';
import '../../data/models/saved_item_model.dart';
import '../providers/vault_providers.dart';

class ShareReceiverBottomSheet extends ConsumerStatefulWidget {
  final String rawContent;
  final String contentType;
  final String? mediaPath;

  const ShareReceiverBottomSheet({
    super.key,
    required this.rawContent,
    required this.contentType,
    this.mediaPath,
  });

  static Future<void> show(
    BuildContext context, {
    required String rawContent,
    required String contentType,
    String? mediaPath,
  }) async {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ShareReceiverBottomSheet(
        rawContent: rawContent,
        contentType: contentType,
        mediaPath: mediaPath,
      ),
    );
  }

  @override
  ConsumerState<ShareReceiverBottomSheet> createState() => _ShareReceiverBottomSheetState();
}

class _ShareReceiverBottomSheetState extends ConsumerState<ShareReceiverBottomSheet> {
  late TextEditingController _textController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.rawContent);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  IconData _getTypeIcon() {
    switch (widget.contentType) {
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

  String _getTypeLabel() {
    switch (widget.contentType) {
      case 'link':
        return 'رابط مشارك';
      case 'image':
        return 'صورة مشاركة';
      case 'audio':
        return 'تسجيل صوتي';
      default:
        return 'نص مشارك';
    }
  }

  Future<void> _handleSave() async {
    setState(() => _isSaving = true);
    final userId = SupabaseService.currentUserId ?? 'guest_user';

    final newItem = SavedItemModel(
      id: const Uuid().v4(),
      userId: userId,
      contentType: widget.contentType,
      rawContent: _textController.text.trim(),
      mediaUrl: widget.mediaPath,
      isSynced: false,
      isPendingAi: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await ref.read(syncRepositoryProvider).saveItem(newItem);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم الحفظ بنجاح في تطبيق لقط ⚡', textAlign: TextAlign.right),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
              CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(_getTypeIcon(), color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(width: 12),
              Text(
                _getTypeLabel(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _textController,
            maxLines: 4,
            minLines: 1,
            textDirection: TextDirection.rtl,
            decoration: InputDecoration(
              hintText: 'المحتوى المشارك...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _isSaving ? null : _handleSave,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_done_rounded),
            label: Text(
              _isSaving ? 'جاري الحفظ...' : 'لقط وحفظ فوراً ⚡',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
