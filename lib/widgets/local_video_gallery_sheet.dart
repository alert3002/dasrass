import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

/// Галереяи дохилии барнома барои видео — бе Photo Picker / DocumentsUI.
Future<AssetEntity?> showLocalVideoGallerySheet(BuildContext context) async {
  final state = await PhotoManager.requestPermissionExtend();
  if (!state.isAuth && !state.hasAccess) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Нужен доступ к галерее для выбора видео.')),
      );
    }
    return null;
  }
  if (!context.mounted) return null;
  return showModalBottomSheet<AssetEntity>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => const _LocalVideoGallerySheet(),
  );
}

class _LocalVideoGallerySheet extends StatefulWidget {
  const _LocalVideoGallerySheet();

  @override
  State<_LocalVideoGallerySheet> createState() => _LocalVideoGallerySheetState();
}

class _LocalVideoGallerySheetState extends State<_LocalVideoGallerySheet> {
  bool _loading = true;
  String? _error;
  List<AssetEntity> _videos = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final paths = await PhotoManager.getAssetPathList(
        type: RequestType.video,
        onlyAll: true,
      );
      if (paths.isEmpty) {
        if (mounted) {
          setState(() {
            _videos = const [];
            _loading = false;
          });
        }
        return;
      }
      final album = paths.first;
      final count = await album.assetCountAsync;
      final size = count.clamp(0, 200);
      final list = size == 0
          ? <AssetEntity>[]
          : await album.getAssetListRange(start: 0, end: size);
      if (!mounted) return;
      setState(() {
        _videos = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  String _formatDuration(int? seconds) {
    final s = (seconds ?? 0).clamp(0, 99 * 3600);
    final m = s ~/ 60;
    final r = s % 60;
    return '${m.toString().padLeft(2, '0')}:${r.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height * 0.82;
    final onBg = Theme.of(context).colorScheme.onSurface;

    return SizedBox(
      height: h,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
                Expanded(
                  child: Text(
                    'Выберите видео',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                      color: onBg,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(_error!, textAlign: TextAlign.center),
                        ),
                      )
                    : _videos.isEmpty
                        ? Center(
                            child: Text(
                              'Видео не найдено',
                              style: TextStyle(color: onBg.withValues(alpha: 0.6)),
                            ),
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.all(10),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 6,
                              crossAxisSpacing: 6,
                            ),
                            itemCount: _videos.length,
                            itemBuilder: (context, i) {
                              final asset = _videos[i];
                              return _VideoThumbTile(
                                asset: asset,
                                durationLabel: _formatDuration(asset.duration),
                                onTap: () => Navigator.pop(context, asset),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

class _VideoThumbTile extends StatefulWidget {
  const _VideoThumbTile({
    required this.asset,
    required this.durationLabel,
    required this.onTap,
  });

  final AssetEntity asset;
  final String durationLabel;
  final VoidCallback onTap;

  @override
  State<_VideoThumbTile> createState() => _VideoThumbTileState();
}

class _VideoThumbTileState extends State<_VideoThumbTile> {
  Uint8List? _thumb;

  @override
  void initState() {
    super.initState();
    _loadThumb();
  }

  Future<void> _loadThumb() async {
    final data = await widget.asset.thumbnailDataWithSize(
      const ThumbnailSize.square(300),
      quality: 80,
    );
    if (mounted) setState(() => _thumb = data);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_thumb != null)
              Image.memory(_thumb!, fit: BoxFit.cover)
            else
              const ColoredBox(
                color: Color(0xFF1A1F26),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
            Positioned(
              left: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  widget.durationLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const Positioned(
              right: 6,
              top: 6,
              child: Icon(Icons.play_circle_fill, color: Colors.white70, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}
