import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import 'meal_detail.dart';

class HomeScreen extends StatefulWidget {
  final String appBarTitle;
  const HomeScreen({super.key, required this.appBarTitle});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Meal>> _futureMeals;
  Set<String>? _expanded;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  ScrollController? _scrollController;
  bool _showScrollToTop = false;

  @override
  void initState() {
    super.initState();
    _expanded = {};
    _loadMeals();
    _scrollController = ScrollController()
      ..addListener(() {
        final show =
            _scrollController?.hasClients == true &&
            (_scrollController?.offset ?? 0) > 300;
        if (show != _showScrollToTop) {
          setState(() {
            _showScrollToTop = show;
          });
        }
      });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController?.dispose();
    super.dispose();
  }

  void _loadMeals() {
    _futureMeals = ApiService.fetchMeals();
  }

  Future<void> _refresh() async {
    setState(() {
      _futureMeals = ApiService.fetchMeals();
    });
    try {
      await _futureMeals;
    } catch (_) {}
  }

  String _truncate(String s, [int max = 120]) {
    if (s.length <= max) return s;
    return s.substring(0, max - 3) + '...';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Thực đơn',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(
              widget.appBarTitle,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Tìm kiếm món ăn, thể loại hoặc vùng',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onChanged: (v) => setState(() {
                _query = v.trim();
              }),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: _futureMeals,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text('Đang tải danh sách món ăn'),
                      ],
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Không thể tải dữ liệu. Vui lòng thử lại',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _loadMeals();
                              });
                            },
                            child: const Text('Thử lại'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final allMeals = snapshot.data ?? [];
                final q = _query.toLowerCase();
                final meals = q.isEmpty
                    ? allMeals
                    : allMeals.where((m) {
                        return m.name.toLowerCase().contains(q) ||
                            m.category.toLowerCase().contains(q) ||
                            m.area.toLowerCase().contains(q);
                      }).toList();

                if (meals.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Không có món ăn để hiển thị.'),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () => setState(_loadMeals),
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(12),
                    itemCount: meals.length,
                    itemBuilder: (context, index) {
                      final m = meals[index];
                      final isExpanded = (_expanded?.contains(m.id) ?? false);
                      final hasLongText = m.instructions.length > 120;

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: InkWell(
                          onTap: () async {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => MealDetailScreen(meal: m),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: [
                                Container(
                                  width: 120,
                                  height: 120,
                                  color: Colors.grey[200],
                                  child: m.thumbnail.isNotEmpty
                                      ? Image.network(
                                          m.thumbnail,
                                          fit: BoxFit.cover,
                                        )
                                      : const SizedBox.shrink(),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '${m.category} • ${m.area}',
                                        style: const TextStyle(
                                          color: Colors.black54,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        isExpanded
                                            ? m.instructions
                                            : _truncate(m.instructions, 120),
                                        style: const TextStyle(fontSize: 13),
                                        maxLines: isExpanded ? null : 3,
                                        overflow: isExpanded
                                            ? TextOverflow.visible
                                            : TextOverflow.ellipsis,
                                      ),
                                      if (hasLongText)
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: TextButton(
                                            onPressed: () => setState(() {
                                              _expanded ??= {};
                                              if (isExpanded) {
                                                _expanded!.remove(m.id);
                                              } else {
                                                _expanded!.add(m.id);
                                              }
                                            }),
                                            child: Text(
                                              isExpanded
                                                  ? 'Thu gọn'
                                                  : 'Xem thêm',
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: _showScrollToTop
          ? FloatingActionButton(
              onPressed: () {
                _scrollController?.animateTo(
                  0,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOut,
                );
              },
              child: const Icon(Icons.arrow_upward),
            )
          : null,
    );
  }
}
