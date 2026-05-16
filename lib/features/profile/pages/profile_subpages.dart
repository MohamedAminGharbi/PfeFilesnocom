// Contains various sub-pages related to managing user profile information.

import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/api_service.dart';
import 'change_password_page.dart';

Widget _buildSettingsSubPage(BuildContext context, String title, List<Widget> children) {
  return Scaffold(
    appBar: AppBar(
      title: Text(title, style: TextStyle(color: AppColors.headerText(context), fontWeight: FontWeight.bold)),
      centerTitle: true,
      elevation: 0,
      iconTheme: IconThemeData(color: AppColors.headerText(context)),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: children,
    ),
  );
}

Widget _buildInfoRow(BuildContext context, String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: AppColors.mutedText(context), fontSize: 16)),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.mainText(context))),
      ],
    ),
  );
}

class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  String _name = "...";
  String _email = "...";
  String _phone = "...";
  String _cin = "...";

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _name  = prefs.getString('user_name')       ?? "common.notDefined".tr();
      _email = prefs.getString('user_email')       ?? "common.notDefined".tr();
      _phone = prefs.getString('user_telephone')   ?? "common.notDefined".tr();
      _cin   = prefs.getString('user_cin')         ?? "common.notDefined".tr();
    });
  }

  @override
  Widget build(BuildContext context) {
    return _buildSettingsSubPage(context, "personal.title".tr(), [
      _buildInfoRow(context, "personal.fullName".tr(), _name),
      _buildInfoRow(context, "personal.email".tr(), _email),
      _buildInfoRow(context, "personal.phone".tr(), _phone),
      _buildInfoRow(context, "personal.cin".tr(), _cin),
    ]);
  }
}

class AcademicPathPage extends StatefulWidget {
  const AcademicPathPage({super.key});

  @override
  State<AcademicPathPage> createState() => _AcademicPathPageState();
}

class _AcademicPathPageState extends State<AcademicPathPage> {
  String _niveau = "...";
  String _department = "...";
  String _specialite = "...";
  String _classe = "...";

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _niveau     = prefs.getString('user_niveau')     ?? "common.notDefined".tr();
      _department = prefs.getString('user_department') ?? "common.notDefined".tr();
      _specialite = prefs.getString('user_specialite') ?? "common.notDefined".tr();
      _classe     = prefs.getString('user_classe')     ?? "common.notDefined".tr();
    });
  }

  @override
  Widget build(BuildContext context) {
    return _buildSettingsSubPage(context, "academic.title".tr(), [
       _buildInfoRow(context, "academic.level".tr(), _niveau),
       _buildInfoRow(context, "academic.department".tr(), _department),
       _buildInfoRow(context, "academic.specialty".tr(), _specialite),
       _buildInfoRow(context, "academic.class".tr(), _classe),
    ]);
  }
}

class NotificationsSettingsPage extends StatefulWidget {
  const NotificationsSettingsPage({super.key});
  @override
  State<NotificationsSettingsPage> createState() => _NotificationsSettingsPageState();
}

class _NotificationsSettingsPageState extends State<NotificationsSettingsPage> {
  bool push = true;
  bool email = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    if (userId != null && userId.isNotEmpty) {
      final data = await ApiService.getNotificationSettings(userId);
      if (mounted && data['success'] == true) {
        setState(() {
          push = data['data']['push_notifications'] ?? true;
          email = data['data']['email_notifications'] ?? false;
          _isLoading = false;
        });
      } else if (mounted) {
        setState(() => _isLoading = false);
      }
    } else if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateSettings(bool newPush, bool newEmail) async {
    setState(() { push = newPush; email = newEmail; });
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    if (userId != null && userId.isNotEmpty) {
      await ApiService.updateNotificationSettings(userId, push, email);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("settings.notifications".tr(), style: TextStyle(color: AppColors.headerText(context), fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.headerText(context)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                SwitchListTile(title: Text("settings.push".tr()), value: push, onChanged: (v) => _updateSettings(v, email), activeColor: AppColors.accentBlue),
                SwitchListTile(title: Text("settings.email".tr()), value: email, onChanged: (v) => _updateSettings(push, v), activeColor: AppColors.accentBlue),
              ],
            )
    );
  }
}

class LanguageSettingsPage extends StatelessWidget {
  const LanguageSettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    String currentLocale = context.locale.languageCode;
    return _buildSettingsSubPage(context, "settings.language".tr(), [
       ListTile(
         title: Text("settings.fr".tr()),
         trailing: currentLocale == 'fr' ? const Icon(Icons.check, color: AppColors.accentBlue) : null,
         onTap: () {
           context.setLocale(const Locale('fr'));
           Navigator.pop(context);
         }
       ),
       ListTile(
         title: Text("settings.en".tr()),
         trailing: currentLocale == 'en' ? const Icon(Icons.check, color: AppColors.accentBlue) : null,
         onTap: () {
           context.setLocale(const Locale('en'));
           Navigator.pop(context);
         }
       ),
       ListTile(
         title: Text("settings.ar".tr()),
         trailing: currentLocale == 'ar' ? const Icon(Icons.check, color: AppColors.accentBlue) : null,
         onTap: () {
           context.setLocale(const Locale('ar'));
           Navigator.pop(context);
         }
       ),
    ]);
  }
}

class SecuritySettingsPage extends StatefulWidget {
  const SecuritySettingsPage({super.key});

  @override
  State<SecuritySettingsPage> createState() => _SecuritySettingsPageState();
}

class _SecuritySettingsPageState extends State<SecuritySettingsPage> {
  bool _is2faEnabled = false;

  @override
  void initState() {
    super.initState();
    _check2faStatus();
  }

  Future<void> _check2faStatus() async {

  }

  Future<void> _setup2FA() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final result = await ApiService.generate2FA();
    if (!mounted) return;
    Navigator.pop(context);

    if (!result['success']) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'])),
      );
      if (result['message'].toString().contains("twofa.alreadyEnabled".tr())) {
        setState(() => _is2faEnabled = true);
      }
      return;
    }

    final String qrBase64 = result['qr_code'].toString().split(',')[1];
    final TextEditingController tokenController = TextEditingController();
    bool isVerifying = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: AppColors.surfaceBg(context),
            title: Text("twofa.setup".tr(), style: TextStyle(color: AppColors.mainText(context), fontSize: 18, fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("twofa.setupInstruction".tr(), style: TextStyle(color: AppColors.mutedText(context), fontSize: 13)),
                const SizedBox(height: 16),
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(8),
                  child: Image.memory(
                    base64Decode(qrBase64),
                    height: 200, width: 200,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: tokenController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.mainText(context), letterSpacing: 5, fontSize: 20, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(hintText: "000000", counterText: ""),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: isVerifying ? null : () => Navigator.pop(context), child: Text("common.cancel".tr())),
              ElevatedButton(
                onPressed: isVerifying ? null : () async {
                  if (tokenController.text.length != 6) return;
                  setDialogState(() => isVerifying = true);
                  final verifyResult = await ApiService.enable2FA(tokenController.text);
                  setDialogState(() => isVerifying = false);

                  if (verifyResult['success']) {
                    Navigator.pop(context);
                    setState(() => _is2faEnabled = true);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("twofa.activatedSuccess".tr())));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(verifyResult['message'])));
                  }
                },
                child: isVerifying ? const CircularProgressIndicator() : Text("common.verifyActivate".tr()),
              )
            ],
          );
        }
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
      return _buildSettingsSubPage(context, "settings.security".tr(), [
        ListTile(
          title: Text("settings.changePass".tr()),
          leading: const Icon(Icons.lock_reset),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ChangePasswordPage()),
            );
          }
        ),
        ListTile(
          title: Text("Google Authenticator (2FA)"),
          leading: const Icon(Icons.security),
          trailing: Text(_is2faEnabled ? "common.enabled".tr() : "settings.disabled".tr(), style: TextStyle(color: _is2faEnabled ? Colors.green : AppColors.mutedText(context), fontWeight: FontWeight.bold)),
          onTap: _is2faEnabled ? null : _setup2FA
        ),
      ]);
  }
}

class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({super.key});
  @override
  Widget build(BuildContext context) {
    return _buildSettingsSubPage(context, "settings.help".tr(), [
       ListTile(title: Text("settings.faq".tr()), leading: const Icon(Icons.question_answer), onTap: (){}),
       ListTile(title: Text("settings.contactAdmin".tr()), leading: const Icon(Icons.email), onTap: (){}),
       ListTile(title: Text("settings.reportBug".tr()), leading: const Icon(Icons.bug_report), onTap: (){}),
    ]);
  }
}
