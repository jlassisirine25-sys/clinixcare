import 'package:flutter/material.dart';
import '../models/clinical_note.dart';

class NoteTile extends StatelessWidget {
  final ClinicalNote note;
  final VoidCallback onDelete;

  const NoteTile({
    super.key,
    required this.note,
    required this.onDelete,
  });

  Color _badgeColor() {
    switch (note.type) {
      case 'Traitement':
        return const Color(0xFF198754);
      case 'Suivi':
        return const Color(0xFFD97706);
      default:
        return const Color(0xFF0D6EFD);
    }
  }

  IconData _typeIcon() {
    switch (note.type) {
      case 'Traitement':
        return Icons.medication_outlined;
      case 'Suivi':
        return Icons.event_available_outlined;
      default:
        return Icons.medical_information_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _badgeColor();
    final icon = _typeIcon();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withValues(alpha: 0.22)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 15, color: color),
                      const SizedBox(width: 5),
                      Text(
                        note.type,
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    note.createdAt,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  tooltip: 'Supprimer',
                  onPressed: onDelete,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              note.content,
              style: const TextStyle(fontSize: 14, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }
}