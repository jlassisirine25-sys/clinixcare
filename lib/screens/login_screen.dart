import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'patients_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const String _keyAccountsList = 'clinix_doctor_accounts_v3';
  static const String _legacyAccountsV2 = 'clinix_doctor_accounts_v2';
  static const String _legacyAccountsV1 = 'clinix_doctor_accounts_v1';
  static const String _legacyKeyNumero = 'clinix_doctor_numero';
  static const String _legacyKeyPassword = 'clinix_doctor_password';

  final TextEditingController _numeroController = TextEditingController();
  final TextEditingController _displayNameController = TextEditingController();
  final TextEditingController _gmailController = TextEditingController();
  final TextEditingController _doctorPhoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  final FocusNode _numeroFocus = FocusNode();
  final FocusNode _displayNameFocus = FocusNode();
  final FocusNode _gmailFocus = FocusNode();
  final FocusNode _doctorPhoneFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();

  // { "numero": { "password": "...", "displayName": "...", "gmail": "...", "phone": "..." } }
  Map<String, Map<String, String>> _accounts = {};
  bool _isLoadingPrefs = true;

  // true = وضع تسجيل الدخول (الافتراضي)
  // false = وضع إنشاء حساب جديد
  bool _isLoginMode = true;

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _errorMessage;

  bool get _hasSavedAccount => _accounts.isNotEmpty;

  bool get _hasInput {
    final baseReady = _numeroController.text.trim().isNotEmpty &&
        _passwordController.text.trim().isNotEmpty;
    if (_isLoginMode) {
      return baseReady;
    }
    return baseReady && _confirmPasswordController.text.trim().isNotEmpty;
  }

  @override
  void initState() {
    super.initState();
    _loadSavedAccounts();
  }

  Future<void> _loadSavedAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, Map<String, String>> loaded = {};

    final rawV3 = prefs.getString(_keyAccountsList);
    if (rawV3 != null && rawV3.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawV3) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          final numKey = key.trim();
          if (numKey.isNotEmpty && value is Map<String, dynamic>) {
            final pass = (value['password'] ?? '').toString();
            final disp = (value['displayName'] ?? numKey).toString().trim();
            final mail = (value['gmail'] ?? '').toString().trim();
            final ph = (value['phone'] ?? '').toString().trim();
            if (pass.isNotEmpty) {
              loaded[numKey] = {
                'password': pass,
                'displayName': disp.isEmpty ? numKey : disp,
                'gmail': mail,
                'phone': ph,
              };
            }
          }
        });
      } catch (_) {}
    }

    final rawV2 = prefs.getString(_legacyAccountsV2);
    if (rawV2 != null && rawV2.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawV2) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          final numKey = key.trim();
          if (numKey.isNotEmpty && value is Map<String, dynamic>) {
            final pass = (value['password'] ?? '').toString();
            final disp = (value['displayName'] ?? numKey).toString().trim();
            final mail = (value['gmail'] ?? '').toString().trim();
            if (pass.isNotEmpty) {
              loaded.putIfAbsent(
                numKey,
                () => {
                  'password': pass,
                  'displayName': disp.isEmpty ? numKey : disp,
                  'gmail': mail,
                  'phone': '',
                },
              );
            }
          }
        });
      } catch (_) {}
    }

    final rawV1 = prefs.getString(_legacyAccountsV1);
    if (rawV1 != null && rawV1.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawV1) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          final numKey = key.trim();
          if (numKey.isNotEmpty && value is String && value.isNotEmpty) {
            loaded.putIfAbsent(
              numKey,
              () => {
                'password': value,
                'displayName': numKey,
                'gmail': '',
                'phone': '',
              },
            );
          }
        });
      } catch (_) {}
    }

    final legacyNum = prefs.getString(_legacyKeyNumero);
    final legacyPass = prefs.getString(_legacyKeyPassword);
    if (legacyNum != null &&
        legacyNum.trim().isNotEmpty &&
        legacyPass != null &&
        legacyPass.isNotEmpty) {
      final cleanNum = legacyNum.trim();
      loaded.putIfAbsent(
        cleanNum,
        () => {
          'password': legacyPass,
          'displayName': cleanNum,
          'gmail': '',
          'phone': '',
        },
      );
    }

    if (!mounted) return;
    setState(() {
      _accounts = loaded;
      _isLoadingPrefs = false;
    });
  }

  Future<void> _saveAccounts(SharedPreferences prefs) async {
    await prefs.setString(_keyAccountsList, jsonEncode(_accounts));
  }

  @override
  void dispose() {
    _numeroController.dispose();
    _displayNameController.dispose();
    _gmailController.dispose();
    _doctorPhoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _numeroFocus.dispose();
    _displayNameFocus.dispose();
    _gmailFocus.dispose();
    _doctorPhoneFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  void _switchMode(bool loginMode) {
    setState(() {
      _isLoginMode = loginMode;
      _errorMessage = null;
      _confirmPasswordController.clear();
    });
  }

  Future<void> _submitForm() async {
    final numero = _numeroController.text.trim();
    final password = _passwordController.text;

    if (numero.isEmpty || password.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Veuillez saisir votre Numéro et votre Mot de passe.';
      });
      return;
    }

    if (_isLoginMode) {
      if (!_hasSavedAccount) {
        setState(() {
          _errorMessage =
              'Aucun compte enregistré. Cliquez sur "Créer un compte" ci-dessous.';
        });
        return;
      }

      final account = _accounts[numero];
      if (account == null || account['password'] != password) {
        setState(() {
          _errorMessage = 'Numéro ou mot de passe incorrect.';
        });
        return;
      }

      final displayName = (account['displayName'] ?? numero).trim();
      final gmail = (account['gmail'] ?? '').trim();
      final phone = (account['phone'] ?? '').trim();
      setState(() => _errorMessage = null);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PatientsScreen(
            doctorNumero: numero,
            doctorDisplayName: displayName.isEmpty ? numero : displayName,
            doctorGmail: gmail,
            doctorPhone: phone,
          ),
        ),
      );
      return;
    }

    final confirm = _confirmPasswordController.text;
    if (confirm.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Veuillez confirmer votre Mot de passe.';
      });
      return;
    }

    if (password != confirm) {
      setState(() {
        _errorMessage = 'Les deux mots de passe ne correspondent pas.';
      });
      return;
    }

    final customName = _displayNameController.text.trim();
    final displayName = customName.isEmpty ? numero : customName;
    final gmail = _gmailController.text.trim();
    final phone = _doctorPhoneController.text.trim();

    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _accounts[numero] = {
        'password': password,
        'displayName': displayName,
        'gmail': gmail,
        'phone': phone,
      };
      _isLoginMode = true;
      _errorMessage = null;
    });
    await _saveAccounts(prefs);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => PatientsScreen(
          doctorNumero: numero,
          doctorDisplayName: displayName,
          doctorGmail: gmail,
          doctorPhone: phone,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF0D6EFD);

    if (_isLoadingPrefs) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.local_hospital_rounded,
                  size: 84,
                  color: primaryBlue,
                ),
                const SizedBox(height: 16),
                const Text(
                  'ClinixCare',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  _isLoginMode
                      ? 'Connexion — Saisissez votre Numéro et Mot de passe'
                      : 'Création du compte — Une seule fois par médecin',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 32),
                TextField(
                  controller: _numeroController,
                  focusNode: _numeroFocus,
                  textInputAction: TextInputAction.next,
                  style: const TextStyle(fontSize: 17),
                  decoration: InputDecoration(
                    labelText: 'Numéro',
                    labelStyle: const TextStyle(fontSize: 16),
                    hintText: _isLoginMode
                        ? 'Votre Numéro'
                        : 'Choisissez un Numéro',
                    prefixIcon: const Icon(Icons.badge_outlined, size: 24),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 18,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onSubmitted: (_) {
                    if (_isLoginMode) {
                      FocusScope.of(context).requestFocus(_passwordFocus);
                    } else {
                      FocusScope.of(context).requestFocus(_displayNameFocus);
                    }
                  },
                  onChanged: (_) => setState(() => _errorMessage = null),
                ),
                if (!_isLoginMode) ...[
                  const SizedBox(height: 18),
                  TextField(
                    controller: _displayNameController,
                    focusNode: _displayNameFocus,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(fontSize: 17),
                    decoration: InputDecoration(
                      labelText: 'Nom / Titre affiché',
                      labelStyle: const TextStyle(fontSize: 16),
                      hintText: 'Ex: DR BENSALAH AMEL',
                      prefixIcon:
                          const Icon(Icons.person_outline_rounded, size: 24),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 18,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onSubmitted: (_) {
                      FocusScope.of(context).requestFocus(_gmailFocus);
                    },
                    onChanged: (_) => setState(() => _errorMessage = null),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _gmailController,
                    focusNode: _gmailFocus,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(fontSize: 17),
                    decoration: InputDecoration(
                      labelText: 'Adresse Gmail (enregistrée 1 fois)',
                      labelStyle: const TextStyle(fontSize: 16),
                      hintText: 'Ex: dr.amel@gmail.com',
                      prefixIcon: const Icon(Icons.mail_outline, size: 24),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 18,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onSubmitted: (_) {
                      FocusScope.of(context).requestFocus(_doctorPhoneFocus);
                    },
                    onChanged: (_) => setState(() => _errorMessage = null),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _doctorPhoneController,
                    focusNode: _doctorPhoneFocus,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(fontSize: 17),
                    decoration: InputDecoration(
                      labelText: 'Téléphone / SMS du médecin (1 fois)',
                      labelStyle: const TextStyle(fontSize: 16),
                      hintText: 'Ex: +21620123456',
                      prefixIcon: const Icon(Icons.phone_android, size: 24),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 18,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onSubmitted: (_) {
                      FocusScope.of(context).requestFocus(_passwordFocus);
                    },
                    onChanged: (_) => setState(() => _errorMessage = null),
                  ),
                ],
                const SizedBox(height: 18),
                TextField(
                  controller: _passwordController,
                  focusNode: _passwordFocus,
                  obscureText: _obscurePassword,
                  textInputAction:
                      _isLoginMode ? TextInputAction.done : TextInputAction.next,
                  style: const TextStyle(fontSize: 17),
                  decoration: InputDecoration(
                    labelText: 'Mot de passe',
                    labelStyle: const TextStyle(fontSize: 16),
                    hintText: _isLoginMode
                        ? 'Votre Mot de passe'
                        : 'Choisissez un Mot de passe',
                    prefixIcon: const Icon(Icons.lock_outline, size: 24),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 18,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                        size: 24,
                      ),
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                    ),
                  ),
                  onSubmitted: (_) {
                    if (_isLoginMode) {
                      _submitForm();
                    } else {
                      FocusScope.of(context).requestFocus(_confirmFocus);
                    }
                  },
                  onChanged: (_) => setState(() => _errorMessage = null),
                ),
                if (!_isLoginMode) ...[
                  const SizedBox(height: 18),
                  TextField(
                    controller: _confirmPasswordController,
                    focusNode: _confirmFocus,
                    obscureText: _obscureConfirm,
                    textInputAction: TextInputAction.done,
                    style: const TextStyle(fontSize: 17),
                    decoration: InputDecoration(
                      labelText: 'Confirmer le mot de passe',
                      labelStyle: const TextStyle(fontSize: 16),
                      prefixIcon: const Icon(Icons.lock_reset_outlined, size: 24),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 18,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirm
                              ? Icons.visibility
                              : Icons.visibility_off,
                          size: 24,
                        ),
                        onPressed: () {
                          setState(() => _obscureConfirm = !_obscureConfirm);
                        },
                      ),
                    ),
                    onSubmitted: (_) => _submitForm(),
                    onChanged: (_) => setState(() => _errorMessage = null),
                  ),
                ],
                if (_errorMessage != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const SizedBox(height: 28),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          _hasInput ? primaryBlue : const Color(0xFFE9ECEF),
                      foregroundColor:
                          _hasInput ? Colors.white : const Color(0xFF6C757D),
                      elevation: _hasInput ? 2 : 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _isLoginMode ? 'Se connecter' : 'Créer mon compte',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => _switchMode(!_isLoginMode),
                  child: Text(
                    _isLoginMode
                        ? 'Créer un compte'
                        : 'Déjà un compte ? Se connecter',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}