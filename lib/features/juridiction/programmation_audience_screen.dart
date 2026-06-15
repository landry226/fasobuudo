import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/requete_model.dart';
import '../../core/providers/requete_provider.dart';
import '../../widgets/app_button.dart';

class ProgrammationAudienceScreen extends StatefulWidget {
  final RequeteModel requete;
  const ProgrammationAudienceScreen({super.key, required this.requete});

  @override
  State<ProgrammationAudienceScreen> createState() =>
      _ProgrammationAudienceScreenState();
}

class _ProgrammationAudienceScreenState
    extends State<ProgrammationAudienceScreen> {
  DateTime? _dateAudience;
  final _salleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  final List<String> _sallesDisponibles = [
    'Salle d\'audience N°1',
    'Salle d\'audience N°2',
    'Salle d\'audience N°3',
    'Grande salle d\'audience',
    'Chambre du conseil',
    'Salle de délibéré',
  ];

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 3)),
      firstDate: DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 180)),
      locale: const Locale('fr'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: const TimeOfDay(hour: 9, minute: 0),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                  primary: AppColors.primary),
            ),
            child: child!,
          );
        },
      );
      if (time != null) {
        setState(() {
          _dateAudience = DateTime(
            picked.year,
            picked.month,
            picked.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _programmer() async {
    if (_dateAudience == null) {
      _showError('Veuillez sélectionner une date d\'audience');
      return;
    }
    if (_salleCtrl.text.trim().isEmpty) {
      _showError('Veuillez indiquer la salle d\'audience');
      return;
    }

    final notes = _notesCtrl.text.trim();
    final ok = await context
        .read<RequeteProvider>()
        .programmerAudience(
          widget.requete.id,
          _dateAudience!,
          _salleCtrl.text.trim(),
          notes: notes.isEmpty ? null : notes,
        );

    if (!mounted) return;
    if (ok) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.event_available, color: AppColors.statusAudience),
              SizedBox(width: 8),
              Text('Audience programmée !'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  'L\'audience a été programmée et l\'avocat sera notifié.'),
              const SizedBox(height: 8),
              Text(
                'Date: ${DateFormat('dd/MM/yyyy à HH:mm', 'fr_FR').format(_dateAudience!)}',
                style: const TextStyle(
                  color: AppColors.statusAudience,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text('Salle: ${_salleCtrl.text}'),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Fermer'),
            ),
          ],
        ),
      );
    } else {
      _showError('Erreur lors de la programmation');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(msg), backgroundColor: AppColors.secondary),
    );
  }

  @override
  void dispose() {
    _salleCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('EEEE dd MMMM yyyy à HH:mm', 'fr_FR');
    final provider = context.watch<RequeteProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Programmer une audience'),
      ),
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dossier
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Dossier concerné',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.requete.titre,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    widget.requete.numeroReference,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12),
                  ),
                  Text(
                    'Me ${widget.requete.avocatNom}',
                    style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Date et heure
            const Text(
              'Date et heure de l\'audience',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _dateAudience != null
                        ? AppColors.statusAudience
                        : const Color(0xFFDEE2E6),
                    width: _dateAudience != null ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_month,
                      color: _dateAudience != null
                          ? AppColors.statusAudience
                          : AppColors.textSecondary,
                      size: 26,
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _dateAudience != null
                              ? fmt.format(_dateAudience!)
                              : 'Appuyer pour choisir la date',
                          style: TextStyle(
                            color: _dateAudience != null
                                ? AppColors.statusAudience
                                : AppColors.textSecondary,
                            fontWeight: _dateAudience != null
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: 14,
                          ),
                        ),
                        if (_dateAudience == null)
                          const Text(
                            'Date et heure obligatoires',
                            style: TextStyle(
                                color: AppColors.textLight,
                                fontSize: 11),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Salle
            const Text(
              'Salle d\'audience',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            const Text(
              'Sélectionnez ou saisissez la salle :',
              style: TextStyle(
                  color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _sallesDisponibles.map((s) {
                final selected = _salleCtrl.text == s;
                return GestureDetector(
                  onTap: () => setState(() => _salleCtrl.text = s),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.statusAudience
                          : AppColors.statusAudience.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected
                            ? AppColors.statusAudience
                            : AppColors.statusAudience.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      s,
                      style: TextStyle(
                        color: selected
                            ? Colors.white
                            : AppColors.statusAudience,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _salleCtrl,
              decoration: const InputDecoration(
                hintText: 'Ou saisir directement la salle',
                prefixIcon: Icon(Icons.room),
              ),
            ),
            const SizedBox(height: 24),

            // Notes
            const Text(
              'Notes / Instructions (optionnel)',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Instructions particulières pour l\'avocat...',
              ),
            ),
            const SizedBox(height: 32),

            AppButton(
              label: 'Confirmer la programmation',
              onPressed: _programmer,
              isLoading: provider.isLoading,
              icon: const Icon(Icons.event_available, size: 18),
              color: AppColors.statusAudience,
            ),
          ],
        ),
      ),
    );
  }
}
