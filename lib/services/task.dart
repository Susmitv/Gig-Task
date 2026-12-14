import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/task.dart';
class TaskService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  CollectionReference<Map<String, dynamic>> get _tasks {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Please login first');
    }
    return _db
        .collection('users')
        .doc(user.uid)
        .collection('tasks');
  }
  Stream<List<TaskModel>> getTasks() {
    return _tasks.snapshots().map((snapshot) {
      final tasks = snapshot.docs.map((doc) {
        return TaskModel.fromMap(doc.id, doc.data());
      }).toList();
      tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      return tasks;
    });
  }

  Future<void> addTask(TaskModel task) async {
    await _tasks.add(task.toMap());
  }
  Future<void> updateTask(TaskModel task) async {
    await _tasks.doc(task.id).update(task.toMap());
  }
  Future<void> deleteTask(String taskId) async {
    await _tasks.doc(taskId).delete();
  }
  Future<void> toggleTask(TaskModel task) async {
    await _tasks.doc(task.id).update({
      'isCompleted': !task.isCompleted,
    });
  }
}
