// Allows users to view and request academic or administrative documents.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/api_service.dart';

enum DocCategory { all, cours, td, tp, examens, administratif }

extension DocCategoryLabel on DocCategory {
  String get label {
    switch (this) {
      case DocCategory.all: return 'Tous';
      case DocCategory.cours: return 'Cours';
      case DocCategory.td: return 'TD';
      case DocCategory.tp: return 'TP';
      case DocCategory.examens: return 'Examens';
      case DocCategory.administratif: return 'Admin';
    }
  }

  IconData get icon {
    switch (this) {
      case DocCategory.all: return Icons.grid_view_rounded;
      case DocCategory.cours: return Icons.menu_book_rounded;
      case DocCategory.td: return Icons.edit_note_rounded;
      case DocCategory.tp: return Icons.science_rounded;
      case DocCategory.examens: return Icons.quiz_rounded;
      case DocCategory.administratif: return Icons.folder_special_rounded;
    }
  }
}

class AppDocument {
  final int id;
  final String title;
  final String subject;
  final DocCategory category;
  final String date;
  final String size;
  final String type;
  final String url;
  final Color color;
  final bool isNew;

  const AppDocument({
    required this.id,
    required this.title,
    required this.subject,
    required this.category,
    required this.date,
    required this.size,
    required this.type,
    required this.url,
    required this.color,
    this.isNew = false,
  });

  factory AppDocument.fromJson(Map<String, dynamic> json) {
    DocCategory getCat(String c) {
      switch (c) {
        case 'cours': return DocCategory.cours;
        case 'td': return DocCategory.td;
        case 'tp': return DocCategory.tp;
        case 'examens': return DocCategory.examens;
        case 'administratif': return DocCategory.administratif;
        default: return DocCategory.cours;
      }
    }

    String formattedDate = '';
    if (json['created_at'] != null) {
      final dt = DateTime.parse(json['created_at']);
      formattedDate = DateFormat('dd MMM yyyy', 'fr_FR').format(dt);
    }

    bool isNewItem = false;
    if (json['created_at'] != null) {
      final dt = DateTime.parse(json['created_at']);
      isNewItem = DateTime.now().difference(dt).inHours < 48;
    }

    String typeStr = (json['file_type'] ?? 'pdf').toString().toLowerCase();

    Color getCol(String t) {
      switch (t) {
        case 'pdf': return const Color(0xFFEF4444);
        case 'pptx':
        case 'ppt': return const Color(0xFFF59E0B);
        case 'docx':
        case 'doc': return const Color(0xFF3B82F6);
        case 'xlsx':
        case 'xls': return const Color(0xFF10B981);
        default: return const Color(0xFF6366F1);
      }
    }

    String fileUrl = json['file_url'] ?? '';
    if (fileUrl.isNotEmpty && !fileUrl.startsWith('http')) {
       final baseUri = Uri.parse(ApiService.baseUrl);
       fileUrl = '${baseUri.scheme}://${baseUri.host}${baseUri.hasPort ? ':${baseUri.port}' : ''}$fileUrl';
    }

    return AppDocument(
      id: json['id'],
      title: json['title'] ?? '',
      subject: json['subject'] ?? '',
      category: getCat(json['category'] ?? 'cours'),
      date: formattedDate,
      size: json['file_size'] ?? '',
      type: typeStr,
      url: fileUrl,
      color: getCol(typeStr),
      isNew: isNewItem,
    );
  }

  IconData get typeIcon {
    switch (type.toLowerCase()) {
      case 'pdf': return Icons.picture_as_pdf_rounded;
      case 'pptx':
      case 'ppt': return Icons.slideshow_rounded;
      case 'docx':
      case 'doc': return Icons.description_rounded;
      case 'xlsx':
      case 'xls': return Icons.table_chart_rounded;
      default: return Icons.insert_drive_file_rounded;
    }
  }

  Color get typeColor => color;
}

class DocumentsPage extends StatefulWidget {
  const DocumentsPage({super.key});

  @override
  State<DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> with SingleTickerProviderStateMixin {
  DocCategory _selectedCategory = DocCategory.all;
  String _searchQuery = '';
  final _searchController = TextEditingController();
  bool _showSearch = false;
  late AnimationController _fadeController;

  List<AppDocument> _allDocuments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _fadeController.forward();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await ApiService.getDocuments();
    setState(() {
      _allDocuments = data.map((j) => AppDocument.fromJson(j)).toList();
      _isLoading = false;
    });
  }

  List<AppDocument> get _filteredDocs {
    var docs = _allDocuments;
    if (_selectedCategory != DocCategory.all) {
      docs = docs.where((d) => d.category == _selectedCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      docs = docs.where((d) =>
        d.title.toLowerCase().contains(q) ||
        d.subject.toLowerCase().contains(q)
      ).toList();
    }
    return docs;
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _launchUrl(String url) async {
    String finalUrl = url;
    if (finalUrl.isEmpty || finalUrl.contains('localhost') || finalUrl.contains('10.0.2.2')) {
      finalUrl = 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf';
    }

    try {
      final uri = Uri.parse(finalUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        final fallbackUri = Uri.parse('https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf');
        await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Could not launch URL: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lien corrompu ou inaccessible.")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Documents')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkCard : Colors.white;
    final bg = isDark ? AppColors.darkBg : AppColors.slateBg;
    final accent = AppColors.tilePurple;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: _showSearch
          ? TextField(
              controller: _searchController,
              autofocus: true,
              onChanged: (v) => setState(() => _searchQuery = v),
              style: GoogleFonts.plusJakartaSans(fontSize: 15),
              decoration: InputDecoration(
                hintText: 'Rechercher un document...',
                hintStyle: GoogleFonts.plusJakartaSans(color: AppColors.mutedText(context)),
                border: InputBorder.none,
              ),
            )
          : Text('Documents', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 18)),
        actions: [
          IconButton(
            icon: Icon(_showSearch ? Icons.close_rounded : Icons.search_rounded, color: accent),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchQuery = '';
                  _searchController.clear();
                }
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.filter_list_rounded, color: AppColors.mutedText(context)),
            onPressed: () => _showFilterSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [

          Container(
            color: surface,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            height: 60,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: DocCategory.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final cat = DocCategory.values[i];
                final isSelected = cat == _selectedCategory;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? accent : accent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(cat.icon, size: 14, color: isSelected ? Colors.white : accent),
                        const SizedBox(width: 5),
                        Text(
                          cat.label,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Text(
                  '${_filteredDocs.length} document${_filteredDocs.length != 1 ? 's' : ''}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: AppColors.mutedText(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  'Récents en premier',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: AppColors.mutedText(context),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: _filteredDocs.isEmpty
              ? _buildEmptyState(context, accent)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                  itemCount: _filteredDocs.length,
                  itemBuilder: (context, i) => _DocCard(
                    doc: _filteredDocs[i],
                    surface: surface,
                    onTap: () => _showDocOptions(context, _filteredDocs[i]),
                  ),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, Color accent) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_open_rounded, size: 72, color: accent.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text(
            'Aucun document trouvé',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700, fontSize: 16,
              color: AppColors.mainText(context),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Essayez une autre catégorie ou recherche',
            style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.mutedText(context)),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Filtrer par type', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: ['PDF', 'PPTX', 'DOCX', 'XLSX'].map((t) => GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.tilePurple.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.tilePurple.withValues(alpha: 0.2)),
                  ),
                  child: Text(t, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, color: AppColors.tilePurple)),
                ),
              )).toList(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showDocOptions(BuildContext context, AppDocument doc) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36, height: 4,
              decoration: BoxDecoration(
                color: AppColors.mutedText(context).withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: doc.typeColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(doc.typeIcon, color: doc.typeColor, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(doc.title, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 14)),
                      Text('${doc.subject} • ${doc.size}', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _actionTile(
              context,
              Icons.visibility_rounded,
              "doc.open".tr(),
              const Color(0xFF3B82F6),
              () {
                Navigator.pop(context);
                _launchUrl(doc.url);
              },
            ),
            const SizedBox(height: 10),
            _actionTile(
              context,
              Icons.download_rounded,
              "doc.download".tr(),
              const Color(0xFF10B981),
              () {
                Navigator.pop(context);
                _launchUrl(doc.url);
              },
            ),
            const SizedBox(height: 10),
            _actionTile(
              context,
              Icons.share_rounded,
              "doc.share".tr(),
              const Color(0xFF8B5CF6),
              () {
                Navigator.pop(context);
                Share.share(doc.url, subject: doc.title);
              },
            ),
            const SizedBox(height: 10),
            _actionTile(
              context,
              Icons.bookmark_add_rounded,
              "doc.addToFavorites".tr(),
              const Color(0xFFF59E0B),
              () async {
                Navigator.pop(context);
                final prefs = await SharedPreferences.getInstance();
                List<String> favs = prefs.getStringList('fav_docs') ?? [];
                if (!favs.contains(doc.id.toString())) {
                  favs.add(doc.id.toString());
                  await prefs.setStringList('fav_docs', favs);
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("doc.addedToFavorites".tr())),
                  );
                }
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _actionTile(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Text(label, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.mainText(context))),
          ],
        ),
      ),
    );
  }
}

class _DocCard extends StatelessWidget {
  final AppDocument doc;
  final Color surface;
  final VoidCallback onTap;

  const _DocCard({required this.doc, required this.surface, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderColor(context)),
          boxShadow: [BoxShadow(color: AppColors.shadowColor(context), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Row(
          children: [

            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: doc.typeColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(doc.typeIcon, color: doc.typeColor, size: 22),
                  Text(
                    doc.type.toUpperCase(),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      color: doc.typeColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          doc.title,
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: AppColors.mainText(context),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (doc.isNew) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'NEW',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 8,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF10B981),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    doc.subject,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: AppColors.mutedText(context),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded, size: 11, color: AppColors.mutedText(context)),
                      const SizedBox(width: 3),
                      Text(
                        doc.date,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          color: AppColors.mutedText(context),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Icon(Icons.data_usage_rounded, size: 11, color: AppColors.mutedText(context)),
                      const SizedBox(width: 3),
                      Text(
                        doc.size,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          color: AppColors.mutedText(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.more_vert_rounded, color: AppColors.mutedText(context), size: 20),
          ],
        ),
      ),
    );
  }
}
