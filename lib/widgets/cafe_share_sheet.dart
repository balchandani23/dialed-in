import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/cafe_model.dart';
import '../screens/cafe_screen.dart';

class CafeShareSheet extends StatefulWidget {
  final CafeEntry cafe;

  const CafeShareSheet({super.key, required this.cafe});

  @override
  State<CafeShareSheet> createState() => _CafeShareSheetState();
}

class _CafeShareSheetState extends State<CafeShareSheet> {
  final GlobalKey _cardKey = GlobalKey();
  bool _isExporting = false;

  Future<void> _exportAndShare() async {
    setState(() => _isExporting = true);
    try {
      await Future.delayed(const Duration(milliseconds: 150));
      final boundary = _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final file = await File('${tempDir.path}/dialed_in_passport_${widget.cafe.name.replaceAll(' ', '_')}.png').create();
      await file.writeAsBytes(pngBytes);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Passport Stamp: ${widget.cafe.name} (${widget.cafe.city}) • Dialed In',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating card: $e'), behavior: SnackBarBehavior.floating),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.cafe;
    final dateStr = '${c.date.day.toString().padLeft(2, '0')}/${c.date.month.toString().padLeft(2, '0')}/${c.date.year}';
    final hasRating = c.overallRating > 0.0;

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF7F3EE),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'PASSPORT STAMP CARD',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                  color: Color(0xFF2D211B),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Color(0xFF2D211B)),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // PREVIEW REPAINT BOUNDARY
          RepaintBoundary(
            key: _cardKey,
            child: ClipPath(
              clipper: const StampBorderClipper(holeRadius: 6.0),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Top Watermark & Passport Stamp
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF5C4033),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.verified_outlined, size: 16, color: Colors.white),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'DIALED IN • PASSPORT',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                                color: Color(0xFF5C4033),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8DED4),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            dateStr,
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF2D211B)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Cafe Name & City
                    Text(
                      c.name,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF2D211B)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${c.city}${c.area.isNotEmpty ? " • ${c.area}" : ""}',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF4F7CAC)),
                    ),

                    const SizedBox(height: 16),

                    // Metadata Chips (Rating, Vibe, Roaster)
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (hasRating)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7F3EE),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFE8DED4)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star_rounded, size: 16, color: Color(0xFFD4A373)),
                                const SizedBox(width: 4),
                                Text(
                                  c.overallRating.toStringAsFixed(1),
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF2D211B)),
                                ),
                              ],
                            ),
                          ),
                        if (c.vibe.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7F3EE),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFE8DED4)),
                            ),
                            child: Text(
                              c.vibe,
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF806F63)),
                            ),
                          ),
                        if (c.roaster.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7F3EE),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFE8DED4)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.coffee_outlined, size: 12, color: Color(0xFF5C4033)),
                                const SizedBox(width: 4),
                                Text(
                                  c.roaster,
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF5C4033)),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),

                    if (c.items.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: Color(0xFFE8DED4)),
                      const SizedBox(height: 8),
                      const Text('ORDER HIGHLIGHTS', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.0, color: Color(0xFF806F63))),
                      const SizedBox(height: 6),
                      ...c.items.map((item) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                Icon(
                                  item.category == 'Food' ? Icons.bakery_dining_outlined : Icons.coffee_outlined,
                                  size: 14,
                                  color: const Color(0xFF5C4033),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    item.name,
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF2D211B)),
                                  ),
                                ),
                                if (item.notes.isNotEmpty)
                                  Text(
                                    item.notes,
                                    style: const TextStyle(fontSize: 10, color: Color(0xFF806F63), fontStyle: FontStyle.italic),
                                  ),
                              ],
                            ),
                          )),
                    ],

                    if (c.mustTry.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8DED4).withOpacity(0.6),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Must Try: ${c.mustTry}',
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFF5C4033)),
                        ),
                      ),
                    ],

                    if (c.notes.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        '"${c.notes}"',
                        style: const TextStyle(fontSize: 11.5, color: Color(0xFF806F63), fontStyle: FontStyle.italic, height: 1.35),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _isExporting ? null : _exportAndShare,
              icon: _isExporting
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.share_rounded, size: 18),
              label: Text(
                _isExporting ? 'GENERATING STAMP...' : 'SHARE PASSPORT STAMP',
                style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2, fontSize: 13),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A3428),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}