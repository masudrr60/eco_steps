import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';

import '../controllers/app_controller.dart';
import '../widgets/app_bottom_navigation.dart';
import '../widgets/badge_card.dart';

/// Dashboard screen showing user progress, badges, and activity history
class DashboardScreen extends StatelessWidget {
  static const String route = '/dashboard';
  
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildScoreCard(context),
          const SizedBox(height: 16),
          _buildBadgesSection(context),
          const SizedBox(height: 16),
          _buildActivityHistory(context),
        ],
      ),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 1),
    );
  }

  Widget _buildScoreCard(BuildContext context) {
    return GetBuilder<AppController>(
      builder: (controller) {
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: Colors.green.shade50,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.eco,
                    size: 48,
                    color: Colors.green.shade700,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Green Score',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.green.shade800,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,

                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${controller.points}',
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                          fontSize:22,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                _buildNextBadgeInfo(controller.points),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNextBadgeInfo(int currentPoints) {
    String nextBadge = '';
    int pointsNeeded = 0;

    if (currentPoints < 250) {
      nextBadge = 'Bronze';
      pointsNeeded = 250 - currentPoints;
    } else if (currentPoints < 600) {
      nextBadge = 'Silver';
      pointsNeeded = 600 - currentPoints;
    } else if (currentPoints < 1000) {
      nextBadge = 'Gold';
      pointsNeeded = 1000 - currentPoints;
    } else {
      return const Column(
        children: [
          Icon(Icons.emoji_events, color: Colors.amber, size: 32),
          Text('Max Level!', style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      );
    }

    return Column(
      children: [
        Icon(
          Icons.emoji_events_outlined,
          color: Colors.grey.shade400,
          size: 32,
        ),
        Text(
          '$pointsNeeded to $nextBadge',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildBadgesSection(BuildContext context) {
    return GetBuilder<AppController>(
      builder: (controller) {
        final badges = controller.badges;

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.emoji_events,
                      color: Colors.green.shade600,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Earned Badges',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (badges.isEmpty)
                  _buildEmptyBadgesState()
                else
                  ...badges.map((badge) => BadgeCard(badge: badge)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyBadgesState() {
    return Container(
      padding: const EdgeInsets.all(24),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(
            Icons.emoji_events_outlined,
            size: 48,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            'No badges yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Complete activities to earn your first badge!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityHistory(BuildContext context) {
    return GetBuilder<AppController>(
      builder: (controller) {
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 360;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.history,
                              color: Colors.green.shade600,
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Activity History',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (!isNarrow) const SizedBox(width: 12),
                            if (!isNarrow)
                              _HistoryFilterChips(
                                value: controller.historyFilter,
                                onChanged: controller.setHistoryFilter,
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: _HistorySelectionControls(),
                        ),
                        if (isNarrow) const SizedBox(height: 12),
                        if (isNarrow)
                          _HistoryFilterChips(
                            value: controller.historyFilter,
                            onChanged: controller.setHistoryFilter,
                          ),
                      ],
                    );
                  },
                ),
              ),
              if (controller.history.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(
                        Icons.inbox_outlined,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No activities yet',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Start your eco journey by completing activities!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ..._buildHistoryList(controller),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildHistoryList(AppController controller) {
    if (controller.historyFilter == 'day') {
      final sel = controller.selectedDay;
      final dayKey = DateFormat('yyyy-MM-dd').format(sel);
      final items = controller.history
          .where((a) => DateFormat('yyyy-MM-dd').format(a.date) == dayKey)
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      int total = 0;
      for (final it in items) {
        final def = controller.activities.firstWhere((x) => x.id == it.activityId);
        total += def.points;
      }
      final dateLabel = DateFormat('EEE, MMM d, yyyy').format(sel);
      return <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            children: [
              Flexible(
              child: Text(
                dateLabel, 
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ), 
                overflow: TextOverflow.ellipsis,
              ),
            ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12)),
                child: Text('+$total', style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        ...items.map((activity) {
          final activityDef = controller.activities.firstWhere((a) => a.id == activity.activityId);
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            dense: true,
            leading: CircleAvatar(backgroundColor: Colors.green.shade100, child: Icon(Icons.check, color: Colors.green.shade600, size: 18)),
            title: Text(
              activityDef.title, 
              style: const TextStyle(fontSize: 15),
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              DateFormat('HH:mm').format(activity.date), 
              style: const TextStyle(fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Text('+${activityDef.points}', style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold)),
          );
        }),
        const Divider(height: 8),
      ];
    }

    if (controller.historyFilter == 'month') {
      final sel = controller.selectedMonth;
      final monthKey = DateFormat('yyyy-MM').format(sel);
      final Map<String, int> dayTotals = {};
      for (final item in controller.history) {
        final mk = DateFormat('yyyy-MM').format(item.date);
        if (mk != monthKey) continue;
        final dayKey = DateFormat('yyyy-MM-dd').format(item.date);
        final def = controller.activities.firstWhere((a) => a.id == item.activityId);
        dayTotals.update(dayKey, (v) => v + def.points, ifAbsent: () => def.points);
      }
      final entries = dayTotals.entries.toList()
        ..sort((a, b) => b.key.compareTo(a.key));
      return entries.map((e) => ListTile(
        leading: const Icon(Icons.calendar_today, color: Colors.green),
        title: Text(DateFormat('EEE, MMM d').format(DateTime.parse(e.key)), overflow: TextOverflow.ellipsis),
        trailing: Text('+${e.value}', style: const TextStyle(fontWeight: FontWeight.bold)),
      )).toList();
    }

    // year
    final selYear = controller.selectedYear;
    final Map<String, int> monthTotals = {};
    for (final item in controller.history) {
      final y = item.date.year;
      if (y != selYear) continue;
      final key = DateFormat('yyyy-MM').format(item.date);
      final def = controller.activities.firstWhere((a) => a.id == item.activityId);
      monthTotals.update(key, (v) => v + def.points, ifAbsent: () => def.points);
    }
    final entries = monthTotals.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));
    return entries.map((e) => ListTile(
      leading: const Icon(Icons.calendar_month, color: Colors.green),
      title: Text(DateFormat('MMMM').format(DateTime.parse('${e.key}-01'))),
      trailing: Text('+${e.value}', style: const TextStyle(fontWeight: FontWeight.bold)),
    )).toList();
  }


}
/// Chips to select history filter: day, month, year
class _HistoryFilterChips extends StatelessWidget {
  final String value;
  final void Function(String) onChanged;

  const _HistoryFilterChips({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final items = const [
      {'key': 'day', 'label': 'Day'},
      {'key': 'month', 'label': 'Month'},
      {'key': 'year', 'label': 'Year'},
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((it) {
        final String key = it['key'] as String;
        final String label = it['label'] as String;
        final selected = value == key;
        return ChoiceChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) => onChanged(key),
          selectedColor: Colors.green,
          labelStyle: TextStyle(
            color: selected ? Colors.white : Colors.green.shade800,
            fontWeight: FontWeight.w600,
          ),
          backgroundColor: Colors.green.shade50,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: selected ? Colors.green : Colors.green.shade200),
          ),
        );
      }).toList(),
    );
  }
}

/// Controls to select specific day, month, or year based on current filter
class _HistorySelectionControls extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<AppController>(builder: (controller) {
      final filter = controller.historyFilter;
      if (filter == 'day') {
        final sel = controller.selectedDay;
        final label = DateFormat('EEE, MMM d, yyyy').format(sel);
        return Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            _NavButton(icon: Icons.chevron_left, onTap: () {
              controller.setHistoryDay(sel.subtract(const Duration(days: 1)));
            }),
            OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today, size: 18),
              label: Text(label, overflow: TextOverflow.ellipsis),
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: sel,
                  firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (picked != null) controller.setHistoryDay(picked);
              },
            ),
            _NavButton(icon: Icons.chevron_right, onTap: () {
              controller.setHistoryDay(sel.add(const Duration(days: 1)));
            }),
          ],
        );
      }
      if (filter == 'month') {
        final sel = controller.selectedMonth;
        final label = DateFormat('MMMM yyyy').format(sel);
        return Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            _NavButton(icon: Icons.chevron_left, onTap: () {
              controller.setHistoryMonth(DateTime(sel.year, sel.month - 1, 1));
            }),
            OutlinedButton.icon(
              icon: const Icon(Icons.calendar_month, size: 18),
              label: Text(label, overflow: TextOverflow.ellipsis),
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: sel,
                  firstDate: DateTime(DateTime.now().year - 5, 1, 1),
                  lastDate: DateTime(DateTime.now().year + 1, 12, 31),
                  initialEntryMode: DatePickerEntryMode.calendarOnly,
                );
                if (picked != null) {
                  controller.setHistoryMonth(DateTime(picked.year, picked.month, 1));
                }
              },
            ),
            _NavButton(icon: Icons.chevron_right, onTap: () {
              controller.setHistoryMonth(DateTime(sel.year, sel.month + 1, 1));
            }),
          ],
        );
      }
      // year filter
      final selYear = controller.selectedYear;
      final startYear = (selYear - 5);
      final endYear = (selYear + 5);
      final years = List<int>.generate(endYear - startYear + 1, (i) => startYear + i);
      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          _NavButton(icon: Icons.chevron_left, onTap: () {
            controller.setHistoryYear(selYear - 1);
          }),
          DropdownButton<int>(
            value: selYear,
            onChanged: (v) {
              if (v != null) controller.setHistoryYear(v);
            },
            items: years.map((y) => DropdownMenuItem<int>(value: y, child: Text(y.toString()))).toList(),
          ),
          _NavButton(icon: Icons.chevron_right, onTap: () {
            controller.setHistoryYear(selYear + 1);
          }),
        ],
      );
    });
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _NavButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Ink(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.green.shade200),
          borderRadius: BorderRadius.circular(8),
          color: Colors.green.shade50,
        ),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 20, color: Colors.green.shade700),
        ),
      ),
    );
  }
}
