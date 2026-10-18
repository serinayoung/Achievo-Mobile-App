import 'package:flutter/material.dart';

class UserOverviewScreen extends StatelessWidget {
  final int totalTasks;
  final int completedTasks;
  final int incompleteTasks;
  final Map<String, int> categoryCount;
  final Map<String, int> priorityCount; // Changed to Map<String, int>

  const UserOverviewScreen({
    super.key,
    required this.totalTasks,
    required this.completedTasks,
    required this.incompleteTasks,
    required this.categoryCount,
    required this.priorityCount,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Overview'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text('📊 Task Summary',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _buildOverviewCard("Total Tasks", totalTasks, Icons.task),
            _buildOverviewCard("Completed Tasks", completedTasks, Icons.check_circle),
            _buildOverviewCard("Incomplete Tasks", incompleteTasks, Icons.cancel),

            const SizedBox(height: 20),
            const Text('📂 Category Breakdown',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...categoryCount.entries.map(
                  (entry) => _buildListTile(entry.key, entry.value, Icons.folder),
            ),

            const SizedBox(height: 20),
            const Text('⚠️ Priority Breakdown',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...priorityCount.entries.map(
                  (entry) => _buildListTile(
                entry.key,
                entry.value,
                Icons.priority_high,
                // Optional: color mapping if you want
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCard(String title, int count, IconData icon) {
    return Card(
      color: Colors.deepPurple[50],
      child: ListTile(
        leading: Icon(icon, color: Colors.deepPurple),
        title: Text(title),
        trailing: Text('$count', style: const TextStyle(fontSize: 18)),
      ),
    );
  }

  Widget _buildListTile(String title, int count, IconData icon, {Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color ?? Colors.deepPurple),
      title: Text(title),
      trailing: Text('$count', style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}

