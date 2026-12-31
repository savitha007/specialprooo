import 'package:material_ui/material_ui.dart';

import '../providers/app_state.dart';
import '../widgets/responsive_page_body.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final appointments = state.appointments;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Therapy Schedule')),
      body: ResponsivePageBody(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 760 ? 2 : 1;

            if (columns == 1) {
              return ListView.separated(
                itemCount: appointments.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _AppointmentCard(
                  title: appointments[index].title,
                  specialist: appointments[index].specialist,
                  dateLabel: appointments[index].dateLabel,
                  timeLabel: appointments[index].timeLabel,
                  location: appointments[index].location,
                  type: appointments[index].type,
                  colorScheme: colorScheme,
                  textTheme: textTheme,
                ),
              );
            }

            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.9,
              ),
              itemCount: appointments.length,
              itemBuilder: (context, index) => _AppointmentCard(
                title: appointments[index].title,
                specialist: appointments[index].specialist,
                dateLabel: appointments[index].dateLabel,
                timeLabel: appointments[index].timeLabel,
                location: appointments[index].location,
                type: appointments[index].type,
                colorScheme: colorScheme,
                textTheme: textTheme,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({
    required this.title,
    required this.specialist,
    required this.dateLabel,
    required this.timeLabel,
    required this.location,
    required this.type,
    required this.colorScheme,
    required this.textTheme,
  });

  final String title;
  final String specialist;
  final String dateLabel;
  final String timeLabel;
  final String location;
  final String type;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Chip(
              label: Text(type),
              backgroundColor: colorScheme.secondaryContainer,
              side: BorderSide.none,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(specialist, style: textTheme.bodyMedium),
            const Spacer(),
            Row(
              children: [
                const Icon(Icons.schedule, size: 16),
                const SizedBox(width: 6),
                Text('$dateLabel • $timeLabel'),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(location, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
