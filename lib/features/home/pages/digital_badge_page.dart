// Displays the student's digital ID badge and scannable QR code.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/api_service.dart';

class DigitalBadgePage extends StatefulWidget {
  const DigitalBadgePage({super.key});

  @override
  State<DigitalBadgePage> createState() => _DigitalBadgePageState();
}

class _DigitalBadgePageState extends State<DigitalBadgePage> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  String _studentName = "Loading...";
  String _studentMajor = "Loading...";
  String _studentId = "...";
  String _studentCIN = "...";
  String? _profilePicUrl;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutQuart));

    _animController.forward();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      _studentName = prefs.getString('user_name') ?? "common.notDefined".tr();
      _studentId = prefs.getString('user_id') ?? "0000";
      _studentCIN = prefs.getString('user_cin') ?? "00000000";

      _profilePicUrl = prefs.getString('user_profile_picture');
      if (_profilePicUrl != null && _profilePicUrl!.isEmpty) {
         _profilePicUrl = null;
      }

      final classe = prefs.getString('user_classe') ?? "";
      final department = prefs.getString('user_department') ?? "";

      if (classe.isNotEmpty && department.isNotEmpty) {
        _studentMajor = "$classe - $department";
      } else if (classe.isNotEmpty) {
        _studentMajor = classe;
      } else if (department.isNotEmpty) {
        _studentMajor = department;
      } else {
        _studentMajor = "ISET SILIANA";
      }
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = AppColors.surfaceBg(context);
    const themeColor = AppColors.accentBlue;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(
          "home.digitalBadge".tr(),
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.headerText(context)),
        ),
        backgroundColor: surfaceColor,
        elevation: 1,
        iconTheme: IconThemeData(color: AppColors.headerText(context)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SlideTransition(
            position: _slideAnim,
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: themeColor.withValues(alpha: 0.25),
                              blurRadius: 40,
                              spreadRadius: 5,
                            )
                          ]
                        ),
                        child: _buildIdCard(context, isDark, themeColor),
                      ),
                      const SizedBox(height: 30),
                      Text(
                        "badge.instruction".tr(),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.mutedText(context), fontSize: 13),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIdCard(BuildContext context, bool isDark, Color themeColor) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 400),

      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderColor(context), width: 1.5),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            isDark ? AppColors.darkCard : Colors.white,
            isDark ? const Color(0xFF1E2638) : const Color(0xFFF8FAFC),
          ],
        )
      ),
      child: Column(
        children: [

          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            decoration: BoxDecoration(
              color: themeColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18.5),
                topRight: Radius.circular(18.5),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "ISET SILIANA",
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1),
                    ),
                    Text(
                      "badge.studentCard".tr(),
                      style: GoogleFonts.plusJakartaSans(color: Colors.white.withValues(alpha: 0.8), fontSize: 12),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset('assets/images/login_logo.png', width: 24, height: 24),
                )
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Container(
                      width: 80,
                      height: 100,
                      decoration: BoxDecoration(
                        color: AppColors.scaffoldBg(context),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.borderColor(context)),
                        image: _profilePicUrl != null
                            ? DecorationImage(
                                image: NetworkImage("${ApiService.baseUrl.replaceAll('/api', '')}$_profilePicUrl"),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: _profilePicUrl == null
                          ? Icon(Icons.person_rounded, size: 50, color: AppColors.mutedText(context))
                          : null,
                    ),
                    const SizedBox(width: 20),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoRow(context, "badge.fullName".tr(), _studentName, true, themeColor),
                          const SizedBox(height: 12),
                          _buildInfoRow(context, "badge.major".tr(), _studentMajor, false, themeColor),
                        ],
                      ),
                    )
                  ],
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Divider(),
                ),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: QrImageView(
                    data: "ISET_$_studentId",
                    version: QrVersions.auto,
                    size: 160.0,
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                  ),
                ),

                const SizedBox(height: 16),
                Text(
                  "CIN: $_studentCIN",
                  style: GoogleFonts.jetBrainsMono(
                    color: AppColors.mutedText(context),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value, bool isHighlight, Color themeColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 9,
            color: AppColors.mutedText(context),
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: isHighlight ? 16 : 14,
            color: isHighlight ? themeColor : AppColors.mainText(context),
            fontWeight: isHighlight ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
