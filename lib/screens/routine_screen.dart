// // routine_screen.dart
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../providers/routine_provider.dart';
// import '../modeles/routine_model.dart';
// import '../sub_screens/edit_routine_sheet.dart';
// import '/sub_screens/make_routine.dart';
//
//
// class RoutineScreen extends StatelessWidget {
//   const RoutineScreen({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Routines'),
//       ),
//       body: FutureBuilder(
//         future: Provider.of<RoutineProvider>(context, listen: false).fetchRoutines(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           } else {
//             return Consumer<RoutineProvider>(
//               builder: (context, provider, _) => ListView.builder(
//                 itemCount: provider.routines.length,
//                 itemBuilder: (context, index) {
//                   final routine = provider.routines[index];
//                   return ListTile(
//                     title: Text(routine.name),
//                     subtitle: Text('${routine.begin.format(context)} - ${routine.end.format(context)}'),
//                     trailing: IconButton(
//                       icon: const Icon(Icons.edit),
//                       onPressed: () {
//                         showModalBottomSheet(
//                           context: context,
//                           builder: (context) => EditRoutineScreen(routine: routine),
//                         );
//                       },
//                     ),
//                   );
//                 },
//               ),
//             );
//           }
//         },
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           Navigator.of(context).push(
//             MaterialPageRoute(builder: (context) => AddRoutineScreen()),
//           );
//         },
//         child: const Icon(Icons.add),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../modeles/routine_model.dart';
import '../../providers/routine_provider.dart';
import '../sub_screens/edit_routine_sheet.dart';
import '../sub_screens/make_routine.dart';


class RoutinesListScreen extends StatelessWidget {
  const RoutinesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final routineProvider = Provider.of<RoutineProvider>(context);
    final routines = routineProvider.routines;


    return Scaffold(
      appBar: AppBar(
        title: const Text("Your Routines"),
        centerTitle: true,
        backgroundColor: Colors.green.shade200,
      ),
      body: routines.isEmpty
          ? const Center(child: Text("No routines yet."))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: routines.length,
        itemBuilder: (context, index) {
          final routine = routines[index];
          return RoutineCard(routine: routine);
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green[600],
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => AddRoutineScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );

  }
}

class RoutineCard extends StatelessWidget {
  final RoutineModel routine;

  const RoutineCard({super.key, required this.routine});

  @override
  Widget build(BuildContext context) {
    final routineProvider = Provider.of<RoutineProvider>(
        context, listen: false);


    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title & Enable Switch
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  routine.name.isEmpty ? "Unnamed Routine" : routine.name,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Switch(
                  value: routine.isEnabled,
                  onChanged: (val) {
                    final updated = RoutineModel(
                      id: routine.id,
                      name: routine.name,
                      begin: routine.begin,
                      end: routine.end,
                      days: routine.days,
                      devices: routine.devices,
                      isEnabled: val,
                    );
                    routineProvider.updateRoutine(routine.id, updated);
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Time
            Row(
              children: [
                const Icon(Icons.access_time, size: 16),
                const SizedBox(width: 4),
                Text("${routine.begin.format(context)} - ${routine.end.format(
                    context)}"),
              ],
            ),

            const SizedBox(height: 8),

            // Days
            Wrap(
              spacing: 6,
              children: routine.days
                  .map((day) =>
                  Chip(
                    label: Text(day),
                    backgroundColor: Colors.green[100],
                  ))
                  .toList(),
            ),

            const SizedBox(height: 8),

            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.edit),
                  label: const Text("Edit"),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditRoutineScreen(routine: routine),
                      ),
                    );
                  },
                ),
                TextButton.icon(
                  icon: const Icon(Icons.delete),
                  label: const Text("Delete"),
                  onPressed: () {
                    routineProvider.deleteRoutine(routine.id);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}