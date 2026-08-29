import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/brew_model.dart';
import 'radar_chart.dart';

class RecipeShareSheet extends StatefulWidget {
  final CoffeeEntry? coffee;
  final BrewRecipe? recipe;
  final LabRecipe? labRecipe;

  const RecipeShareSheet({
    super.key,
    this.coffee,
    this.recipe,
    this.labRecipe,
  });

  @override
  State<RecipeShareSheet> createState() => _RecipeShareSheetState();
}

class _RecipeShareSheetState extends State<RecipeShareSheet> {
  final GlobalKey _cardKey = GlobalKey();
  bool _isExporting = false;

  Future<void> _captureAndShare() async {
    setState(() => _isExporting = true);

    try {
      await Future.delayed(const Duration(milliseconds: 100));
      final boundary = _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;

      if (boundary == null) {
        throw Exception("Render boundary not ready");
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final Uint8List pngBytes = byteData!.buffer.asUint8List();

      final tempDir = await getTemporaryDirectory();
      final fileName = widget.coffee != null
          ? 'dialed_in_${widget.coffee!.coffee.toLowerCase().replaceAll(' ', '_')}.png'
          : 'dialed_in_recipe_${widget.labRecipe!.name.toLowerCase().replaceAll(' ', '_')}.png';
      final file = await File('${tempDir.path}/$fileName').create();
      await file.writeAsBytes(pngBytes);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: widget.coffee != null
            ? 'Dialed In: ${widget.coffee!.coffee} via ${widget.recipe!.method} ☕'
            : 'Dialed In Recipe: ${widget.labRecipe!.name} (${widget.labRecipe!.method}) ☕',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not share image: $e'), behavior: SnackBarBehavior.floating),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFF7F3EE),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFD5C9BD),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'SHARE RECIPE CARD',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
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
          const SizedBox(height: 10),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: RepaintBoundary(
                key: _cardKey,
                child: widget.coffee != null
                    ? _buildJournalShareCard(widget.coffee!, widget.recipe!)
                    : _buildLabShareCard(widget.labRecipe!),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _isExporting ? null : _captureAndShare,
              icon: _isExporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Icon(Icons.ios_share_rounded, size: 20),
              label: Text(
                _isExporting ? 'PREPARING IMAGE...' : 'SHARE PNG CARD',
                style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 13),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A3428),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. JOURNAL SHARE CARD
  // ---------------------------------------------------------------------------
  Widget _buildJournalShareCard(CoffeeEntry coffee, BrewRecipe recipe) {
    final taste = recipe.tasteProfile;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5DDD3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Branding Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    color: Color(0xFF2D211B),
                  ),
                  children: [
                    TextSpan(text: 'DIALED IN'),
                    TextSpan(text: '.', style: TextStyle(color: Color(0xFFD4A373))),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8DED4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  recipe.method.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF5C4033),
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Coffee Name & Roaster
          Text(
            coffee.coffee,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2D211B),
              height: 1.15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${coffee.roaster.isNotEmpty ? coffee.roaster : "Specialty Roaster"} ${coffee.origin.isNotEmpty ? "• ${coffee.origin}" : ""}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF4F7CAC),
            ),
          ),
          const SizedBox(height: 16),

          // SPACIOUS 2X2 PARAMETER MATRIX
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF7F3EE),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE8DED4)),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: _cleanParamTile(
                          'DOSE & WATER',
                          '${recipe.dose.isNotEmpty ? recipe.dose : "—"}g : ${recipe.water.isNotEmpty ? recipe.water : "—"}g',
                        ),
                      ),
                      Container(width: 1, height: 36, color: const Color(0xFFD5C9BD)),
                      Expanded(
                        child: _cleanParamTile(
                          'TEMPERATURE',
                          recipe.temperature.isNotEmpty ? '${recipe.temperature}°C' : '—',
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE8DED4)),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: _cleanParamTile(
                          'GRIND SIZE',
                          recipe.grind.isNotEmpty ? recipe.grind : '—',
                        ),
                      ),
                      Container(width: 1, height: 36, color: const Color(0xFFD5C9BD)),
                      Expanded(
                        child: _cleanParamTile(
                          'BREW TIME',
                          recipe.time.isNotEmpty ? recipe.time : '—',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Sensory Radar Spider Chart
          Center(
            child: RadarTasteChart(profile: taste, size: 160),
          ),
          const SizedBox(height: 14),

          // DISTINCT SENSORY SCORES ROW
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F3EE),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE8DED4)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _sensoryScoreBlock('ACIDITY', taste.acidity),
                _sensoryScoreBlock('SWEET', taste.sweetness),
                _sensoryScoreBlock('BODY', taste.body),
                _sensoryScoreBlock('CLARITY', taste.clarity),
                _sensoryScoreBlock('AFTER', taste.aftertaste),
              ],
            ),
          ),

          // Flavor Tags
          if (recipe.flavorTags.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: recipe.flavorTags.map((tag) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE5DDD3)),
                  ),
                  child: Text(
                    tag,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF5C4033),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],

          // Tasting Notes / Remarks
          if (recipe.notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              '"${recipe.notes}"',
              style: const TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: Color(0xFF806F63),
                height: 1.35,
              ),
            ),
          ],

          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFE5DDD3)),
          const SizedBox(height: 10),

          // Card Footer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Brewed: ${recipe.lastBrewed.day}/${recipe.lastBrewed.month}/${recipe.lastBrewed.year}',
                style: const TextStyle(fontSize: 10, color: Color(0xFF806F63), fontWeight: FontWeight.w600),
              ),
              if (recipe.rating > 0)
                Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 16, color: Color(0xFF5C4033)),
                    const SizedBox(width: 3),
                    Text(
                      '${recipe.rating.toStringAsFixed(1)} / 5.0',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF5C4033)),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. BREW LAB SHARE CARD
  // ---------------------------------------------------------------------------
  Widget _buildLabShareCard(LabRecipe recipe) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5DDD3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    color: Color(0xFF2D211B),
                  ),
                  children: [
                    TextSpan(text: 'DIALED IN'),
                    TextSpan(text: '.', style: TextStyle(color: Color(0xFFD4A373))),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8DED4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  recipe.method.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF5C4033),
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Text(
            recipe.name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2D211B),
              height: 1.15,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Master Extraction Recipe',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF4F7CAC),
            ),
          ),
          const SizedBox(height: 16),

          // SPACIOUS 2X2 LAB EXTRACTION MATRIX
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF7F3EE),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE8DED4)),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: _cleanParamTile(
                          'DOSE & WATER',
                          '${recipe.defaultCoffeeGrams.toStringAsFixed(0)}g : ${recipe.defaultWaterGrams.toStringAsFixed(0)}g',
                        ),
                      ),
                      Container(width: 1, height: 36, color: const Color(0xFFD5C9BD)),
                      Expanded(
                        child: _cleanParamTile(
                          'BREW RATIO',
                          '1 : ${recipe.ratio.toStringAsFixed(1)}',
                          valueColor: const Color(0xFF5C4033),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE8DED4)),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: _cleanParamTile(
                          'GRIND SIZE',
                          recipe.grindSize,
                        ),
                      ),
                      Container(width: 1, height: 36, color: const Color(0xFFD5C9BD)),
                      Expanded(
                        child: _cleanParamTile(
                          'TARGET TIME',
                          recipe.targetTime,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (recipe.description.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'EXTRACTION INSTRUCTIONS',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
                color: Color(0xFF806F63),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F3EE),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE5DDD3)),
              ),
              child: Text(
                recipe.description,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF2D211B),
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFE5DDD3)),
          const SizedBox(height: 10),

          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Dialed In Brew Lab',
                style: TextStyle(fontSize: 10, color: Color(0xFF806F63), fontWeight: FontWeight.w600),
              ),
              Text(
                'Dialed to Perfection ☕',
                style: TextStyle(fontSize: 10, color: Color(0xFF5C4033), fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cleanParamTile(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: Color(0xFF806F63),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: valueColor ?? const Color(0xFF2D211B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sensoryScoreBlock(String label, double score) {
    return Column(
      children: [
        Text(
          score.toStringAsFixed(1),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: Color(0xFF5C4033),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 8,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            color: Color(0xFF806F63),
          ),
        ),
      ],
    );
  }
}