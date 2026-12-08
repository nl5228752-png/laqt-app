import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/network/supabase_client.dart';
import '../../../../core/services/share_handler_service.dart';
import '../../data/datasources/remote/edge_function_service.dart';
import '../../data/models/saved_item_model.dart';
import '../providers/vault_providers.dart';
import 'item_detail_screen.dart';
import '../../../subscription/presentation/screens/subscription_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final EdgeFunctionService _edgeService = EdgeFunctionService();

  String? _selectedFilter;
  bool _isSemanticSearching = false;
  List<SavedItemModel>? _searchResults;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ShareHandlerService.initShareListener(context);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    ShareHandlerService.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query, String userId) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = null;
        _isSemanticSearching = false;
      });
      return;
    }

    setState(() => _isSemanticSearching = true);

    List<double>? embedding;
    try {
      embedding = await _edgeService.generateQueryEmbedding(query);
    } catch (_) {}

    final repo = ref.read(syncRepositoryProvider);
    final results = await repo.searchVault(
      userId: userId,
      query: query,
      queryEmbedding: embedding,
      contentTypeFilter: _selectedFilter,
    );

    if (mounted) {
      setState(() {
        _searchResults = results;
        _isSemanticSearching = false;
      });
    }
  }

  void _showAddDialog(String userId) {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة محتوى جديد'),
        content: TextField(
          controller: textController,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'أدخل رابطاً أو نصاً أو ملاحظة...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final text = textController.text.trim();
              if (text.isNotEmpty) {
                final isLink = text.startsWith('http://') || text.startsWith('https://');
                final newItem = SavedItemModel(
                  id: const Uuid().v4(),
                  userId: userId,
                  contentType: isLink ? 'link' : 'text',
                  rawContent: text,
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                );
                await ref.read(vaultNotifierProvider.notifier).addItem(newItem);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('حفظ في لقط'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = SupabaseService.currentUserId ?? 'guest_user';
    final vaultStream = ref.watch(vaultStreamProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('لقط ⚡'),
        actions: [
          IconButton(
            icon: const Icon(Icons.workspace_premium_rounded, color: Colors.amber),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.read(vaultNotifierProvider.notifier).refreshVault(userId);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => _performSearch(val, userId),
              decoration: InputDecoration(
                hintText: 'بحث دلالي بالمعنى في لقط (مثال: تغيير زيت المحرك)...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          _performSearch('', userId);
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildFilterChip('الكل', null),
                _buildFilterChip('روابط', 'link'),
                _buildFilterChip('نصوص', 'text'),
                _buildFilterChip('صور', 'image'),
                _buildFilterChip('صوتيات', 'audio'),
              ],
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: _isSemanticSearching
                ? const Center(child: CircularProgressIndicator())
                : _searchResults != null
                    ? _buildItemList(_searchResults!, userId)
                    : vaultStream.when(
                        data: (items) => _buildItemList(items, userId),
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (err, stack) => Center(child: Text('خطأ: $err')),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(userId),
        icon: const Icon(Icons.add_rounded),
        label: const Text('لقط جديد'),
      ),
    );
  }

  Widget _buildFilterChip(String label, String? value) {
    final isSelected = _selectedFilter == value;
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedFilter = selected ? value : null;
          });
        },
      ),
    );
  }

  Widget _buildItemList(List<SavedItemModel> items, String userId) {
    final filteredItems = _selectedFilter == null
        ? items
        : items.where((e) => e.contentType == _selectedFilter).toList();

    if (filteredItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              'لا توجد عناصر محفوظة في لقط حتى الآن',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredItems.length,
      itemBuilder: (context, index) {
        final item = filteredItems[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(_getIconForType(item.contentType), color: Theme.of(context).colorScheme.primary),
            ),
            title: Text(
              item.title ?? item.rawContent,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  item.summary ?? item.rawContent,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                ),
                if (item.autoTags.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    children: item.autoTags.take(3).map((t) => Text('#$t', style: const TextStyle(color: Colors.blue, fontSize: 11))).toList(),
                  ),
                ],
              ],
            ),
            trailing: Icon(
              item.isSynced ? Icons.cloud_done_rounded : Icons.cloud_upload_outlined,
              color: item.isSynced ? Colors.green : Colors.amber,
              size: 20,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item)),
              );
            },
          ),
        );
      },
    );
  }

  IconData _getIconForType(String type) {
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
}
