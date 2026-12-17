import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/vault/data/models/saved_item_model.dart';
import '../features/vault/presentation/providers/vault_providers.dart';
import '../models/saved_item.dart';
import '../services/gemini_api_key.dart';
import '../services/gemini_service.dart';
import '../widgets/add_content_sheet.dart';
import 'item_detail_screen.dart';
import 'subscription_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedFilter;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<String> _addItem(SavedItem newItem) async {
    final now = DateTime.now();
    final database = ref.read(appDatabaseProvider);
    final localItem = SavedItemModel(
      id: newItem.id,
      userId: 'guest_user',
      title: newItem.title,
      rawContent: newItem.rawContent,
      summary: '',
      contentType: newItem.contentType,
      autoTags: const [],
      mediaUrl: newItem.mediaUrl,
      isSynced: false,
      isPendingAi: true,
      createdAt: newItem.createdAt,
      updatedAt: now,
    );

    await database.insertOrUpdateItem(localItem.toDriftCompanion());

    try {
      if (!GeminiApiKey.isConfigured) {
        return 'تم الحفظ محلياً. نسخة التطبيق هذه غير مهيأة للاتصال بـ Gemini.';
      }

      final analysis = await GeminiService().summarize(
        apiKey: GeminiApiKey.value,
        contentType: newItem.contentType,
        content: newItem.rawContent,
        title: newItem.title,
      );
      final analyzedItem = SavedItemModel(
        id: localItem.id,
        userId: localItem.userId,
        title: analysis.title.isEmpty ? localItem.title : analysis.title,
        rawContent: localItem.rawContent,
        summary: analysis.summary,
        contentType: localItem.contentType,
        autoTags: analysis.tags,
        mediaUrl: localItem.mediaUrl,
        isSynced: false,
        isPendingAi: false,
        createdAt: localItem.createdAt,
        updatedAt: DateTime.now(),
      );
      await database.insertOrUpdateItem(analyzedItem.toDriftCompanion());
      return 'حُفظ العنصر محلياً وأُنشئ ملخصه ووسومه بواسطة Gemini.';
    } on GeminiException catch (error) {
      return 'حُفظ العنصر محلياً، لكن تعذّر تحليل المحتوى: ${error.message}';
    } catch (error) {
      return 'حُفظ العنصر محلياً، لكن تعذّر تحليل المحتوى: $error';
    }
  }

  Future<void> _deleteItem(String id) async {
    await ref.read(appDatabaseProvider).deleteItem(id);
  }

  Future<SavedItem> _reanalyzeItem(SavedItem item) async {
    if (!GeminiApiKey.isConfigured) {
      throw const GeminiException(
        'مفتاح Gemini غير مضبوط في نسخة التطبيق الحالية.',
      );
    }

    final analysis = await GeminiService().summarize(
      apiKey: GeminiApiKey.value,
      contentType: item.contentType,
      content: item.rawContent,
      title: item.title,
    );
    final updatedItem = item.copyWith(
      title: analysis.title.isEmpty ? item.title : analysis.title,
      summary: analysis.summary,
      autoTags: analysis.tags,
      isSynced: false,
    );
    final database = ref.read(appDatabaseProvider);
    final now = DateTime.now();
    await database.insertOrUpdateItem(
      SavedItemModel(
        id: updatedItem.id,
        userId: 'guest_user',
        title: updatedItem.title,
        rawContent: updatedItem.rawContent,
        summary: updatedItem.summary,
        contentType: updatedItem.contentType,
        autoTags: updatedItem.autoTags,
        mediaUrl: updatedItem.mediaUrl,
        isSynced: false,
        isPendingAi: false,
        createdAt: updatedItem.createdAt,
        updatedAt: now,
      ).toDriftCompanion(),
    );
    return updatedItem;
  }

  List<SavedItem> _filteredItems(List<SavedItem> items) {
    return items.where((item) {
      final matchesFilter = _selectedFilter == null || item.contentType == _selectedFilter;
      final query = _searchQuery.trim().toLowerCase();
      if (query.isEmpty) return matchesFilter;

      final matchesQuery = item.title.toLowerCase().contains(query) ||
          item.summary.toLowerCase().contains(query) ||
          item.rawContent.toLowerCase().contains(query) ||
          item.autoTags.any((t) => t.toLowerCase().contains(query));

      return matchesFilter && matchesQuery;
    }).toList();
  }

  SavedItem _toSavedItem(SavedItemModel item) {
    return SavedItem(
      id: item.id,
      title: item.title ?? item.rawContent,
      rawContent: item.rawContent,
      summary: item.summary ?? '',
      contentType: item.contentType,
      autoTags: item.autoTags,
      createdAt: item.createdAt,
      isSynced: item.isSynced,
      mediaUrl: item.mediaUrl,
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    const userId = 'guest_user';
    final vaultStream = ref.watch(localVaultStreamProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inventory_2_rounded, color: Color(0xFF6366F1)),
            SizedBox(width: 8),
            Text('المخزن الموحد (لقط ⚡)'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.blueGrey, size: 26),
            tooltip: 'إدارة التخزين و Google Drive',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(
                    database: ref.read(appDatabaseProvider),
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.workspace_premium_rounded, color: Colors.amber, size: 26),
            tooltip: 'الباقات والاشتراكات',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
              );
            },
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          // Smart Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'ابحث بالمعنى.. مثلاً: فيديو صيانة السيارات',
                prefixIcon: Icon(Icons.search_rounded, color: primaryColor),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Theme.of(context).cardColor,
              ),
            ),
          ),

          // Quick Filter Chips Bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                _buildFilterChip('الكل', null),
                _buildFilterChip('روابط', 'link'),
                _buildFilterChip('فيديوهات', 'video'),
                _buildFilterChip('ملاحظات', 'note'),
                _buildFilterChip('صور', 'image'),
                _buildFilterChip('صوتيات', 'audio'),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Item List
          Expanded(
            child: vaultStream.when(
              data: (rows) {
                final items = _filteredItems(rows.map(_toSavedItem).toList());
                if (items.isEmpty) return _buildEmptyState();
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: items.length,
                  itemBuilder: (context, index) => _buildItemCard(items[index]),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: Text('تعذر تحميل العناصر المحفوظة: $error'),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          AddContentSheet.show(
            context,
            onItemAdded: _addItem,
          );
        },
        icon: const Icon(Icons.add_rounded, size: 26),
        label: const Text(
          'لقط جديد',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String? value) {
    final isSelected = _selectedFilter == value;
    final primary = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: primary,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        onSelected: (selected) {
          setState(() {
            _selectedFilter = selected ? value : null;
          });
        },
      ),
    );
  }

  Widget _buildItemCard(SavedItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ItemDetailScreen(
                item: item,
                onDelete: _deleteItem,
                onAnalyze: _reanalyzeItem,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: _getColorForType(item.contentType).withOpacity(0.12),
                child: Icon(
                  _getIconForType(item.contentType),
                  color: _getColorForType(item.contentType),
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.offline_pin_rounded,
                          color: Colors.green,
                          size: 18,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      children: item.autoTags.map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.indigo.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '#$tag',
                            style: TextStyle(color: Colors.indigo.shade700, fontSize: 11),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 72, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'لا توجد عناصر محفوظة في المخزن الموحد',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'اضغط على زر (+ لقط جديد) لإضافة روابط، فيديوهات أو ملاحظات',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
          ),
        ],
      ),
    );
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
}
