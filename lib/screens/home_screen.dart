import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import '../providers/user_provider.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'mascot_decoration_screen.dart';
import 'user_overview_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

enum Priority { low, medium, urgent }

extension PriorityExtension on Priority {
  String get name {
    switch (this) {
      case Priority.low:
        return 'Low';
      case Priority.medium:
        return 'Medium';
      case Priority.urgent:
        return 'Urgent';
    }
  }

  Color get color {
    switch (this) {
      case Priority.low:
        return Colors.green;
      case Priority.medium:
        return Colors.orange;
      case Priority.urgent:
        return Colors.red;
    }
  }
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _taskController = TextEditingController();
  Priority _selectedPriority = Priority.low;
  final List<Task> _tasks = [];
  final List<String> _categories = ['All', 'Business', 'Fitness', 'Academic', 'Personal Goals'];
  String _selectedCategory = 'All';
  int _coins = 0;

  final List<String> _dailyQuotes = [
    "Believe in yourself! 💪",
    "You've got this! Keep pushing. 🚀",
    "One step at a time. 👣",
    "Stay focused and never give up. 🎯",
    "Hard work pays off. Keep going! 🔥",
  ];
  int _currentQuoteIndex = 0;

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  void _addTask() {
    final text = _taskController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _tasks.add(Task(
          text: text,
          isDone: false,
          category: _selectedCategory == 'All' ? 'Personal Goals' : _selectedCategory,
          priority: _selectedPriority,
        ));
        _taskController.clear();
        _selectedPriority = Priority.low;
      });
    }
  }

  void _toggleTaskDone(Task task) {
    setState(() {
      task.isDone = !task.isDone;
      if (task.isDone) {
        _coins += 10;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("You've earned 10 coins! 🎉"),
            duration: Duration(seconds: 1),
            backgroundColor: Colors.deepPurple,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  void _deleteTask(Task task) {
    setState(() {
      _tasks.remove(task);
    });
  }

  void _showEditDialog(Task task) {
    final TextEditingController _editController = TextEditingController(text: task.text);
    Priority editedPriority = task.priority;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Task"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _editController,
              decoration: const InputDecoration(hintText: 'Update task'),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<Priority>(
              value: editedPriority,
              decoration: const InputDecoration(labelText: 'Priority'),
              items: Priority.values.map((priority) {
                return DropdownMenuItem<Priority>(
                  value: priority,
                  child: Text(priority.name),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    editedPriority = value;
                  });
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              if (_editController.text.trim().isNotEmpty) {
                setState(() {
                  task.text = _editController.text.trim();
                  task.priority = editedPriority;
                });
                Navigator.pop(context);
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Future<void> _addTaskFromCamera() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      final inputImage = InputImage.fromFilePath(pickedFile.path);
      final textRecognizer = TextRecognizer();
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
      await textRecognizer.close();

      final String scannedText = recognizedText.text.trim();

      if (scannedText.isNotEmpty) {
        setState(() {
          _tasks.add(Task(
            text: scannedText,
            isDone: false,
            category: _selectedCategory == 'All' ? 'Personal Goals' : _selectedCategory,
            priority: _selectedPriority,
          ));
        });
      }
    }
  }

  Future<void> _captureAndScanText(Task task) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      final inputImage = InputImage.fromFilePath(pickedFile.path);
      final textRecognizer = TextRecognizer();
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
      await textRecognizer.close();

      final String scannedText = recognizedText.text;

      if (scannedText.isNotEmpty) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Scanned Text Found"),
            content: Text(scannedText),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    task.text = scannedText;
                  });
                  Navigator.pop(context);
                },
                child: const Text("Update Task"),
              ),
            ],
          ),
        );
      }
    }
  }

  List<Task> _getCurrentTasks() {
    if (_selectedCategory == 'All') return _tasks;
    return _tasks.where((task) => task.category == _selectedCategory).toList();
  }

  Widget _buildGroupedTaskList() {
    final currentTasks = _getCurrentTasks();
    if (currentTasks.isEmpty) {
      return const Center(
        child: Text("No tasks yet. Add one to get started!", style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: Priority.values.map((priority) {
        final priorityTasks = currentTasks.where((t) => t.priority == priority).toList();
        if (priorityTasks.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("${priority.name} Priority",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: priority.color)),
            ...priorityTasks.map(
                  (task) => Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: Checkbox(
                    value: task.isDone,
                    onChanged: (_) => _toggleTaskDone(task),
                    activeColor: Colors.deepPurple,
                  ),
                  title: GestureDetector(
                    onLongPress: () => _showEditDialog(task),
                    child: Text(
                      task.text,
                      style: TextStyle(
                        decoration: task.isDone ? TextDecoration.lineThrough : null,
                        color: task.isDone ? Colors.grey : Colors.black,
                      ),
                    ),
                  ),
                  subtitle: Text("Category: ${task.category}"),
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.camera_alt),
                        onPressed: () => _captureAndScanText(task),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showEditDialog(task),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _deleteTask(task),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildTaskInput() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          // Simplified camera button - just adds a new task from scanned text
          IconButton(
            icon: const Icon(Icons.camera_alt, color: Colors.deepPurple),
            onPressed: _addTaskFromCamera,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _taskController,
              decoration: const InputDecoration(
                hintText: 'Enter new task...',
                filled: true,
                fillColor: Colors.white,
                prefixIcon: Icon(Icons.add_task),
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
              onSubmitted: (_) => _addTask(),
            ),
          ),
          const SizedBox(width: 10),
          DropdownButton<Priority>(
            value: _selectedPriority,
            items: Priority.values.map((priority) {
              return DropdownMenuItem(
                value: priority,
                child: Text(priority.name),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedPriority = value;
                });
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_circle, color: Colors.deepPurple),
            onPressed: _addTask,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryButtons() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: _categories.map((category) {
          bool isSelected = _selectedCategory == category;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isSelected ? Colors.deepPurple : Colors.grey[300],
                foregroundColor: isSelected ? Colors.white : Colors.black,
              ),
              onPressed: () => setState(() => _selectedCategory = category),
              child: Text(category),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAchiAvatar() {
    final (animationPath, message) = _getAchiState();
    return Column(
    children: [
    Lottie.asset(animationPath, height: 120),
    Text(message, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
    ],
    );
  }

  (String, String) _getAchiState() {
    if (_tasks.isEmpty) return ('assets/achi/AchiSad.json', "I'm bored... Add some tasks! 😢");
    if (_tasks.every((task) => task.isDone)) return ('assets/achi/AchiStand.json', "All done! You're amazing! ✨");
    return ('assets/achi/AchiWave.json', "Keep going! You're doing great!");
  }

  Widget _buildDailyQuote() {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: PageView.builder(
        onPageChanged: (index) => setState(() => _currentQuoteIndex = index),
        itemCount: _dailyQuotes.length,
        itemBuilder: (context, index) {
          return Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 3,
            color: Colors.deepPurple[50],
            child: Center(
              child: ListTile(
                leading: const Icon(Icons.format_quote, color: Colors.deepPurple),
                title: Text(
                  _dailyQuotes[index],
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Map<String, int> _getCategoryCount() {
    final Map<String, int> count = {};
    for (var task in _tasks) {
      count[task.category] = (count[task.category] ?? 0) + 1;
    }
    return count;
  }

  Map<String, int> _getPriorityCount() {
    final Map<String, int> count = {};
    for (var task in _tasks) {
      String priority = task.priority.name;
      count[priority] = (count[priority] ?? 0) + 1;
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Homepage'),
        backgroundColor: Colors.deepPurple,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                const Icon(Icons.monetization_on, color: Colors.amber),
                const SizedBox(width: 5),
                Text('$_coins', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.palette),
            tooltip: 'Decorate Mascot',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MascotDecorationScreen(initialCoins: _coins),
                ),
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.deepPurple, Colors.purpleAccent])),
              accountName: Text(userProvider.username.isNotEmpty ? userProvider.username : "Guest"),
              accountEmail: const Text("user@example.com"),
              currentAccountPicture: const CircleAvatar(child: Icon(Icons.person)),
            ),
            _buildDrawerItem(Icons.home, 'Home', () => Navigator.pop(context)),
            _buildDrawerItem(Icons.person, 'Profile', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()))),
            _buildDrawerItem(Icons.settings, 'Settings', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
            _buildDrawerItem(Icons.bar_chart, 'User Overview', () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UserOverviewScreen(
                    totalTasks: _tasks.length,
                    completedTasks: _tasks.where((t) => t.isDone).length,
                    incompleteTasks: _tasks.where((t) => !t.isDone).length,
                    categoryCount: _getCategoryCount(),
                    priorityCount: _getPriorityCount(),
                  ),
                ),
              );
            }),
            _buildDrawerItem(Icons.logout, 'Logout', () {
              userProvider.logout();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            }),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildAchiAvatar(),
          _buildDailyQuote(),
          _buildCategoryButtons(),
          _buildTaskInput(),
          Expanded(child: _buildGroupedTaskList()),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.deepPurple),
      title: Text(title),
      onTap: onTap,
    );
  }
}

class Task {
  String text;
  bool isDone;
  String category;
  Priority priority;

  Task({
    required this.text,
    required this.isDone,
    required this.category,
    required this.priority,
  });
}