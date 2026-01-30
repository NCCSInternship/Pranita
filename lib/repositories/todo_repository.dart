import 'dart:convert';
import 'dart:html';
import '../model/todo.dart';

class TodoRepository {
  /// Load todos for a given Google account email
  List<Todo> loadTodos(String email) {
    final data = window.localStorage[email];
    if (data == null) return [];
    final list = jsonDecode(data) as List;
    return list.map((e) => Todo.fromJson(e)).toList();
  }

  /// Save todos for a given Google account email
  void saveTodos(String email, List<Todo> todos) {
    final data = jsonEncode(todos.map((e) => e.toJson()).toList());
    window.localStorage[email] = data;
  }
}
