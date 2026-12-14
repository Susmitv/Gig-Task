import 'package:equatable/equatable.dart';
import '../models/task.dart';

abstract class TaskState extends Equatable {
  const TaskState();
  @override
  List<Object?> get props => [];
}
class TaskInitial extends TaskState {}
class TaskLoading extends TaskState {}
class TaskLoaded extends TaskState {
  final List<TaskModel> tasks;
  final String selectedPriority;
  final String selectedStatus;
  const TaskLoaded({
    required this.tasks,
    this.selectedPriority = 'All',
    this.selectedStatus = 'All',
  });
  List<TaskModel> get filteredTasks {
    return tasks.where((task) {
      final priorityMatches =
          selectedPriority == 'All' ||
          task.priority == selectedPriority;
      final statusMatches =
          selectedStatus == 'All' ||
          (selectedStatus == 'Completed' && task.isCompleted) ||
          (selectedStatus == 'Incomplete' && !task.isCompleted);
      return priorityMatches && statusMatches;
    }).toList();
  }
  @override
  List<Object?> get props => [
    tasks,
    selectedPriority,
    selectedStatus,
  ];
}
class TaskError extends TaskState {
  final String message;
  const TaskError(this.message);
  @override
  List<Object?> get props => [message];
}
