// Displays the latest announcements, news, and notifications for the user.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/api_service.dart';

enum AnnouncePriority { urgent, important, info }

extension AnnouncePriorityUI on AnnouncePriority {
  Color get color {
    switch (this) {
      case AnnouncePriority.urgent: return const Color(0xFFEF4444);
      case AnnouncePriority.important: return const Color(0xFFF59E0B);
      case AnnouncePriority.info: return const Color(0xFF3B82F6);
    }
  }

  String get label {
    switch (this) {
      case AnnouncePriority.urgent: return 'URGENT';
      case AnnouncePriority.important: return 'IMPORTANT';
      case AnnouncePriority.info: return 'INFO';
    }
  }

  IconData get icon {
    switch (this) {
      case AnnouncePriority.urgent: return Icons.warning_rounded;
      case AnnouncePriority.important: return Icons.info_rounded;
      case AnnouncePriority.info: return Icons.campaign_rounded;
    }
  }
}

enum AnnounceCategory { all, pedagogique, administratif, evenement, examens }

extension AnnounceCategoryUI on AnnounceCategory {
  String get label {
    switch (this) {
      case AnnounceCategory.all: return 'Toutes';
      case AnnounceCategory.pedagogique: return 'Pédagogique';
      case AnnounceCategory.administratif: return 'Administratif';
      case AnnounceCategory.evenement: return 'Événements';
      case AnnounceCategory.examens: return 'Examens';
    }
  }
}

class Announcement {
  final int id;
  final String title;
  final String body;
  final String author;
  final String date;
  final AnnouncePriority priority;
  final AnnounceCategory category;
  final bool isNew;
  final List<dynamic> attachments;

  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.author,
    required this.date,
    required this.priority,
    required this.category,
    this.isNew = false,
    this.attachments = const [],
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    AnnouncePriority getPrio(String p) {
      switch (p) {
        case 'urgent': return AnnouncePriority.urgent;
        case 'important': return AnnouncePriority.important;
        default: return AnnouncePriority.info;
      }
    }
    AnnounceCategory getCat(String c) {
      switch (c) {
        case 'pedagogique': return AnnounceCategory.pedagogique;
        case 'administratif': return AnnounceCategory.administratif;
        case 'evenement': return AnnounceCategory.evenement;
        case 'examens': return AnnounceCategory.examens;
        default: return AnnounceCategory.administratif;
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

    List<dynamic> atts = [];
    if (json['attachments'] != null) {
      if (json['attachments'] is String) {
        atts = [json['attachments']];
      } else if (json['attachments'] is Iterable) {
        atts = List.from(json['attachments']);
      }
    }

    return Announcement(
      id: json['id'],
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      author: json['author'] ?? 'Administration',
      date: formattedDate,
      priority: getPrio(json['priority'] ?? 'info'),
      category: getCat(json['category'] ?? 'administratif'),
      isNew: isNewItem,
      attachments: atts,
    );
  }
}

class AnnoncesPage extends StatefulWidget {
  const AnnoncesPage({super.key});

  @override
  State<AnnoncesPage> createState() => _AnnoncesPageState();
}

class _AnnoncesPageState extends State<AnnoncesPage> {
  AnnounceCategory _selectedCategory = AnnounceCategory.all;
  final Set<int> _readIds = {};
  List<Announcement> _announcements = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await ApiService.getAnnouncements();
    setState(() {
      _announcements = data.map((j) => Announcement.fromJson(j)).toList();
      _isLoading = false;
    });
  }

  List<Announcement> get _filtered {
    if (_selectedCategory == AnnounceCategory.all) return _announcements;
    return _announcements.where((a) => a.category == _selectedCategory).toList();
  }

  Announcement? get _urgentBanner {
    try {
      return _announcements.firstWhere(
        (a) => a.priority == AnnouncePriority.urgent && a.isNew && !_readIds.contains(a.id),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Annonces')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkCard : Colors.white;
    final bg = isDark ? AppColors.darkBg : AppColors.slateBg;
    final accent = AppColors.tileRed;

    final banner = _urgentBanner;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Annonces', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 18)),
        actions: [
          IconButton(
            icon: Icon(Icons.mark_email_read_rounded, color: AppColors.mutedText(context)),
            tooltip: 'Tout marquer comme lu',
            onPressed: () => setState(() => _readIds.addAll(_announcements.map((a) => a.id))),
          ),
        ],
      ),
      body: _announcements.isEmpty ? Center(
        child: Text('Aucune annonce disponible', style: GoogleFonts.plusJakartaSans(color: AppColors.mutedText(context))),
      ) : ListView(
        padding: EdgeInsets.zero,
        children: [

          if (banner != null)
            GestureDetector(
              onTap: () => _showAnnounceDetail(context, banner),
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [const Color(0xFFEF4444), const Color(0xFFDC2626)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [BoxShadow(color: const Color(0xFFEF4444).withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6))],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_rounded, color: Colors.white, size: 32),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('URGENT', style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                          const SizedBox(height: 3),
                          Text(banner.title, style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 4),
                          Text('Appuyer pour lire →', style: GoogleFonts.plusJakartaSans(color: Colors.white60, fontSize: 11)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          Container(
            height: 56,
            margin: const EdgeInsets.only(top: 12),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: AnnounceCategory.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final cat = AnnounceCategory.values[i];
                final isSelected = cat == _selectedCategory;
                final count = cat == AnnounceCategory.all
                  ? _announcements.length
                  : _announcements.where((a) => a.category == cat).length;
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
                        Text(
                          cat.label,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12, fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : accent,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white.withValues(alpha: 0.25) : accent.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text('$count', style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w800, color: isSelected ? Colors.white : accent)),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          if (_filtered.isEmpty)
             Padding(
                padding: const EdgeInsets.only(top: 30),
                child: Center(child: Text('Aucune annonce dans cette catégorie', style: GoogleFonts.plusJakartaSans(color: AppColors.mutedText(context)))),
             )
          else
            ..._filtered.map((a) => _AnnounceCard(
              announcement: a,
              surface: surface,
              isRead: _readIds.contains(a.id),
              onTap: () {
                setState(() => _readIds.add(a.id));
                _showAnnounceDetail(context, a);
              },
            )),

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  void _showAnnounceDetail(BuildContext context, Announcement a) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        builder: (_, controller) => Container(
          decoration: BoxDecoration(
            color: AppColors.cardBg(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: Container(
                  width: 36, height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.mutedText(context).withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: a.priority.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(a.priority.icon, size: 14, color: a.priority.color),
                        const SizedBox(width: 5),
                        Text(a.priority.label, style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w800, color: a.priority.color)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.accentBlue.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(a.category.label, style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.accentBlue)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(a.title, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900, fontSize: 18, height: 1.3)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.person_rounded, size: 13, color: AppColors.mutedText(context)),
                  const SizedBox(width: 4),
                  Text(a.author, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context))),
                  const SizedBox(width: 12),
                  Icon(Icons.calendar_today_rounded, size: 13, color: AppColors.mutedText(context)),
                  const SizedBox(width: 4),
                  Text(a.date, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context))),
                ],
              ),
              const Divider(height: 28),
              Text(a.body, style: GoogleFonts.plusJakartaSans(fontSize: 14, height: 1.7, color: AppColors.mainText(context))),
              if (a.attachments.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text('Pièces jointes', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 10),
                ...a.attachments.map((att) {
                  final attName = att is Map ? att['name'] ?? 'Fichier' : att.toString();
                  final attUrl = att is Map ? att['url'] : att.toString();
                  return GestureDetector(
                    onTap: () async {
                      if (attUrl != null && attUrl.isNotEmpty) {
                        final Uri url = Uri.parse(attUrl);
                        if (await canLaunchUrl(url)) {
                          await launchUrl(url, mode: LaunchMode.externalApplication);
                        }
                      }
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFFEF4444), size: 20),
                          const SizedBox(width: 10),
                          Expanded(child: Text(attName, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 13))),
                          const Icon(Icons.download_rounded, color: Color(0xFFEF4444), size: 18),
                        ],
                      ),
                    ),
                  );
                }),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnnounceCard extends StatelessWidget {
  final Announcement announcement;
  final Color surface;
  final bool isRead;
  final VoidCallback onTap;

  const _AnnounceCard({
    required this.announcement,
    required this.surface,
    required this.isRead,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final a = announcement;
    final isUnread = a.isNew && !isRead;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isUnread ? a.priority.color.withValues(alpha: 0.3) : AppColors.borderColor(context),
            width: isUnread ? 1.5 : 1,
          ),
          boxShadow: [BoxShadow(color: AppColors.shadowColor(context), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Container(
              width: 4,
              height: 60,
              decoration: BoxDecoration(
                color: a.priority.color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: a.priority.color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(a.priority.label, style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.w800, color: a.priority.color)),
                      ),
                      const SizedBox(width: 6),
                      Text(a.category.label, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.mutedText(context))),
                      const Spacer(),
                      if (isUnread)
                        Container(
                          width: 8, height: 8,
                          decoration: BoxDecoration(color: a.priority.color, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    a.title,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: isUnread ? FontWeight.w800 : FontWeight.w700,
                      fontSize: 13,
                      color: AppColors.mainText(context),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    a.body,
                    style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.mutedText(context)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.person_outline_rounded, size: 11, color: AppColors.mutedText(context)),
                      const SizedBox(width: 3),
                      Text(a.author, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.mutedText(context))),
                      const SizedBox(width: 8),
                      Icon(Icons.access_time_rounded, size: 11, color: AppColors.mutedText(context)),
                      const SizedBox(width: 3),
                      Text(a.date, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.mutedText(context))),
                      if (a.attachments.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Icon(Icons.attach_file_rounded, size: 11, color: AppColors.mutedText(context)),
                        Text('${a.attachments.length}', style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.mutedText(context))),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
