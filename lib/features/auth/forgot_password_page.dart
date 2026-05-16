// Displays the UI for users to request a password reset link.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/api_service.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  int _currentStep = 0;
  bool _isLoading = false;

  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.tileRed)
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.tileGreen)
    );
  }

  Future<void> _handleSendEmail() async {
    if (_emailController.text.trim().isEmpty) {
      _showError('Veuillez entrer votre email');
      return;
    }

    setState(() => _isLoading = true);
    final result = await ApiService.forgotPassword(_emailController.text.trim());
    setState(() => _isLoading = false);

    if (result['success']) {
      _showSuccess(result['message'] ?? 'Code envoyé');
      if (result['simulated_code'] != null) {
        print('Simulated Code: ${result['simulated_code']}');
      }
      setState(() => _currentStep = 1);
    } else {
      _showError(result['message'] ?? 'Erreur serveur');
    }
  }

  Future<void> _handleVerifyCode() async {
    if (_codeController.text.trim().isEmpty) {
      _showError('Veuillez entrer le code de vérification');
      return;
    }

    setState(() => _isLoading = true);
    final result = await ApiService.verifyResetCode(_emailController.text.trim(), _codeController.text.trim());
    setState(() => _isLoading = false);

    if (result['success']) {
      _showSuccess(result['message'] ?? 'Code vérifié');
      setState(() => _currentStep = 2);
    } else {
      _showError(result['message'] ?? 'Code incorrect');
    }
  }

  Future<void> _handleResetPassword() async {
    if (_passwordController.text.isEmpty || _confirmPasswordController.text.isEmpty) {
      _showError('Veuillez remplir tous les champs');
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showError('Les mots de passe ne correspondent pas');
      return;
    }

    setState(() => _isLoading = true);
    final result = await ApiService.resetPassword(
      _emailController.text.trim(),
      _codeController.text.trim(),
      _passwordController.text
    );
    setState(() => _isLoading = false);

    if (result['success']) {
      _showSuccess(result['message'] ?? 'Mot de passe modifié avec succès');
      Navigator.pop(context);
    } else {
      _showError(result['message'] ?? 'Erreur lors de la modification');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("login.forgotPassword".tr(), style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.mainText(context)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              if (_currentStep == 0) ...[
                Text('Réinitialisation du mot de passe', style: GoogleFonts.plusJakartaSans(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.mainText(context))),
                const SizedBox(height: 10),
                Text('Entrez votre adresse email associée à votre compte. Nous vous enverrons un code de vérification.', style: TextStyle(color: AppColors.mutedText(context))),
                const SizedBox(height: 30),
                _buildTextField(controller: _emailController, label: 'Email', hint: 'exemple@domaine.com', icon: Icons.email_outlined),
                const SizedBox(height: 30),
                _buildButton(label: 'Envoyer le code', onPressed: _handleSendEmail),
              ] else if (_currentStep == 1) ...[
                Text('Vérification', style: GoogleFonts.plusJakartaSans(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.mainText(context))),
                const SizedBox(height: 10),
                Text('Entrez le code à 6 chiffres envoyé à ${_emailController.text}', style: TextStyle(color: AppColors.mutedText(context))),
                const SizedBox(height: 30),
                _buildTextField(controller: _codeController, label: 'Code de vérification', hint: '000000', icon: Icons.security, isNumber: true),
                const SizedBox(height: 30),
                _buildButton(label: 'Vérifier le code', onPressed: _handleVerifyCode),
              ] else ...[
                Text('Nouveau mot de passe', style: GoogleFonts.plusJakartaSans(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.mainText(context))),
                const SizedBox(height: 10),
                Text('Choisissez un nouveau mot de passe sécurisé.', style: TextStyle(color: AppColors.mutedText(context))),
                const SizedBox(height: 30),
                _buildTextField(controller: _passwordController, label: 'Nouveau mot de passe', hint: '********', icon: Icons.lock_outline, isPassword: true),
                const SizedBox(height: 20),
                _buildTextField(controller: _confirmPasswordController, label: 'Confirmez le mot de passe', hint: '********', icon: Icons.lock_outline, isPassword: true),
                const SizedBox(height: 30),
                _buildButton(label: 'Réinitialiser', onPressed: _handleResetPassword),
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String label, required String hint, required IconData icon, bool isPassword = false, bool isNumber = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.mainText(context))),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: isPassword,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          style: TextStyle(color: AppColors.mainText(context), fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: AppColors.mutedText(context), fontSize: 14),
            filled: true,
            fillColor: AppColors.cardBg(context),
            prefixIcon: Icon(icon, color: AppColors.mutedText(context), size: 22),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: AppColors.borderColor(context))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: AppColors.borderColor(context))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.accentBlue, width: 2)),
          ),
        ),
      ],
    );
  }

  Widget _buildButton({required String label, required VoidCallback onPressed}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: AppColors.accentBlue.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 5))]
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accentBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: _isLoading
            ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
            : Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
      ),
    );
  }
}
