import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

// ==========================================
// TODO MODEL
// ==========================================

class Todo {
  String id;
  String title;
  String description;
  bool isCompleted;
  DateTime? dueDate;

  Todo({
    required this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    this.dueDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'dueDate': dueDate?.toIso8601String(),
    };
  }

  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      id:
          json['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      isCompleted: json['isCompleted'] ?? false,
      dueDate: json['dueDate'] != null
          ? DateTime.tryParse(json['dueDate'])
          : null,
    );
  }
}

// ==========================================
// MAIN APP
// ==========================================

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDarkMode = false;

  void toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Todo',

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),

      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),

      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,

      initialRoute: '/',

      onGenerateRoute: (settings) {
        if (settings.name == '/') {
          return MaterialPageRoute(
            builder: (_) =>
                MyHomePage(onThemeToggle: toggleTheme, isDarkMode: isDarkMode),
          );
        }

        if (settings.name == '/todo/new') {
          return MaterialPageRoute(
            builder: (_) => TaskDetailsPage(onDelete: null),
          );
        }

        if (settings.name != null && settings.name!.startsWith('/todo/')) {
          final id = settings.name!.replaceFirst('/todo/', '');

          final todo = settings.arguments as Todo?;

          if (todo == null || todo.id != id) {
            return MaterialPageRoute(builder: (_) => const TodoNotFoundPage());
          }

          return MaterialPageRoute(
            builder: (_) => TaskDetailsPage(
              task: todo,
              onDelete: () {
                Navigator.pop(context, 'delete');
              },
            ),
          );
        }

        return MaterialPageRoute(builder: (_) => const TodoNotFoundPage());
      },
    );
  }
}

// ==========================================
// HOME SCREEN
// ==========================================

class MyHomePage extends StatefulWidget {
  final VoidCallback onThemeToggle;
  final bool isDarkMode;

  const MyHomePage({
    super.key,
    required this.onThemeToggle,
    required this.isDarkMode,
  });

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<Todo> tasks = [];

  bool isLoading = true;

  int get completedTasks => tasks.where((task) => task.isCompleted).length;

  double get progress => tasks.isEmpty ? 0 : completedTasks / tasks.length;

  int get remainingTasks => tasks.length - completedTasks;

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  // LOAD TASKS

  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();

    final savedTasks = prefs.getString('tasks');

    if (savedTasks != null) {
      try {
        final List decoded = jsonDecode(savedTasks);

        if (!mounted) return;

        setState(() {
          tasks = decoded.map((item) {
            return Todo.fromJson(Map<String, dynamic>.from(item));
          }).toList();
        });
      } catch (e) {
        debugPrint('Error loading tasks: $e');
      }
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  // SAVE TASKS

  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();

    final taskData = tasks.map((task) => task.toJson()).toList();

    await prefs.setString('tasks', jsonEncode(taskData));
  }

  // OPEN ADD SCREEN

  Future<void> addTask() async {
    final result = await Navigator.pushNamed<Todo>(context, '/todo/new');

    if (result != null && mounted) {
      setState(() {
        tasks.add(result);
      });

      await saveTasks();
    }
  }

  // OPEN EDIT SCREEN

  Future<void> editTask(int index) async {
    final task = tasks[index];

    final result = await Navigator.pushNamed(
      context,
      '/todo/${task.id}',
      arguments: task,
    );

    if (!mounted) return;

    if (result == 'delete') {
      deleteTask(index);
    } else if (result is Todo) {
      setState(() {
        tasks[index] = result;
      });

      await saveTasks();
    }
  }

  // MARK TASK DONE

  void toggleTask(int index) {
    setState(() {
      tasks[index].isCompleted = !tasks[index].isCompleted;
    });

    saveTasks();
  }

  // DELETE TASK WITH UNDO

  void deleteTask(int index) {
    final deletedTask = tasks[index];

    setState(() {
      tasks.removeAt(index);
    });

    saveTasks();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${deletedTask.title} deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            setState(() {
              tasks.insert(index.clamp(0, tasks.length), deletedTask);
            });

            saveTasks();
          },
        ),
      ),
    );
  }

  // HOME SCREEN UI

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            tooltip: 'Toggle Theme',
            onPressed: widget.onThemeToggle,
          ),
        ],
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Good morning!',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'You have $remainingTasks tasks remaining.',
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),

                  const SizedBox(height: 25),

                  // PROGRESS CARD
                  Card(
                    color: Colors.deepPurple,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Daily Progress',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            '$completedTasks of ${tasks.length} tasks completed',
                            style: const TextStyle(color: Colors.white70),
                          ),

                          const SizedBox(height: 15),

                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 8,
                              backgroundColor: Colors.white30,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'My Tasks',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 15),

                  // TASK LIST OR EMPTY STATE
                  Expanded(
                    child: tasks.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.task_alt,
                                  size: 65,
                                  color: Colors.grey,
                                ),

                                const SizedBox(height: 15),

                                const Text(
                                  'No tasks yet!',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                const Text(
                                  'Start organizing your day.',
                                  style: TextStyle(color: Colors.grey),
                                ),

                                const SizedBox(height: 15),

                                ElevatedButton.icon(
                                  onPressed: addTask,
                                  icon: const Icon(Icons.add),
                                  label: const Text('Add your first todo'),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: tasks.length,
                            itemBuilder: (context, index) {
                              final task = tasks[index];

                              return AnimatedSize(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                                child: Card(
                                  child: ListTile(
                                    onTap: () => editTask(index),

                                    leading: Checkbox(
                                      value: task.isCompleted,
                                      onChanged: (_) {
                                        toggleTask(index);
                                      },
                                    ),

                                    title: Text(
                                      task.title,
                                      style: TextStyle(
                                        decoration: task.isCompleted
                                            ? TextDecoration.lineThrough
                                            : TextDecoration.none,
                                      ),
                                    ),

                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (task.description.isNotEmpty)
                                          Text(task.description),

                                        if (task.dueDate != null)
                                          Text(
                                            'Due: ${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}',
                                            style: const TextStyle(
                                              color: Colors.deepPurple,
                                              fontSize: 12,
                                            ),
                                          ),
                                      ],
                                    ),

                                    trailing: IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                      onPressed: () => deleteTask(index),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: addTask,
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
    );
  }
}

// ==========================================
// TODO DETAIL SCREEN
// ==========================================

class TaskDetailsPage extends StatefulWidget {
  final Todo? task;
  final VoidCallback? onDelete;

  const TaskDetailsPage({super.key, this.task, this.onDelete});

  @override
  State<TaskDetailsPage> createState() => _TaskDetailsPageState();
}

class _TaskDetailsPageState extends State<TaskDetailsPage> {
  late TextEditingController titleController;
  late TextEditingController descriptionController;

  DateTime? selectedDueDate;

  bool get isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.task?.title ?? '');

    descriptionController = TextEditingController(
      text: widget.task?.description ?? '',
    );

    selectedDueDate = widget.task?.dueDate;

    titleController.addListener(() {
      setState(() {});
    });
  }

  // DATE PICKER

  Future<void> pickDueDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDueDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDueDate = picked;
      });
    }
  }

  // SAVE TASK

  void saveTask() {
    final title = titleController.text.trim();
    final description = descriptionController.text.trim();

    if (title.isEmpty) return;

    final task = Todo(
      id: widget.task?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      description: description,
      isCompleted: widget.task?.isCompleted ?? false,
      dueDate: selectedDueDate,
    );

    Navigator.pop(context, task);
  }

  // DELETE TASK

  void deleteTask() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Todo?'),
          content: const Text('Are you sure you want to delete this task?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context, 'delete');
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  // DETAIL SCREEN UI

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Todo' : 'New Todo')),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Title *',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: titleController,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Enter todo title',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.task_alt),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Note (Optional)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Write a note...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Due Date (Optional)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),

            const SizedBox(height: 10),

            OutlinedButton.icon(
              onPressed: pickDueDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(
                selectedDueDate == null
                    ? 'Choose Due Date'
                    : '${selectedDueDate!.day}/${selectedDueDate!.month}/${selectedDueDate!.year}',
              ),
            ),

            if (selectedDueDate != null)
              TextButton(
                onPressed: () {
                  setState(() {
                    selectedDueDate = null;
                  });
                },
                child: const Text('Remove Due Date'),
              ),

            const SizedBox(height: 30),

            // SAVE BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: titleController.text.trim().isEmpty
                    ? null
                    : saveTask,
                icon: const Icon(Icons.save),
                label: Text(isEditing ? 'Update Todo' : 'Save Todo'),
              ),
            ),

            const SizedBox(height: 12),

            // DELETE BUTTON FOR EXISTING TODO
            if (isEditing)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: deleteTask,
                  icon: const Icon(Icons.delete, color: Colors.red),
                  label: const Text(
                    'Delete Todo',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// TODO NOT FOUND SCREEN
// ==========================================

class TodoNotFoundPage extends StatelessWidget {
  const TodoNotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Todo Not Found')),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 70, color: Colors.red),

            const SizedBox(height: 15),

            const Text(
              'Todo not found',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            ElevatedButton(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/',
                  (route) => false,
                );
              },
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }
}
