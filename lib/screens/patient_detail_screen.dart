import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/clinical_note.dart';
import '../models/patient.dart';
import '../widgets/note_tile.dart';

class PatientDetailScreen extends StatefulWidget {
  final Patient patient;
  final String? doctorNumero;
  final String? doctorGmail;
  final String? doctorPhone;

  const PatientDetailScreen({
    super.key,
    required this.patient,
    this.doctorNumero,
    this.doctorGmail,
    this.doctorPhone,
  });

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen> {
  static const List<String> _filterOptions = [
    'Tout',
    'Consultation',
    'Traitement',
    'Suivi',
  ];

  late bool _urgentFollowUp;
  late String? _nextAppointment;
  late String? _appointmentReason;
  late List<ClinicalNote> _notes;
  String _selectedFilter = 'Tout';
  String _doctorEmail = '';
  String _doctorPhone = '';
  bool _hasChanges = false;

  String get _normalizedDoctorId {
    return (widget.doctorNumero ?? 'default')
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_');
  }

  String get _doctorEmailKey => 'clinix_doctor_gmail_v1_$_normalizedDoctorId';
  String get _doctorPhoneKey => 'clinix_doctor_phone_v1_$_normalizedDoctorId';

  @override
  void initState() {
    super.initState();
    _urgentFollowUp = widget.patient.urgentFollowUp;
    _nextAppointment = widget.patient.nextAppointment;
    _appointmentReason = widget.patient.appointmentReason;
    _notes = List<ClinicalNote>.from(widget.patient.notes);
    _doctorEmail = (widget.doctorGmail ?? '').trim();
    _doctorPhone = (widget.doctorPhone ?? '').trim();
    _loadDoctorContact();
  }

  Future<void> _loadDoctorContact() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString(_doctorEmailKey);
    final savedPhone = prefs.getString(_doctorPhoneKey);

    if (savedEmail != null && savedEmail.trim().isNotEmpty) {
      _doctorEmail = savedEmail.trim();
    } else if (_doctorEmail.isNotEmpty) {
      await prefs.setString(_doctorEmailKey, _doctorEmail);
    }

    if (savedPhone != null && savedPhone.trim().isNotEmpty) {
      _doctorPhone = savedPhone.trim();
    } else if (_doctorPhone.isNotEmpty) {
      await prefs.setString(_doctorPhoneKey, _doctorPhone);
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _saveDoctorContact({String? email, String? phone}) async {
    final prefs = await SharedPreferences.getInstance();
    if (email != null) {
      final clean = email.trim();
      _doctorEmail = clean;
      await prefs.setString(_doctorEmailKey, clean);
    }
    if (phone != null) {
      final cleanPhone = phone.trim();
      _doctorPhone = cleanPhone;
      await prefs.setString(_doctorPhoneKey, cleanPhone);
    }
    if (mounted) {
      setState(() {});
    }
  }

  List<ClinicalNote> get _filteredNotes {
    if (_selectedFilter == 'Tout') return _notes;
    return _notes.where((n) => n.type == _selectedFilter).toList();
  }

  int _countByType(String type) {
    if (type == 'Tout') return _notes.length;
    return _notes.where((n) => n.type == type).length;
  }

  String _hintForType(String type) {
    switch (type) {
      case 'Traitement':
        return 'Médicaments, posologie, durée du traitement...';
      case 'Suivi':
        return 'Prochain rendez-vous, évolution, contrôle...';
      default:
        return 'Symptômes, examen clinique, diagnostic...';
    }
  }

  Patient _buildUpdatedPatient() {
    return Patient(
      id: widget.patient.id,
      numero: widget.patient.numero,
      fullName: widget.patient.fullName,
      age: widget.patient.age,
      gender: widget.patient.gender,
      phone: widget.patient.phone,
      urgentFollowUp: _urgentFollowUp,
      nextAppointment: _nextAppointment,
      appointmentReason: _appointmentReason,
      notes: List<ClinicalNote>.from(_notes),
    );
  }

  String _formatDateTime(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $h:$min';
  }

  DateTime? _parseAppointmentDateTime() {
    final raw = (_nextAppointment ?? '').trim();
    if (raw.isEmpty) return null;
    final normalized = raw.contains('T') ? raw : raw.replaceFirst(' ', 'T');
    return DateTime.tryParse(normalized);
  }

  String _formatGoogleCalendarDate(DateTime dt) {
    final utc = dt.toUtc();
    final y = utc.year.toString().padLeft(4, '0');
    final m = utc.month.toString().padLeft(2, '0');
    final d = utc.day.toString().padLeft(2, '0');
    final h = utc.hour.toString().padLeft(2, '0');
    final min = utc.minute.toString().padLeft(2, '0');
    final s = utc.second.toString().padLeft(2, '0');
    return '$y$m${d}T$h$min${s}Z';
  }

  String _buildReminderSubject() {
    final p = widget.patient;
    final tag = _urgentFollowUp ? 'SUIVI URGENT' : 'Rappel RDV';
    return '[ClinixCare - $tag] ${p.fullName} (Dossier N° ${p.numero})';
  }

  String _buildReminderBody() {
    final p = widget.patient;
    final rdv = (_nextAppointment != null && _nextAppointment!.isNotEmpty)
        ? _nextAppointment!
        : 'Non précisée';
    final motif =
        (_appointmentReason != null && _appointmentReason!.isNotEmpty)
            ? _appointmentReason!
            : 'Contrôle / Suivi';
    final statut = _urgentFollowUp ? 'Oui (Urgent)' : 'Standard';

    return 'Rappel de suivi patient — Pédiatrie PMI • Polyclinique CNSS Sfax\n\n'
        'Patient : ${p.fullName}\n'
        'N° Dossier : ${p.numero}\n'
        'Âge / Genre : ${p.age} ans • ${p.gender}\n'
        'Téléphone patient : ${p.phone}\n'
        'Suivi urgent : $statut\n'
        'Date & heure prévues : $rdv\n'
        'Motif : $motif';
  }

  Future<void> _ensureDoctorContactSaved() async {
    final needsEmail = _doctorEmail.trim().isEmpty;
    final needsPhone = _doctorPhone.trim().isEmpty;
    if (!needsEmail && !needsPhone) return;

    final emailCtrl = TextEditingController(text: _doctorEmail);
    final phoneCtrl = TextEditingController(text: _doctorPhone);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Coordonnées du médecin (1 seule fois)'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (needsEmail)
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Gmail du médecin',
                    hintText: 'exemple@gmail.com',
                    border: OutlineInputBorder(),
                  ),
                ),
              if (needsEmail && needsPhone) const SizedBox(height: 12),
              if (needsPhone)
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Téléphone / SMS du médecin',
                    hintText: '+21620123456',
                    border: OutlineInputBorder(),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Plus tard'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _saveDoctorContact(
        email: emailCtrl.text.trim(),
        phone: phoneCtrl.text.trim(),
      );
    }

    emailCtrl.dispose();
    phoneCtrl.dispose();
  }

  Future<void> _triggerAutomaticReminders(DateTime scheduledDt) async {
    await _ensureDoctorContactSaved();

    final subject = _buildReminderSubject();
    final body = _buildReminderBody();

    // 1) تذكير Gmail على إيميل الطبيب
    if (_doctorEmail.trim().isNotEmpty) {
      final gmailWebUri = Uri.https('mail.google.com', '/mail/', {
        'view': 'cm',
        'fs': '1',
        'to': _doctorEmail.trim(),
        'su': subject,
        'body': body,
      });
      if (await canLaunchUrl(gmailWebUri)) {
        await launchUrl(gmailWebUri, mode: LaunchMode.externalApplication);
      }
    }

    // 2) تذكير SMS على رقم الطبيب
    final cleanDoctorPhone = _doctorPhone.replaceAll(RegExp(r'\s+'), '');
    if (cleanDoctorPhone.isNotEmpty) {
      final smsUri = Uri(
        scheme: 'sms',
        path: cleanDoctorPhone,
        queryParameters: {'body': '$subject — ${_formatDateTime(scheduledDt)}'},
      );
      if (await canLaunchUrl(smsUri)) {
        await launchUrl(smsUri);
      }
    }

    // 3) تنبيه الموعد في التقويم / الهاتف
    final endDt = scheduledDt.add(const Duration(minutes: 30));
    final calUri = Uri.https('calendar.google.com', '/calendar/render', {
      'action': 'TEMPLATE',
      'text': subject,
      'dates':
          '${_formatGoogleCalendarDate(scheduledDt)}/${_formatGoogleCalendarDate(endDt)}',
      'details': body,
      'location': 'Polyclinique CNSS Sfax',
    });
    if (await canLaunchUrl(calUri)) {
      await launchUrl(calUri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _pickAppointmentDialog() async {
    final parsedInitial = _parseAppointmentDateTime();
    final initialDt =
        parsedInitial ?? DateTime.now().add(const Duration(days: 1));
    DateTime pickedDate =
        DateTime(initialDt.year, initialDt.month, initialDt.day);
    TimeOfDay pickedTime = parsedInitial != null
        ? TimeOfDay.fromDateTime(parsedInitial)
        : const TimeOfDay(hour: 9, minute: 0);
    final reasonController =
        TextEditingController(text: _appointmentReason ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final dateLabel =
                '${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}';
            final timeLabel =
                '${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}';

            return AlertDialog(
              title: const Text('Programmer le rappel de retour'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Date de retour'),
                    subtitle: Text(dateLabel),
                    trailing: const Icon(Icons.edit_calendar_outlined),
                    onTap: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: pickedDate,
                        firstDate: DateTime(2024),
                        lastDate: DateTime(2035),
                      );
                      if (d != null) {
                        setDialogState(() => pickedDate = d);
                      }
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.access_time),
                    title: const Text('Heure'),
                    subtitle: Text(timeLabel),
                    trailing: const Icon(Icons.schedule),
                    onTap: () async {
                      final t = await showTimePicker(
                        context: context,
                        initialTime: pickedTime,
                      );
                      if (t != null) {
                        setDialogState(() => pickedTime = t);
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: reasonController,
                    decoration: const InputDecoration(
                      labelText: 'Motif / Suivi',
                      hintText: 'Ex: Contrôle fièvre / Résultats',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                if (_nextAppointment != null && _nextAppointment!.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _nextAppointment = null;
                        _appointmentReason = null;
                        _hasChanges = true;
                      });
                      Navigator.pop(dialogContext, false);
                    },
                    child: const Text(
                      'Effacer',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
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
      },
    );

    final reasonText = reasonController.text.trim();
    reasonController.dispose();

    if (saved == true) {
      final combined = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
      setState(() {
        _nextAppointment = _formatDateTime(combined);
        _appointmentReason = reasonText.isEmpty ? null : reasonText;
        _hasChanges = true;
      });

      await _triggerAutomaticReminders(combined);
    }
  }

  Future<void> _showAddNoteDialog() async {
    String selectedType =
        _selectedFilter == 'Tout' ? 'Consultation' : _selectedFilter;
    final contentController = TextEditingController();

    final createdNote = await showDialog<ClinicalNote>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Nouvelle Note Clinique'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedType,
                    decoration: const InputDecoration(
                      labelText: 'Type de note',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Consultation',
                        child: Text('Consultation'),
                      ),
                      DropdownMenuItem(
                        value: 'Traitement',
                        child: Text('Traitement'),
                      ),
                      DropdownMenuItem(
                        value: 'Suivi',
                        child: Text('Suivi'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedType = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: contentController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Contenu clinique',
                      hintText: _hintForType(selectedType),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final text = contentController.text.trim();
                    if (text.isEmpty) return;
                    final now = DateTime.now();
                    final formatted = _formatDateTime(now);

                    Navigator.pop(
                      dialogContext,
                      ClinicalNote(
                        id: 'n_${now.millisecondsSinceEpoch}',
                        type: selectedType,
                        content: text,
                        createdAt: formatted,
                      ),
                    );
                  },
                  child: const Text('Ajouter'),
                ),
              ],
            );
          },
        );
      },
    );

    contentController.dispose();

    if (createdNote != null) {
      setState(() {
        _notes.insert(0, createdNote);
        _hasChanges = true;
      });
    }
  }

  void _deleteNote(String noteId) {
    setState(() {
      _notes.removeWhere((n) => n.id == noteId);
      _hasChanges = true;
    });
  }

  void _popWithResult() {
    Navigator.pop(context, _hasChanges ? _buildUpdatedPatient() : null);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.patient;
    final visibleNotes = _filteredNotes;
    final hasRdv =
        _nextAppointment != null && _nextAppointment!.trim().isNotEmpty;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _popWithResult();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(p.fullName),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _popWithResult,
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _showAddNoteDialog,
          icon: const Icon(Icons.note_add),
          label: const Text('Note'),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 84),
              children: [
                Card(
                  margin: const EdgeInsets.all(16),
                  elevation: 1.5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dossier N° ${p.numero}',
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${p.age} ans • ${p.gender} • ${p.phone}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 14),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Suivi urgent',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          value: _urgentFollowUp,
                          onChanged: (val) {
                            setState(() {
                              _urgentFollowUp = val;
                              _hasChanges = true;
                            });
                          },
                        ),
                        const Divider(height: 24),
                        Row(
                          children: [
                            const Icon(
                              Icons.notifications_active_outlined,
                              size: 20,
                              color: Color(0xFF0D6EFD),
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Rappel automatique (Gmail & SMS / Agenda)',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: _pickAppointmentDialog,
                              icon: const Icon(Icons.edit_calendar, size: 18),
                              label: Text(hasRdv ? 'Modifier' : 'Date RDV'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          hasRdv
                              ? (_appointmentReason != null &&
                                      _appointmentReason!.trim().isNotEmpty)
                                  ? 'Prévu le : $_nextAppointment • $_appointmentReason'
                                  : 'Prévu le : $_nextAppointment'
                              : 'Aucune date de retour définie pour le moment.',
                          style: TextStyle(
                            fontSize: 13.5,
                            color: hasRdv
                                ? const Color(0xFFB45309)
                                : Colors.grey.shade700,
                            fontWeight:
                                hasRdv ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  child: Text(
                    'Notes cliniques (${_notes.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Row(
                    children: _filterOptions.map((option) {
                      final selected = _selectedFilter == option;
                      final count = _countByType(option);
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('$option ($count)'),
                          selected: selected,
                          onSelected: (_) {
                            setState(() => _selectedFilter = option);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 6),
                if (visibleNotes.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        _selectedFilter == 'Tout'
                            ? 'Aucune note clinique pour ce patient.'
                            : 'Aucune note de type "$_selectedFilter".',
                      ),
                    ),
                  )
                else
                  ...visibleNotes.map(
                    (note) => NoteTile(
                      note: note,
                      onDelete: () => _deleteNote(note.id),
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