import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/media_item.dart';
import '../services/vodu_api.dart';
import '../theme/app_theme.dart';
import '../widgets/media_card.dart';
import 'player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.api});
  final VoduApi api;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  late Future<List<MediaItem>> _home;
  final _search = TextEditingController();

  static final _demo = <MediaItem>[
    MediaItem.demo(title: 'The Last Horizon', image: 'https://images.unsplash.com/photo-1440404653325-ab127d49adc1?w=700', year: '2025', rating: '8.8'),
    MediaItem.demo(title: 'Neon District', image: 'https://images.unsplash.com/photo-1519608487953-e999c86e7455?w=700', year: '2024', rating: '8.2'),
    MediaItem.demo(title: 'Silent Empire', image: 'https://images.unsplash.com/photo-1489599849927-2ee91c4a9?auto=format&w=700', year: '2025', rating: '9.0'),
    MediaItem.demo(title: 'Beyond The Deep', image: 'https://images.unsplash.com/photo-1518837695005-2083093ee35b?w=700', year: '2023', rating: '7.9'),
  ];

  @override
  void initState() { super.initState(); _home = widget.api.home(); }
  @override
  void dispose() { _search.dispose(); super.dispose(); }

  void _reload() => setState(() => _home = widget.api.home());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _tab, children: [
        _buildHome(),
        _buildDiscover(),
        _buildSaved(),
        _buildProfile(),
      ])),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF101018),
        indicatorColor: AppTheme.violet.withOpacity(.18),
        selectedIndex: _tab,
        onDestinationSelected: (v) => setState(() => _tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Discover'),
          NavigationDestination(icon: Icon(Icons.bookmark_border), selectedIcon: Icon(Icons.bookmark), label: 'My list'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildHome() => RefreshIndicator(
    color: AppTheme.violetBright,
    onRefresh: () async => _reload(),
    child: CustomScrollView(slivers: [
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
        child: Row(children: [
          Image.asset('assets/branding/vodu_mark.png', width: 42, height: 42, fit: BoxFit.contain),
          const SizedBox(width: 9),
          const Text('VODU', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: 2.2)),
          const Text('+', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: AppTheme.violetBright)),
          const Spacer(),
          IconButton(onPressed: () => setState(() => _tab = 1), icon: const Icon(Icons.search_rounded, size: 26)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded, size: 25)),
        ]),
      )),
      SliverToBoxAdapter(child: FutureBuilder<List<MediaItem>>(
        future: _home,
        builder: (context, snapshot) {
          final items = snapshot.data ?? _demo;
          final hero = items.isNotEmpty ? items.first : _demo.first;
          return _hero(hero, snapshot.connectionState == ConnectionState.waiting);
        },
      )),
      SliverToBoxAdapter(child: FutureBuilder<List<MediaItem>>(
        future: _home,
        builder: (context, snapshot) {
          final items = snapshot.data?.isNotEmpty == true ? snapshot.data! : _demo;
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _sectionTitle('Trending now', 'TOP PICKS'),
            SizedBox(height: 238, child: ListView.separated(padding: const EdgeInsets.symmetric(horizontal: 20), scrollDirection: Axis.horizontal, itemCount: items.length, separatorBuilder: (_, __) => const SizedBox(width: 13), itemBuilder: (_, i) => MediaCard(item: items[i], onTap: () => _openItem(items[i])))),
            _sectionTitle('Made for your nights', 'CURATED FOR YOU'),
            SizedBox(height: 238, child: ListView.separated(padding: const EdgeInsets.symmetric(horizontal: 20), scrollDirection: Axis.horizontal, itemCount: _demo.length, separatorBuilder: (_, __) => const SizedBox(width: 13), itemBuilder: (_, i) => MediaCard(item: _demo[(i + 1) % _demo.length], onTap: () => _openItem(_demo[(i + 1) % _demo.length])))),
            const SizedBox(height: 20),
          ]);
        },
      )),
    ]),
  );

  Widget _hero(MediaItem item, bool loading) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(25),
      child: SizedBox(height: 430, child: Stack(fit: StackFit.expand, children: [
        if (item.backdrop.isNotEmpty) CachedNetworkImage(imageUrl: item.backdrop, fit: BoxFit.cover, errorWidget: (_, __, ___) => _heroFallback()) else _heroFallback(),
        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black12, Colors.black45, Color(0xF508080D)], stops: [0, .43, 1]))),
        Positioned(top: 17, left: 17, child: Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7), decoration: BoxDecoration(color: AppTheme.violet.withOpacity(.88), borderRadius: BorderRadius.circular(30)), child: const Text('VODU ORIGINALS', style: TextStyle(fontSize: 9, letterSpacing: 1.4, fontWeight: FontWeight.w900)))),
        Positioned(left: 22, right: 22, bottom: 25, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('THE SPOTLIGHT', style: TextStyle(color: AppTheme.violetBright, letterSpacing: 2.4, fontWeight: FontWeight.w800, fontSize: 10)),
          const SizedBox(height: 7),
          Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 34, height: 1.04, fontWeight: FontWeight.w900)),
          const SizedBox(height: 9),
          Text('${item.year.isEmpty ? 'Now streaming' : item.year}  •  ${item.rating.isEmpty ? 'Featured' : '★ ${item.rating}'}  •  4K', style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 17),
          Row(children: [
            FilledButton.icon(onPressed: () => _openItem(item), icon: const Icon(Icons.play_arrow_rounded), label: const Text('Watch now'), style: FilledButton.styleFrom(backgroundColor: AppTheme.violet, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 13))),
            const SizedBox(width: 10),
            OutlinedButton.icon(onPressed: () => _openItem(item), icon: const Icon(Icons.info_outline, size: 18), label: const Text('Details'), style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white38), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13))),
          ]),
        ])),
        if (loading) const Positioned(top: 16, right: 16, child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))),
      ])),
    ),
  );

  Widget _heroFallback() => Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF40305E), Color(0xFF171322), Color(0xFF09090E)])), child: const Center(child: Icon(Icons.movie_filter_outlined, size: 80, color: Colors.white24)));

  Widget _sectionTitle(String title, String eyebrow) => Padding(padding: const EdgeInsets.fromLTRB(20, 15, 20, 13), child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(eyebrow, style: const TextStyle(color: AppTheme.violetBright, fontSize: 9, letterSpacing: 2, fontWeight: FontWeight.w800)), const SizedBox(height: 4), Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800))])), const Text('VIEW ALL  ›', style: TextStyle(color: AppTheme.muted, fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.w700))]));

  Widget _buildDiscover() => Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const SizedBox(height: 20), const Text('Discover', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)), const SizedBox(height: 8), const Text('Find your next obsession.', style: TextStyle(color: AppTheme.muted)), const SizedBox(height: 22), TextField(controller: _search, textInputAction: TextInputAction.search, onSubmitted: (q) async { if (q.trim().isEmpty) return; try { final r = await widget.api.search(q); if (!mounted) return; showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: AppTheme.surface, builder: (_) => _searchResults(r)); } catch (_) { if (mounted) _snack('Search service is currently unavailable.'); } }, decoration: InputDecoration(hintText: 'Movies, series, people...', prefixIcon: const Icon(Icons.search), filled: true, fillColor: AppTheme.surface, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none))), const SizedBox(height: 24), const Text('Explore by mood', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)), const SizedBox(height: 14), Wrap(spacing: 9, runSpacing: 9, children: ['Action', 'Drama', 'Sci-fi', 'Thriller', 'Comedy', 'Mystery', 'Documentary', 'Animation'].map((e) => ActionChip(label: Text(e), onPressed: () {}, backgroundColor: AppTheme.surface, side: BorderSide(color: Colors.white.withOpacity(.06)))).toList())]));

  Widget _searchResults(List<MediaItem> items) => SafeArea(child: Padding(padding: const EdgeInsets.all(18), child: SizedBox(height: 500, child: items.isEmpty ? const Center(child: Text('No matching titles found')) : GridView.builder(gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: .48, crossAxisSpacing: 12, mainAxisSpacing: 12), itemCount: items.length, itemBuilder: (_, i) => MediaCard(item: items[i], width: 105, onTap: () { Navigator.pop(context); _openItem(items[i]); })))));

  Widget _buildSaved() => const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.bookmark_outline, size: 55, color: AppTheme.violetBright), SizedBox(height: 14), Text('Your list is waiting', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)), SizedBox(height: 6), Text('Save movies and series to find them here.', style: TextStyle(color: AppTheme.muted))]));
  Widget _buildProfile() => const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.account_circle_outlined, size: 58, color: AppTheme.violetBright), SizedBox(height: 14), Text('Your VODU space', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)), SizedBox(height: 6), Text('Sign-in integration awaits the verified auth contract.', style: TextStyle(color: AppTheme.muted), textAlign: TextAlign.center)]));

  void _openItem(MediaItem item) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlayerScreen(api: widget.api, item: item)));
  void _snack(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}
