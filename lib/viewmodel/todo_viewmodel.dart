import 'package:flutter/material.dart';
import '../model/todo.dart';
import '../repositories/todo_repository.dart';

class TodoViewModel extends ChangeNotifier {
  final TodoRepository _repo = TodoRepository();
  List<Todo> todos = [];
  late String userEmail;

  void setUser(String email) {
    userEmail = email;
    loadTodos();
  }

  void loadTodos() {
    todos = _repo.loadTodos(userEmail);
    notifyListeners();
  }

  void addTodo(String title) {
    todos.add(Todo(title: title));
    _repo.saveTodos(userEmail, todos);
    notifyListeners();
  }

  void editTodo(int index, String newTitle) {
    if (newTitle.isEmpty) return;
    todos[index].title = newTitle;
    _repo.saveTodos(userEmail, todos);
    notifyListeners();
  }

  void toggleDone(int index) {
    todos[index].isDone = !todos[index].isDone;
    _repo.saveTodos(userEmail, todos);
    notifyListeners();
  }

  void deleteTodo(int index) {
    todos.removeAt(index);
    _repo.saveTodos(userEmail, todos);
    notifyListeners();
  }
}
