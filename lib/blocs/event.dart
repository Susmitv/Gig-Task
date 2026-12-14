import 'package:equatable/equatable.dart';
import '../models/task.dart';

abstract class TaskEvent extends Equatable {
  const TaskEvent();
  @override
  List<Object?> get props => [];
}
class LoadTasks extends TaskEvent {}
class AddTask extends TaskEvent {
  final TaskModel task;
  const AddTask(this.task);
  @override
  List<Object?> get props => [task];
}
class EditTask extends TaskEvent {
  final TaskModel task;
  const EditTask(this.task);
  @override
  List<Object?> get props => [task];
}
class DeleteTask extends TaskEvent {
  final String taskId;
  const DeleteTask(this.taskId);
  @override
  List<Object?> get props => [taskId];
}
class ToggleTask extends TaskEvent {
  final TaskModel task;
  const ToggleTask(this.task);
  @override
  List<Object?> get props => [task];
}

class FilterTasks extends TaskEvent {
  final String priority;
  final String status;
  const FilterTasks({
    this.priority = 'All',
    this.status = 'All',
  });
  @override
  List<Object?> get props => [priority, status];
}
