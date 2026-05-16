// Serves as the main profile screen, showing user details and navigation to settings.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/services/api_service.dart';
import '../auth/login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pages/profile_subpages.dart';
import 'widgets/settings_container.dart';
import 'widgets/settings_tile.dart';

class IdentityHub extends StatefulWidget {
  const IdentityHub({super.key});

  @override
  State<IdentityHub> createState() => _IdentityHubState();
}

class _IdentityHubState extends State<IdentityHub> {
  String _userName = "...";
  String _userSubtitle = "ISET SILIANA";
  String? _profilePicUrl;
  bool _isUploading = false;

  final ImagePicker _picker = ImagePicker();

  void _onThemeChanged() {
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    themeProvider.addListener(_onThemeChanged);
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      _userName = prefs.getString('user_name') ?? "common.notDefined".tr();
      _profilePicUrl = prefs.getString('user_profile_picture');
      if (_profilePicUrl != null && _profilePicUrl!.isEmpty) {
         _profilePicUrl = null;
      }

      final classe = prefs.getString('user_classe') ?? "";
      final department = prefs.getString('user_department') ?? "";

      if (classe.isNotEmpty && department.isNotEmpty) {
        _userSubtitle = "$classe - $department";
      } else if (classe.isNotEmpty) {
        _userSubtitle = "$classe - ISET SILIANA";
      } else {
        _userSubtitle = "ISET SILIANA";
      }
    });
  }

  Future<void> _pickAndUploadImage(ImageSource source) async {
    Navigator.pop(context);
    final pickedFile = await _picker.pickImage(source: source, maxWidth: 800, maxHeight: 800);

    if (pickedFile != null) {
      if (!mounted) return;
      setState(() => _isUploading = true);

      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id') ?? '';

      if (userId.isNotEmpty) {
        final result = await ApiService.uploadProfilePicture(userId, File(pickedFile.path));
        if (result['success']) {
          setState(() {
            _profilePicUrl = result['url'];
            _isUploading = false;
          });
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("common.profilePhotoUpdated".tr())));
        } else {
          setState(() => _isUploading = false);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'])));
        }
      } else {
        setState(() => _isUploading = false);
      }
    }
  }

  void _showImagePickerBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBg(context),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library, color: AppColors.accentBlue),
                title: Text("common.chooseGallery".tr(), style: const TextStyle(fontWeight: FontWeight.bold)),
                onTap: () => _pickAndUploadImage(ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: AppColors.tileOrange),
                title: Text("common.takePhoto".tr(), style: const TextStyle(fontWeight: FontWeight.bold)),
                onTap: () => _pickAndUploadImage(ImageSource.camera),
              ),
            ],
          ),
        );
      }
    );
  }

  @override
  void dispose() {
    themeProvider.removeListener(_onThemeChanged);
    super.dispose();
  }

  void _navigateTo(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("profile.logoutConfirmTitle".tr(), style: TextStyle(color: AppColors.mainText(context))),
        content: Text("profile.logoutConfirmDesc".tr(), style: TextStyle(color: AppColors.mutedText(context))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("profile.cancel".tr(), style: TextStyle(color: AppColors.mainText(context))),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ApiService.logout();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (route) => false,
              );
            },
            child: Text("profile.confirmLogout".tr(), style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("profile.title".tr(), style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.headerText(context))),
        centerTitle: true,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                GestureDetector(
                  onTap: _isUploading ? null : _showImagePickerBottomSheet,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: AppColors.navBarBg(context),
                        backgroundImage: _profilePicUrl != null
                            ? NetworkImage("${ApiService.baseUrl.replaceAll('/api', '')}$_profilePicUrl")
                            : null,
                        child: _profilePicUrl == null
                            ? const Icon(Icons.person, size: 50, color: Colors.white)
                            : null,
                      ),
                      if (_isUploading)
                        const Positioned.fill(
                          child: CircularProgressIndicator(color: AppColors.accentBlue),
                        ),
                      if (!_isUploading)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.accentBlue,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.cardBg(context), width: 2),
                            ),
                            child: const Icon(Icons.camera_alt, size: 14, color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _userName,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.mainText(context)),
                ),
                const SizedBox(height: 4),
                Text(_userSubtitle, style: TextStyle(color: AppColors.mutedText(context), fontSize: 14)),
              ],
            ),
          ),

          const SizedBox(height: 30),

          Text("profile.general".tr(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.mutedText(context), letterSpacing: 1.2)),
          const SizedBox(height: 10),
          SettingsContainer(
            children: [
              SettingsTile(
                icon: Icons.person_outline, title: "profile.personalInfo".tr(), iconColor: AppColors.accentBlue,
                onTap: () => _navigateTo(context, const PersonalInfoPage())
              ),
              SettingsTile(
                icon: Icons.school_outlined, title: "profile.academicPath".tr(), iconColor: AppColors.tilePurple,
                onTap: () => _navigateTo(context, const AcademicPathPage())
              ),
              SettingsTile(
                icon: Icons.notifications_none_rounded, title: "profile.notifications".tr(), iconColor: AppColors.tileOrange,
                onTap: () => _navigateTo(context, const NotificationsSettingsPage())
              ),
            ],
          ),

          const SizedBox(height: 25),

          Text("profile.preferences".tr(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.mutedText(context), letterSpacing: 1.2)),
          const SizedBox(height: 10),
          SettingsContainer(
            children: [
              SettingsTile(
                icon: Icons.language,
                title: "profile.language".tr(),
                iconColor: AppColors.tileGreen,
                trailingText: context.locale.languageCode == 'en' ? "settings.en".tr() : context.locale.languageCode == 'ar' ? "settings.ar".tr() : "settings.fr".tr(),
                onTap: () => _navigateTo(context, const LanguageSettingsPage())
              ),
              SettingsTile(
                icon: Icons.dark_mode_outlined, title: "profile.darkMode".tr(), iconColor: Colors.blueGrey,
                trailing: Switch(
                  value: themeProvider.isDark,
                  onChanged: (val) {
                    themeProvider.toggleTheme(val);
                  },
                  activeColor: AppColors.accentBlue
                )
              ),
              SettingsTile(
                icon: Icons.lock_outline, title: "profile.security".tr(), iconColor: AppColors.tileRed,
                onTap: () => _navigateTo(context, const SecuritySettingsPage())
              ),
            ],
          ),

          const SizedBox(height: 25),

          SettingsContainer(
            children: [
              SettingsTile(
                icon: Icons.help_outline, title: "profile.helpSupport".tr(), iconColor: Colors.blueGrey,
                onTap: () => _navigateTo(context, const HelpSupportPage())
              ),
              SettingsTile(
                icon: Icons.logout_rounded, title: "profile.logout".tr(), iconColor: Colors.redAccent, hideArrow: true, textColor: Colors.redAccent,
                onTap: () => _showLogoutDialog(context)
              ),
            ],
          ),

          const SizedBox(height: 100),
        ],
      ),
    );
  }
}
