import 'clinical_note.dart';

class Patient {
  final String id;
  final String numero;
  final String fullName;
  final int age;
  final String gender; // Femme, Homme
  final String phone;
  final bool urgentFollowUp;
  final String? nextAppointment; // ex: "2026-12-12 09:30"
  final String? appointmentReason; // ex: "Contrôle / Suivi urgent"
  final List<ClinicalNote> notes;

  Patient({
    required this.id,
    required this.numero,
    required this.fullName,
    required this.age,
    required this.gender,
    required this.phone,
    required this.urgentFollowUp,
    this.nextAppointment,
    this.appointmentReason,
    required this.notes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'numero': numero,
        'fullName': fullName,
        'age': age,
        'gender': gender,
        'phone': phone,
        'urgentFollowUp': urgentFollowUp,
        'nextAppointment': nextAppointment,
        'appointmentReason': appointmentReason,
        'notes': notes.map((n) => n.toJson()).toList(),
      };

  factory Patient.fromJson(Map<String, dynamic> json) => Patient(
        id: json['id'] as String,
        numero: json['numero'] as String,
        fullName: json['fullName'] as String,
        age: json['age'] as int,
        gender: json['gender'] as String,
        phone: json['phone'] as String,
        urgentFollowUp: json['urgentFollowUp'] as bool,
        nextAppointment: json['nextAppointment'] as String?,
        appointmentReason: json['appointmentReason'] as String?,
        notes: (json['notes'] as List<dynamic>? ?? [])
            .map((e) => ClinicalNote.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

final List<Patient> initialPatients = [
  Patient(
    id: 'p1',
    numero: '1042',
    fullName: 'Amira Ben Ali',
    age: 34,
    gender: 'Femme',
    phone: '+21620111222',
    urgentFollowUp: true,
    nextAppointment: '2026-12-10 09:30',
    appointmentReason: 'Contrôle tensionnel & bilan sanguin',
    notes: [
      ClinicalNote(
        id: 'n1',
        type: 'Consultation',
        content: 'Fatigue persistante et controle tensionnel.',
        createdAt: '2026-11-28 10:15',
      ),
      ClinicalNote(
        id: 'n2',
        type: 'Traitement',
        content: 'Bilan sanguin complet + repos recommande.',
        createdAt: '2026-11-28 10:20',
      ),
    ],
  ),
  Patient(
    id: 'p2',
    numero: '1089',
    fullName: 'Youssef Trabelsi',
    age: 8,
    gender: 'Homme',
    phone: '+21620333444',
    urgentFollowUp: false,
    notes: [
      ClinicalNote(
        id: 'n3',
        type: 'Suivi',
        content: 'Evolution favorable, fievre disparue.',
        createdAt: '2026-11-29 14:05',
      ),
    ],
  ),
  Patient(
    id: 'p3',
    numero: '1115',
    fullName: 'Salma Gharbi',
    age: 52,
    gender: 'Femme',
    phone: '+21620555666',
    urgentFollowUp: true,
    nextAppointment: '2026-12-07 11:00',
    appointmentReason: 'Réévaluation douleur articulaire',
    notes: [
      ClinicalNote(
        id: 'n4',
        type: 'Consultation',
        content: 'Douleur articulaire matinale, suivi dans 7 jours.',
        createdAt: '2026-11-30 09:40',
      ),
    ],
  ),
];