// Lists internship opportunities and job postings relevant to the student.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/api_service.dart';

enum OfferType { stage, emploi }
enum OfferLevel { tous, l1, l2, l3, m1, m2 }

extension OfferTypeLabel on OfferType {
  String get label => this == OfferType.stage ? 'Stage' : 'Emploi';
  Color get color => this == OfferType.stage ? const Color(0xFF10B981) : const Color(0xFF3B82F6);
  IconData get icon => this == OfferType.stage ? Icons.school_rounded : Icons.business_center_rounded;
}

class JobOffer {
  final int id;
  final String title;
  final String company;
  final String location;
  final OfferType type;
  final String duration;
  final String posted;
  final List<String> skills;
  final String description;
  final bool isNew;
  final bool isSaved;
  final String salary;

  const JobOffer({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.type,
    required this.duration,
    required this.posted,
    required this.skills,
    required this.description,
    this.isNew = false,
    this.isSaved = false,
    this.salary = '',
  });

  factory JobOffer.fromJson(Map<String, dynamic> json) {
    OfferType t = (json['type'] == 'emploi') ? OfferType.emploi : OfferType.stage;

    String timeAgo = '';
    bool isNewItem = false;
    if (json['created_at'] != null) {
      final dt = DateTime.parse(json['created_at']);
      final diff = DateTime.now().difference(dt);
      isNewItem = diff.inHours < 48;

      if (diff.inDays > 1) {
        timeAgo = 'Il y a ${diff.inDays} jours';
      } else if (diff.inHours > 1) {
         timeAgo = 'Il y a ${diff.inHours} heures';
      } else {
         timeAgo = 'Récemment';
      }
    }

    List<String> parsedSkills = [];
    if (json['requirements'] != null) {
      parsedSkills = json['requirements'].toString().split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }

    return JobOffer(
      id: json['id'],
      title: json['title'] ?? '',
      company: json['company'] ?? '',
      location: json['location'] ?? '',
      type: t,
      duration: json['duration'] ?? '',
      posted: timeAgo,
      skills: parsedSkills,
      description: json['description'] ?? '',
      isNew: isNewItem,
    );
  }
}

class StageEmploisPage extends StatefulWidget {
  const StageEmploisPage({super.key});

  @override
  State<StageEmploisPage> createState() => _StageEmploisPageState();
}

class _StageEmploisPageState extends State<StageEmploisPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  final _searchController = TextEditingController();
  final Set<int> _savedIds = {};

  List<JobOffer> _allOffers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await ApiService.getJobOffers();
    setState(() {
      _allOffers = data.map((j) => JobOffer.fromJson(j)).toList();
      _isLoading = false;
    });
  }

  List<JobOffer> _offersForTab(int tabIdx) {
    if (_allOffers.isEmpty) return [];
    final type = tabIdx == 0 ? null : (tabIdx == 1 ? OfferType.stage : OfferType.emploi);
    return _allOffers.where((o) {
      if (type != null && o.type != type) return false;
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return o.title.toLowerCase().contains(q) ||
               o.company.toLowerCase().contains(q) ||
               o.skills.any((s) => s.toLowerCase().contains(q));
      }
      return true;
    }).toList();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Stages & Emplois')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkCard : Colors.white;
    final bg = isDark ? AppColors.darkBg : AppColors.slateBg;
    final accent = AppColors.tileGreen;

    return Scaffold(
      backgroundColor: bg,
      body: NestedScrollView(
        headerSliverBuilder: (ctx, _) => [
          SliverAppBar(
            backgroundColor: surface,
            elevation: 0,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Stages & Emplois',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.notifications_none_rounded, color: accent),
                onPressed: () => _showAlertDialog(context),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(108),
              child: Column(
                children: [

                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkBg : AppColors.slateBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.borderColor(context)),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _searchQuery = v),
                        style: GoogleFonts.plusJakartaSans(fontSize: 13),
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.search_rounded, color: AppColors.mutedText(context), size: 20),
                          hintText: 'Chercher un poste, compétence, entreprise...',
                          hintStyle: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context)),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),

                  TabBar(
                    controller: _tabController,
                    labelColor: accent,
                    unselectedLabelColor: AppColors.mutedText(context),
                    indicatorColor: accent,
                    indicatorWeight: 3,
                    labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13),
                    unselectedLabelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 13),
                    tabs: const [
                      Tab(text: 'Tout'),
                      Tab(text: 'Stages'),
                      Tab(text: 'Emplois'),
                    ],
                    onTap: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [0, 1, 2].map((tabIdx) {
            final offers = _offersForTab(tabIdx);
            if (offers.isEmpty) return _buildEmpty(context, accent);
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
              itemCount: offers.length,
              itemBuilder: (context, i) {
                final offer = offers[i];
                return _OfferCard(
                  offer: offer,
                  surface: surface,
                  isSaved: _savedIds.contains(offer.id),
                  onSave: () => setState(() {
                    if (_savedIds.contains(offer.id)) {
                      _savedIds.remove(offer.id);
                    } else {
                      _savedIds.add(offer.id);
                    }
                  }),
                  onTap: () => _showOfferDetail(context, offer),
                );
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context, Color accent) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.work_off_rounded, size: 72, color: accent.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text('Aucune offre trouvée', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.mainText(context))),
          const SizedBox(height: 6),
          Text('Modifiez votre recherche', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.mutedText(context))),
        ],
      ),
    );
  }

  void _showAlertDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Alertes Emploi', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800)),
        content: Text('Recevoir des notifications pour les nouvelles offres correspondant à votre profil ?',
          style: GoogleFonts.plusJakartaSans(fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.tileGreen, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () => Navigator.pop(context),
            child: Text('Activer', style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _showOfferDetail(BuildContext context, JobOffer offer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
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
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: offer.type.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(offer.type.icon, color: offer.type.color, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(offer.title, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 17)),
                        Text(offer.company, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: offer.type.color, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _infoChip(context, Icons.location_on_rounded, offer.location, const Color(0xFF3B82F6)),
                  _infoChip(context, Icons.schedule_rounded, offer.duration, const Color(0xFFF59E0B)),
                  _infoChip(context, Icons.payments_rounded, offer.salary, const Color(0xFF10B981)),
                  _infoChip(context, Icons.label_rounded, offer.type.label, offer.type.color),
                ],
              ),
              const SizedBox(height: 20),
              Text('Description du poste', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 8),
              Text(offer.description, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.mutedText(context), height: 1.6)),
              const SizedBox(height: 20),
              Text('Compétences requises', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: offer.skills.map((s) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: offer.type.color.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: offer.type.color.withValues(alpha: 0.2)),
                  ),
                  child: Text(s, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: offer.type.color)),
                )).toList(),
              ),
              const SizedBox(height: 28),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: offer.type.color,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Candidature envoyée pour "${offer.title}"', style: GoogleFonts.plusJakartaSans()),
                      backgroundColor: offer.type.color,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                },
                icon: const Icon(Icons.send_rounded, color: Colors.white),
                label: Text('Postuler maintenant', style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoChip(BuildContext context, IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  final JobOffer offer;
  final Color surface;
  final bool isSaved;
  final VoidCallback onSave;
  final VoidCallback onTap;

  const _OfferCard({
    required this.offer,
    required this.surface,
    required this.isSaved,
    required this.onSave,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderColor(context)),
          boxShadow: [BoxShadow(color: AppColors.shadowColor(context), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: offer.type.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(offer.type.icon, color: offer.type.color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: offer.type.color.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(offer.type.label, style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w800, color: offer.type.color)),
                          ),
                          if (offer.isNew) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                              decoration: BoxDecoration(color: const Color(0xFFEF4444).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                              child: Text('NOUVEAU', style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.w800, color: const Color(0xFFEF4444))),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(offer.title, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.mainText(context))),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: onSave,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Icon(
                      isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      key: ValueKey(isSaved),
                      color: isSaved ? offer.type.color : AppColors.mutedText(context),
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.business_rounded, size: 13, color: AppColors.mutedText(context)),
                const SizedBox(width: 4),
                Text(offer.company, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.mutedText(context))),
                const SizedBox(width: 12),
                Icon(Icons.location_on_rounded, size: 13, color: AppColors.mutedText(context)),
                const SizedBox(width: 4),
                Expanded(child: Text(offer.location, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context)), overflow: TextOverflow.ellipsis)),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 26,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: offer.skills.take(4).length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (ctx, i) {
                  final skill = offer.skills[i];
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: offer.type.color.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(skill, style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w700, color: offer.type.color)),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.access_time_rounded, size: 12, color: AppColors.mutedText(context)),
                const SizedBox(width: 4),
                Text(offer.posted, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.mutedText(context))),
                const Spacer(),
                if (offer.salary.isNotEmpty)
                  Text(offer.salary, style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFF10B981))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
