import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../core/constants/app_colors.dart';
import '../../core/models/requete_model.dart';
import 'detail_requete_juridiction_screen.dart';

class CalendrierScreen extends StatefulWidget {
  final List<RequeteModel> requetes;
  const CalendrierScreen({super.key, required this.requetes});

  @override
  State<CalendrierScreen> createState() => _CalendrierScreenState();
}

class _CalendrierScreenState extends State<CalendrierScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _format = CalendarFormat.month;

  /// Map date (sans heure) → liste de requêtes
  late Map<DateTime, List<RequeteModel>> _eventMap;

  @override
  void initState() {
    super.initState();
    _buildEventMap();
    _selectedDay = DateTime.now();
  }

  @override
  void didUpdateWidget(CalendrierScreen old) {
    super.didUpdateWidget(old);
    if (old.requetes != widget.requetes) _buildEventMap();
  }

  void _buildEventMap() {
    _eventMap = {};
    for (final r in widget.requetes) {
      if (r.dateAudience == null) continue;
      final key = _normalize(r.dateAudience!);
      _eventMap.putIfAbsent(key, () => []).add(r);
    }
  }

  DateTime _normalize(DateTime d) => DateTime(d.year, d.month, d.day);

  List<RequeteModel> _eventsForDay(DateTime day) =>
      _eventMap[_normalize(day)] ?? [];

  List<RequeteModel> get _selectedEvents =>
      _selectedDay != null ? _eventsForDay(_selectedDay!) : [];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Calendrier
        Container(
          color: Colors.white,
          child: TableCalendar<RequeteModel>(
            locale: 'fr_FR',
            firstDay: DateTime(2024),
            lastDay: DateTime(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            calendarFormat: _format,
            availableCalendarFormats: const {
              CalendarFormat.month: 'Mois',
              CalendarFormat.twoWeeks: '2 semaines',
              CalendarFormat.week: 'Semaine',
            },
            eventLoader: _eventsForDay,
            startingDayOfWeek: StartingDayOfWeek.monday,
            headerStyle: HeaderStyle(
              titleCentered: true,
              formatButtonVisible: true,
              formatButtonShowsNext: false,
              titleTextStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: AppColors.textPrimary,
              ),
              formatButtonDecoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              formatButtonTextStyle: const TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              leftChevronIcon: const Icon(Icons.chevron_left,
                  color: AppColors.primary),
              rightChevronIcon: const Icon(Icons.chevron_right,
                  color: AppColors.primary),
            ),
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              selectedDecoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              markerDecoration: const BoxDecoration(
                color: AppColors.statusAudience,
                shape: BoxShape.circle,
              ),
              markerSize: 6,
              markersMaxCount: 3,
              outsideDaysVisible: false,
              weekendTextStyle: const TextStyle(color: AppColors.secondary),
            ),
            daysOfWeekStyle: const DaysOfWeekStyle(
              weekdayStyle: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              weekendStyle: TextStyle(
                color: AppColors.secondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            onDaySelected: (selected, focused) {
              setState(() {
                _selectedDay = selected;
                _focusedDay = focused;
              });
            },
            onFormatChanged: (fmt) => setState(() => _format = fmt),
            onPageChanged: (day) => setState(() => _focusedDay = day),
          ),
        ),

        const Divider(height: 1),

        // En-tête de la liste du jour sélectionné
        if (_selectedDay != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: AppColors.background,
            child: Row(
              children: [
                const Icon(Icons.event, size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  _selectedEvents.isEmpty
                      ? 'Aucune audience ce jour'
                      : '${_selectedEvents.length} audience(s) — '
                          '${DateFormat('EEEE d MMMM', 'fr_FR').format(_selectedDay!)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: _selectedEvents.isEmpty
                        ? AppColors.textSecondary
                        : AppColors.primary,
                  ),
                ),
              ],
            ),
          ),

        // Liste des audiences du jour
        Expanded(
          child: _selectedEvents.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.event_available,
                          size: MediaQuery.of(context).size.width > 400 ? 56 : 40,
                          color: AppColors.primary.withOpacity(0.2)),
                      const SizedBox(height: 12),
                      Text(
                        _eventsTotal == 0
                            ? 'Aucune audience programmée'
                            : 'Aucune audience ce jour',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 14),
                      ),
                      if (_eventsTotal > 0) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Sélectionnez un jour avec un point violet',
                          style: TextStyle(
                              color: AppColors.textLight, fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _selectedEvents.length,
                  itemBuilder: (_, i) =>
                      _AudienceTile(requete: _selectedEvents[i]),
                ),
        ),
      ],
    );
  }

  int get _eventsTotal => _eventMap.values.fold(0, (s, l) => s + l.length);
}

class _AudienceTile extends StatelessWidget {
  final RequeteModel requete;
  const _AudienceTile({required this.requete});

  @override
  Widget build(BuildContext context) {
    final fmtHeure = DateFormat('HH:mm', 'fr_FR');
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 0,
      color: Colors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                DetailRequeteJuridictionScreen(requete: requete),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Heure
              Container(
                width: MediaQuery.of(context).size.width > 360 ? 52 : 44,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.statusAudience.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.access_time,
                        size: 14, color: AppColors.statusAudience),
                    const SizedBox(height: 2),
                    Text(
                      requete.dateAudience != null
                          ? fmtHeure.format(requete.dateAudience!)
                          : '--:--',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.statusAudience,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Infos
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      requete.titre,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Me ${requete.avocatNom}',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12),
                    ),
                    if (requete.salleAudience != null) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.room,
                              size: 12, color: AppColors.textLight),
                          const SizedBox(width: 4),
                          Text(
                            requete.salleAudience!,
                            style: const TextStyle(
                                color: AppColors.textLight, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  color: AppColors.textLight, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
