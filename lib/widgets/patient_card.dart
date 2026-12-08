import 'package:flutter/material.dart';
import '../models/patient.dart';

class PatientCard extends StatelessWidget {
  final Patient patient;
  final VoidCallback onTap;

  const PatientCard({
    super.key,
    required this.patient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isFemale = patient.gender.toLowerCase() == 'femme';
    final hasAppointment =
        patient.nextAppointment != null && patient.nextAppointment!.trim().isNotEmpty;
    final hasReason =
        patient.appointmentReason != null && patient.appointmentReason!.trim().isNotEmpty;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      elevation: 1.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: patient.urgentFollowUp
              ? const Color(0xFFD9534F).withValues(alpha: 0.45)
              : Colors.grey.shade300,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: isFemale
                    ? const Color(0xFFE91E63).withValues(alpha: 0.14)
                    : const Color(0xFF0D6EFD).withValues(alpha: 0.14),
                child: Icon(
                  isFemale ? Icons.person_outline : Icons.person,
                  color: isFemale
                      ? const Color(0xFFE91E63)
                      : const Color(0xFF0D6EFD),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            patient.fullName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (patient.urgentFollowUp)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD9534F).withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Suivi urgent',
                              style: TextStyle(
                                color: Color(0xFFD9534F),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'N° ${patient.numero} • ${patient.age} ans • ${patient.gender}',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${patient.notes.length} note(s) clinique(s)',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF0D6EFD),
                      ),
                    ),
                    if (hasAppointment) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.event_available_rounded,
                            size: 14,
                            color: patient.urgentFollowUp
                                ? const Color(0xFFD9534F)
                                : const Color(0xFFE67E22),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              hasReason
                                  ? 'RDV : ${patient.nextAppointment} • ${patient.appointmentReason}'
                                  : 'RDV : ${patient.nextAppointment}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: patient.urgentFollowUp
                                    ? const Color(0xFFD9534F)
                                    : const Color(0xFFB45309),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}