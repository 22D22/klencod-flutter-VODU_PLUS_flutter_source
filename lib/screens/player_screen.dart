import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../models/media_item.dart';
import '../services/vodu_api.dart';
import '../theme/app_theme.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key, required this.api, required this.item});
  final VoduApi api;
  final MediaItem item;
  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  VideoPlayerController? _controller;
  bool _loading = false;
  String? _error;
  String _stream = '';

  @override
  void initState() { super.initState(); _stream = widget.item.streamUrl; }

  Future<void> _startPlayback() async {
    if (_loading) return;
    setState(() { _loading = true; _error = null; });
    try {
      var url = _stream;
      if (url.isEmpty) {
        final data = await widget.api.single(widget.item.id);
        url = _findStream(data);
      }
      if (url.isEmpty || !url.startsWith('https://') && !url.startsWith('http://')) {
        throw Exception('The server response did not contain a playable stream URL.');
      }
      final controller = VideoPlayerController.networkUrl(Uri.parse(url));
      await controller.initialize();
      await controller.play();
      if (!mounted) { await controller.dispose(); return; }
      await _controller?.dispose();
      setState(() { _controller = controller; _stream = url; });
      await SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _findStream(dynamic value, [int depth = 0]) {
    if (depth > 5 || value == null) return '';
    if (value is Map) {
      for (final entry in value.entries) {
        final key = entry.key.toString().toLowerCase();
        final child = entry.value;
        if ((key.contains('stream') || key.contains('video') || key == 'url' || key == 'file' || key == 'hls' || key == 'source') && child is String && (child.startsWith('https://') || child.startsWith('http://'))) return child;
      }
      for (final child in value.values) { final found = _findStream(child, depth + 1); if (found.isNotEmpty) return found; }
    } else if (value is List) {
      for (final child in value) { final found = _findStream(child, depth + 1); if (found.isNotEmpty) return found; }
    }
    return '';
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = _controller;
    return Scaffold(
      appBar: AppBar(title: const Text('VODU+'), actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.cast_rounded)), const SizedBox(width: 8)]),
      body: ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 28), children: [
        AspectRatio(aspectRatio: 16 / 9, child: ClipRRect(borderRadius: BorderRadius.circular(20), child: player != null && player.value.isInitialized
          ? Stack(alignment: Alignment.bottomCenter, children: [VideoPlayer(player), VideoProgressIndicator(player, allowScrubbing: true, padding: const EdgeInsets.all(10)), Center(child: IconButton.filledTonal(onPressed: () => setState(() => player.value.isPlaying ? player.pause() : player.play()), iconSize: 34, icon: Icon(player.value.isPlaying ? Icons.pause : Icons.play_arrow)))])
          : Stack(fit: StackFit.expand, children: [if (widget.item.backdrop.isNotEmpty) CachedNetworkImage(imageUrl: widget.item.backdrop, fit: BoxFit.cover, errorWidget: (_, __, ___) => _posterFallback()) else _posterFallback(), const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.black12, Colors.black87], begin: Alignment.topCenter, end: Alignment.bottomCenter))), Center(child: _loading ? const CircularProgressIndicator(color: AppTheme.violetBright) : IconButton.filled(onPressed: _startPlayback, iconSize: 38, icon: const Icon(Icons.play_arrow_rounded), style: IconButton.styleFrom(backgroundColor: AppTheme.violet, foregroundColor: Colors.white, padding: const EdgeInsets.all(18))))]))),
        const SizedBox(height: 22),
        Text(widget.item.title, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text([widget.item.year, if (widget.item.rating.isNotEmpty) '★ ${widget.item.rating}', 'Available on VODU'].join('  •  '), style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
        if (_error != null) ...[const SizedBox(height: 14), Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: const Color(0xFF351923), borderRadius: BorderRadius.circular(12)), child: Text(_error!, style: const TextStyle(color: Color(0xFFFFA8B5))))],
        const SizedBox(height: 18),
        if (player == null) FilledButton.icon(onPressed: _loading ? null : _startPlayback, icon: const Icon(Icons.play_arrow), label: Text(_loading ? 'Connecting…' : 'Play now'), style: FilledButton.styleFrom(backgroundColor: AppTheme.violet, padding: const EdgeInsets.symmetric(vertical: 15))),
        const SizedBox(height: 20),
        const Text('ABOUT THIS TITLE', style: TextStyle(color: AppTheme.violetBright, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w900)),
        const SizedBox(height: 9),
        Text(widget.item.overview.isEmpty ? 'More title information will appear here when the VODU catalogue response is available.' : widget.item.overview, style: const TextStyle(color: Colors.white70, height: 1.6)),
      ]),
    );
  }

  Widget _posterFallback() => Container(color: AppTheme.surface2, alignment: Alignment.center, child: const Icon(Icons.movie_outlined, color: AppTheme.violetBright, size: 60));
}
