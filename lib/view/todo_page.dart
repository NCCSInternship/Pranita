import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/login_viewmodel.dart';
import '../viewmodel/todo_viewmodel.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    final loginVM = context.read<LoginViewModel>();
    context.read<TodoViewModel>().setUser(loginVM.user!.email);
  }

  @override
  Widget build(BuildContext context) {
    final loginVM = context.read<LoginViewModel>();
    final todoVM = context.watch<TodoViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Todos"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => loginVM.logout(),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: todoVM.todos.length,
        itemBuilder: (_, index) {
          final todo = todoVM.todos[index];
          return ListTile(
            title: Text(
              todo.title,
              style: TextStyle(
                  decoration: todo.isDone
                      ? TextDecoration.lineThrough
                      : null),
            ),
            leading: Checkbox(
              value: todo.isDone,
              onChanged: (_) => todoVM.toggleDone(index),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () =>
                      _showEditDialog(todoVM, index, todo.title),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => todoVM.deleteTodo(index),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _showAddDialog(todoVM),
      ),
    );
  }

  /// ---------------- Add Todo ----------------
  void _showAddDialog(TodoViewModel todoVM) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Todo"),
        content: TextField(controller: _controller),
        actions: [
          TextButton(
            onPressed: () {
              if (_controller.text.isNotEmpty) {
                todoVM.addTodo(_controller.text);
                _controller.clear();
              }
              Navigator.pop(context);
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  /// ---------------- Edit Todo ----------------
  void _showEditDialog(
      TodoViewModel todoVM, int index, String oldTitle) {
    final TextEditingController editController =
    TextEditingController(text: oldTitle);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Todo"),
        content: TextField(controller: editController),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              if (editController.text.isNotEmpty) {
                todoVM.editTodo(index, editController.text);
              }
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }
}
