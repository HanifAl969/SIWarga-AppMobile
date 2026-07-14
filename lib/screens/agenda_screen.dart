import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/agenda_provider.dart';
import 'add_agenda_screen.dart';
import '../widgets/empty_state.dart';

class AgendaScreen extends StatelessWidget {
  const AgendaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final agendaProv = context.watch<AgendaProvider>();
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Agenda')),
      body: agendaProv.agendaList.isEmpty
          ? const EmptyState(
              icon: Icons.event,
              title: 'Belum ada agenda',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: agendaProv.agendaList.length,
              itemBuilder: (context, index) {
                final a = agendaProv.agendaList[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Icon(Icons.event,
                          color: theme.colorScheme.onPrimaryContainer),
                    ),
                    title: Text(a.title,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.date),
                        if (a.time.isNotEmpty)
                          Text('Pukul ${a.time}',
                              style: const TextStyle(fontSize: 12)),
                        if (a.location.isNotEmpty)
                          Text(a.location,
                              style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
      floatingActionButton: auth.isAdmin
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddAgendaScreen()),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
