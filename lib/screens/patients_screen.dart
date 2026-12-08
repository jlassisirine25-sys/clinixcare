import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/patient.dart';
import '../widgets/patient_card.dart';
import 'add_patient_screen.dart';
import 'login_screen.dart';
import 'patient_detail_screen.dart';

class PatientsScreen extends StatefulWidget {
  final String doctorNumero;
  final String? doctorDisplayName;
  final String? doctorGmail;
  final String? doctorPhone;

  const PatientsScreen({
    super.key,
    required this.doctorNumero,
    this.doctorDisplayName,
    this.doctorGmail,
    this.doctorPhone,
  });

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  static const String _storageKeyPrefix = 'clinix_care_patients_v1_';
  static const String _keyCenterLabel = 'clinix_center_label_v1';
  static const String _defaultCenterLabel =
      'Pédiatrie PMI • Polyclinique CNSS Sfax';

  List<Patient> _patients = [];
  late String _doctorTitle;
  late String _doctorGmail;
  late String _doctorPhone;
  String _centerLabel = _defaultCenterLabel;
  String _searchQuery = '';
  bool _onlyUrgent = false;
  bool _isLoading = true;

  String get _normalizedDoctorId {
    return widget.doctorNumero
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_');
  }

  String get _storageKey => '$_storageKeyPrefix$_normalizedDoctorId';
  String get _doctorNameKey => 'clinix_doctor_title_v1_$_normalizedDoctorId';
  String get _doctorGmailKey => 'clinix_doctor_gmail_v1_$_normalizedDoctorId';
  String get _doctorPhoneKey => 'clinix_doctor_phone_v1_$_normalizedDoctorId';

  @override
  void initState() {
    super.initState();
    final initialTitle = (widget.doctorDisplayName ?? '').trim();
    _doctorTitle =
        initialTitle.isEmpty ? widget.doctorNumero.trim() : initialTitle;
    _doctorGmail = (widget.doctorGmail ?? '').trim();
    _doctorPhone = (widget.doctorPhone ?? '').trim();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final savedDoctorTitle = prefs.getString(_doctorNameKey);
    if (savedDoctorTitle != null && savedDoctorTitle.trim().isNotEmpty) {
      _doctorTitle = savedDoctorTitle.trim();
    }

    final savedGmail = prefs.getString(_doctorGmailKey);
    if (savedGmail != null && savedGmail.trim().isNotEmpty) {
      _doctorGmail = savedGmail.trim();
    } else if (_doctorGmail.isNotEmpty) {
      await prefs.setString(_doctorGmailKey, _doctorGmail);
    }

    final savedPhone = prefs.getString(_doctorPhoneKey);
    if (savedPhone != null && savedPhone.trim().isNotEmpty) {
      _doctorPhone = savedPhone.trim();
    } else if (_doctorPhone.isNotEmpty) {
      await prefs.setString(_doctorPhoneKey, _doctorPhone);
    }

    final savedCenter = prefs.getString(_keyCenterLabel);
    if (savedCenter != null && savedCenter.trim().isNotEmpty) {
      _centerLabel = savedCenter.trim();
    }

    final rawJson = prefs.getString(_storageKey);
    if (rawJson != null && rawJson.isNotEmpty) {
      try {
        final List<dynamic> decoded = jsonDecode(rawJson) as List<dynamic>;
        _patients = decoded
            .map((item) => Patient.fromJson(item as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _patients = List<Patient>.from(initialPatients);
        await _savePatients();
      }
    } else {
      _patients = List<Patient>.from(initialPatients);
      await _savePatients();
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _savePatients() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_patients.map((p) => p.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  Future<void> _editHeaderInfoDialog() async {
    final nameController = TextEditingController(text: _doctorTitle);
    final gmailController = TextEditingController(text: _doctorGmail);
    final phoneController = TextEditingController(text: _doctorPhone);
    final centerController = TextEditingController(text: _centerLabel);

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Informations du profil & centre'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom affiché (ex: DR BENSALAH AMEL)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: gmailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Gmail du médecin',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Téléphone / SMS du médecin',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: centerController,
                decoration: const InputDecoration(
                  labelText: 'Service / Polyclinique',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );

    if (saved == true) {
      final newName = nameController.text.trim();
      final newGmail = gmailController.text.trim();
      final newPhone = phoneController.text.trim();
      final newCenter = centerController.text.trim();
      final prefs = await SharedPreferences.getInstance();

      setState(() {
        if (newName.isNotEmpty) {
          _doctorTitle = newName;
        }
        _doctorGmail = newGmail;
        _doctorPhone = newPhone;
        if (newCenter.isNotEmpty) {
          _centerLabel = newCenter;
        }
      });

      await prefs.setString(_doctorNameKey, _doctorTitle);
      await prefs.setString(_doctorGmailKey, _doctorGmail);
      await prefs.setString(_doctorPhoneKey, _doctorPhone);
      await prefs.setString(_keyCenterLabel, _centerLabel);
    }

    nameController.dispose();
    gmailController.dispose();
    phoneController.dispose();
    centerController.dispose();
  }

  List<Patient> get _filteredPatients {
    return _patients.where((p) {
      final matchesUrgent = !_onlyUrgent || p.urgentFollowUp;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          p.fullName.toLowerCase().contains(q) ||
          p.numero.toLowerCase().contains(q) ||
          p.phone.toLowerCase().contains(q);
      return matchesUrgent && matchesQuery;
    }).toList();
  }

  Future<void> _openAddPatient() async {
    final created = await Navigator.push<Patient>(
      context,
      MaterialPageRoute(builder: (_) => const AddPatientScreen()),
    );

    if (created != null) {
      setState(() {
        _patients.insert(0, created);
      });
      await _savePatients();
    }
  }

  Future<void> _openPatientDetail(Patient patient) async {
    final updated = await Navigator.push<Patient>(
      context,
      MaterialPageRoute(
        builder: (_) => PatientDetailScreen(
          patient: patient,
          doctorNumero: widget.doctorNumero,
          doctorGmail: _doctorGmail,
          doctorPhone: _doctorPhone,
        ),
      ),
    );

    if (updated != null) {
      final idx = _patients.indexWhere((p) => p.id == updated.id);
      if (idx != -1) {
        setState(() {
          _patients[idx] = updated;
        });
        await _savePatients();
      }
    }
  }

  void _logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visiblePatients = _filteredPatients;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _doctorTitle,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              _centerLabel,
              style: const TextStyle(fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Modifier profil / centre',
            onPressed: _editHeaderInfoDialog,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
            onPressed: _logout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddPatient,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Ajouter'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Rechercher par nom, numéro ou téléphone...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() => _searchQuery = ''),
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('Suivi urgent uniquement'),
                      selected: _onlyUrgent,
                      onSelected: (val) => setState(() => _onlyUrgent = val),
                    ),
                    const Spacer(),
                    Text(
                      '${visiblePatients.length} patient(s)',
                      style:
                          TextStyle(fontSize: 13, color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : visiblePatients.isEmpty
                        ? const Center(
                            child: Text('Aucun patient trouvé.'),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 84, top: 4),
                            itemCount: visiblePatients.length,
                            itemBuilder: (_, index) {
                              final patient = visiblePatients[index];
                              return PatientCard(
                                patient: patient,
                                onTap: () => _openPatientDetail(patient),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}