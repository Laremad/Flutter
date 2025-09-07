import 'package:flutter/material.dart';
import 'package:mobile_app/models/task.dart';
import 'package:mobile_app/providers/task.dart' show TaskProvider;
import 'package:provider/provider.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      taskProvider.fetchTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);
    TextEditingController controller = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: "Add new Task",
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  onPressed: () {
                    TaskModel task = TaskModel(
                      task: controller.text,
                      done: false,
                       createdAt:"",
                    );
                    taskProvider.addTask(task);
                  },
                  icon: const Icon(Icons.add),
                ),
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: Consumer<TaskProvider>(
              builder: (context, provider, child) {
                if (provider.tasks.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator.adaptive(),
                  );
                } else {
                  return ListView.builder(
                    itemCount: provider.tasks.length,
                    itemBuilder: (context, index) {
                      final task = provider.tasks[index];
                      return ListTile(
                        onLongPress: () {
                          provider.deleteTask(task);
                        },
                        title: Text(task.task),
                        trailing: Checkbox(
                          value: task.done,
                          onChanged: (value) {
                            task.done = !task.done;
                            provider.updateTask(task);
                          },
                        ),
                      );
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
