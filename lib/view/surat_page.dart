import 'package:flutter/material.dart';
import 'package:muslim_app/repository/surat_repository.dart';
import 'package:muslim_app/view/surat_detail_page.dart';
import 'package:muslim_app/viewmodel/surat_detail_view_model.dart';
import 'package:provider/provider.dart';
import '../viewmodel/surat_view_model.dart';

class SuratPage extends StatefulWidget {
  const SuratPage({super.key});

  @override
  State<SuratPage> createState() => _SuratPageState();
}

class _SuratPageState extends State<SuratPage> with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  late TabController _tabController;
  int _selectedTabIndex = 0;

  static const Color _primary = Color(0xFF1A4A6E);
  static const Color _secondary = Color(0xFF2166A0);
  static const Color _accent = Color(0xFF2D7FC4);
  static const Color _bg = Color(0xFFF0F4F8);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _selectedTabIndex = _tabController.index);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SuratViewModel>().fetchSuratList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    await context.read<SuratViewModel>().fetchSuratList();
  }

  List<dynamic> _getFilteredList(List<dynamic> list) {
    if (_searchQuery.isEmpty) return list;
    final q = _searchQuery.toLowerCase();
    return list.where((s) {
      return (s.namaLatin?.toString().toLowerCase() ?? '').contains(q) ||
          (s.nama?.toString().toLowerCase() ?? '').contains(q) ||
          (s.arti?.toString().toLowerCase() ?? '').contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final suratVM = context.watch<SuratViewModel>();
    final allList = suratVM.suratList ?? [];
    final filteredAll = _getFilteredList(allList);

    return Scaffold(
      backgroundColor: _bg,
      resizeToAvoidBottomInset: false,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshData,
              color: _primary,
              backgroundColor: Colors.white,
              strokeWidth: 2.5,
              child: Builder(builder: (context) {
                if (suratVM.isLoading && suratVM.suratList.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(color: _primary),
                  );
                }
                if (suratVM.error != null && suratVM.suratList.isEmpty) {
                  return _buildErrorState(suratVM);
                }

                final displayList = filteredAll;

                if (displayList.isEmpty) return _buildEmptyState();

                // index 1 = Juz view
                if (_selectedTabIndex == 1) {
                  return _buildJuzView(displayList);
                }

                return ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  itemCount: displayList.length,
                  physics: const AlwaysScrollableScrollPhysics(),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  itemBuilder: (context, i) {
                    return Padding(
                      padding: EdgeInsets.only(
                          bottom: i == displayList.length - 1 ? 0 : 10),
                      child: _buildSuratCard(displayList[i]),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_primary, _secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white, size: 18),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Text(
                      "Al-Qur'an",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // "Terakhir Dibaca" mini card
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _accent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.menu_book_rounded,
                          color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Terakhir Dibaca',
                          style:
                              TextStyle(color: Colors.white60, fontSize: 11),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Al-Fatihah · Ayat 1',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Lanjut',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Search bar
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 14),
                    Icon(Icons.search_rounded,
                        color: _primary.withOpacity(0.6), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Cari surat...',
                          hintStyle: TextStyle(
                              color: Colors.grey.shade400, fontSize: 14),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                        ),
                        style:
                            const TextStyle(color: _primary, fontSize: 14),
                        onChanged: (v) => setState(() => _searchQuery = v),
                      ),
                    ),
                    if (_searchQuery.isNotEmpty)
                      GestureDetector(
                        onTap: () => setState(() {
                          _searchController.clear();
                          _searchQuery = '';
                        }),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Icon(Icons.close_rounded,
                              color: Colors.grey.shade400, size: 18),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Tab bar — Surah & Juz
              Container(
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    color: Colors.white,
                  ),
                  labelColor: _primary,
                  unselectedLabelColor: Colors.white,
                  labelStyle: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600),
                  unselectedLabelStyle: const TextStyle(fontSize: 12),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  tabs: const [
                    Tab(text: 'Surah'),
                    Tab(text: 'Juz'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // FIX: Renamed dari _buildBookmarkView -> _buildJuzView agar jelas
  Widget _buildJuzView(List<dynamic> list) {
    final Map<int, List<dynamic>> juzMap = {};
    for (var s in list) {
      final juz = _getJuzFromSurat(s.nomor as int);
      juzMap.putIfAbsent(juz, () => []).add(s);
    }
    final sortedJuz = juzMap.keys.toList()..sort();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      itemCount: sortedJuz.length,
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemBuilder: (context, i) {
        final juz = sortedJuz[i];
        final surats = juzMap[juz]!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              // FIX: hapus const karena ada variabel i
              padding: EdgeInsets.only(bottom: 8, top: i == 0 ? 0 : 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: _primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Juz $juz',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            ...surats.asMap().entries.map((e) => Padding(
                  padding: EdgeInsets.only(
                      bottom: e.key == surats.length - 1 ? 0 : 10),
                  child: _buildSuratCard(e.value),
                )),
          ],
        );
      },
    );
  }

  // FIX: Perbaiki logic duplikat (nomor <= 2 muncul dua kali, juz 2 tidak pernah tercapai)
  int _getJuzFromSurat(int nomor) {
    if (nomor == 1) return 1;
    if (nomor == 2) return 2;
    if (nomor <= 4) return 3;
    if (nomor == 5) return 4;  // sebagian; approx
    if (nomor == 6) return 5;
    if (nomor == 7) return 6;
    if (nomor <= 9) return 7;
    if (nomor <= 11) return 8;
    if (nomor == 12) return 9;
    if (nomor <= 14) return 10;
    if (nomor <= 16) return 11;
    if (nomor == 17) return 12;
    if (nomor <= 19) return 13;
    if (nomor <= 21) return 14;
    if (nomor <= 23) return 15;
    if (nomor <= 25) return 16;
    if (nomor <= 27) return 17;
    if (nomor <= 29) return 18;
    if (nomor <= 33) return 19;
    if (nomor <= 36) return 20;
    if (nomor <= 38) return 21;
    if (nomor <= 41) return 22;
    if (nomor <= 45) return 23;
    if (nomor <= 49) return 24;
    if (nomor <= 51) return 25;
    if (nomor <= 53) return 26;
    if (nomor <= 57) return 27;
    if (nomor <= 67) return 28;
    if (nomor <= 77) return 29;
    return 30;
  }

  Widget _buildSuratCard(dynamic surat) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MultiProvider(
              providers: [
                Provider<SuratRepository>(create: (_) => SuratRepository()),
                ChangeNotifierProvider<SuratDetailViewModel>(
                  create: (ctx) =>
                      SuratDetailViewModel(ctx.read<SuratRepository>()),
                ),
              ],
              child: SuratDetailPage(
                  nomor: surat.nomor, namaLatin: surat.namaLatin),
            ),
          ),
        ),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFDDE8F3)),
          ),
          child: Row(
            children: [
              // Nomor
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_primary, _secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    '${surat.nomor}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          surat.namaLatin ?? '',
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: _primary),
                        ),
                        Text(
                          surat.nama ?? '',
                          style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey.shade500,
                              fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _infoChip(Icons.location_on_outlined,
                            surat.tempatTurun ?? ''),
                        const SizedBox(width: 6),
                        _infoChip(Icons.format_list_numbered_rounded,
                            '${surat.jumlahAyat} Ayat'),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _infoChip(
                              Icons.translate_rounded, surat.arti ?? '',
                              expand: true),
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
    );
  }

  Widget _infoChip(IconData icon, String label, {bool expand = false}) {
    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      children: [
        Icon(icon, size: 11, color: _primary.withOpacity(0.6)),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            label,
            style: TextStyle(
                fontSize: 10,
                color: _primary.withOpacity(0.8),
                fontWeight: FontWeight.w500),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F1FB),
        borderRadius: BorderRadius.circular(8),
      ),
      child: child,
    );
  }

  Widget _buildErrorState(SuratViewModel vm) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
                color: Color(0xFFFFEBEE), shape: BoxShape.circle),
            child: const Icon(Icons.error_outline_rounded,
                color: Colors.red, size: 46),
          ),
          const SizedBox(height: 16),
          Text(vm.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.red)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: vm.fetchSuratList,
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              padding:
                  const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
            ),
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Color(0xFFE6F1FB),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: _primary,
              size: 46,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty
                ? 'Surat "$_searchQuery" tidak ditemukan'
                : 'Belum ada data surat',
            style: const TextStyle(fontSize: 14, color: Color(0xFF1A4A6E)),
            textAlign: TextAlign.center,
          ),
          if (_searchQuery.isNotEmpty) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => setState(() {
                _searchController.clear();
                _searchQuery = '';
              }),
              style: TextButton.styleFrom(foregroundColor: _primary),
              child: const Text('Reset Pencarian'),
            ),
          ],
        ],
      ),
    );
  }
}