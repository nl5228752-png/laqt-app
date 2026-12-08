import 'package:flutter/material.dart';
import '../models/saved_item.dart';
import '../widgets/add_content_sheet.dart';
import 'item_detail_screen.dart';
import 'subscription_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedFilter;
  String _searchQuery = '';

  // Realistic Arabic initial items (Stored locally)
  late List<SavedItem> _items;

  @override
  void initState() {
    super.initState();
    _items = [
      SavedItem(
        id: '1',
        title: 'شرح طريقة تغيير زيت محرك السيارة ودورة التبريد',
        rawContent: 'https://youtube.com/watch?v=car_maintenance_101',
        summary: 'فيديو تعليمي يوضح الخطوات العملية لتغيير زيت المحرك، وفحص مستوى الفلتر ودورة مائيات التبريد لمنع الحرارة.',
        contentType: 'video',
        autoTags: ['صيانة', 'سيارات', 'زيت', 'فيديو'],
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        isSynced: true,
      ),
      SavedItem(
        id: '2',
        title: 'وصفة تحضير القهوة اليمني المعتقة بالهيل والهيل البني',
        rawContent: 'المقادير: 2 معلقة بن قشر، هيل مطحون، زنجبيل طازج، ماء غالي. يترك على نار هادئة 10 دقائق.',
        summary: 'ملاحظة تحضير القهوة القشرية التقليدية مع إضافة الهيل والزنجبيل لتحسين المذاق والنكهة الأصيلة.',
        contentType: 'note',
        autoTags: ['وصفة', 'قهوة', 'يمني', 'تراث'],
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        isSynced: true,
      ),
      SavedItem(
        id: '3',
        title: 'دليل شامل لأفضل ممارسات إدارة وتطوير تطبيقات البرمجة',
        rawContent: 'https://developer.android.com/modern-android-development',
        summary: 'مقالة تتضمن أفضل المعايير الحديثة في هندسة البرمجيات، إدارة قاعدة البيانات المحلية Offline-First، وتقليل استهلاك الذاكرة.',
        contentType: 'link',
        autoTags: ['برمجة', 'أندرويد', 'مقالة', 'تقنية'],
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        isSynced: true,
      ),
      SavedItem(
        id: '4',
        title: 'ملاحظة صوتية: أفكار وتوصيات اجتماعات المشروع الجديد',
        rawContent: 'تسجيل صوتي مفرّغ: التوصية الأولى التركيز على تحسين سرعة الأداء، التوصية الثانية تفعيل محرك البحث بالمعنى.',
        summary: 'تفريغ صوتي ذكي يستعرض أهم القرارات المتفق عليها في اجتماع خطة تطوير النظم السحابية.',
        contentType: 'audio',
        autoTags: ['صوت', 'اجتماع', 'تفريغ', 'أفكار'],
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        isSynced: true,
      ),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _addItem(SavedItem newItem) {
    setState(() {
      _items.insert(0, newItem);
    });
  }

  void _deleteItem(String id) {
    setState(() {
      _items.removeWhere((item) => item.id == id);
    });
  }

  List<SavedItem> get _filteredItems {
    return _items.where((item) {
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

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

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
                MaterialPageRoute(builder: (_) => SettingsScreen(currentItems: _items)),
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
            child: _filteredItems.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: _filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = _filteredItems[index];
                      return _buildItemCard(item);
                    },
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
