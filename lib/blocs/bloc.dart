import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/task.dart';
import '../services/task.dart';
import 'event.dart';
import 'state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskService taskService;
  StreamSubscription<List<TaskModel>>? _taskSubscription;
  List<TaskModel> _allTasks = [];

  String _priority = 'All';
  String _status = 'All';
  TaskBloc(this.taskService) : super(TaskInitial()) {
    on<LoadTasks>(_loadTasks);
    on<AddTask>(_addTask);
    on<EditTask>(_editTask);
    on<DeleteTask>(_deleteTask);
    on<ToggleTask>(_toggleTask);
    on<FilterTasks>(_filterTasks);
  }
  Future<void> _loadTasks(
    LoadTasks event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskLoading());

    await emit.forEach<List<TaskModel>>(
      taskService.getTasks(),
      onData: (tasks) {
        _allTasks = tasks;
        return _buildLoadedState();
      },
      onError: (error, stackTrace) {
        return const TaskError('Unable to load your tasks');
      },
    );
  }
  Future<void> _addTask(
    AddTask event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await taskService.addTask(event.task);
    } catch (e) {
      emit(TaskError('Could not add task. Please try again.'));
    }
  }
  Future<void> _editTask(
    EditTask event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await taskService.updateTask(event.task);
    } catch (e) {
      emit(TaskError('Could not update task'));
    }
  }
  Future<void> _deleteTask(
    DeleteTask event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await taskService.deleteTask(event.taskId);
    } catch (e) {
      emit(TaskError('Could not delete task'));
    }
  }

  Future<void> _toggleTask(
    ToggleTask event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await taskService.toggleTask(event.task);
    } catch (e) {
      emit(TaskError('Could not update task status'));
    }
  }
  void _filterTasks(
    FilterTasks event,
    Emitter<TaskState> emit,
  ) {
    _priority = event.priority;
    _status = event.status;

    emit(_buildLoadedState());
  }
  TaskLoaded _buildLoadedState() {
    return TaskLoaded(
      tasks: List.from(_allTasks),
      selectedPriority: _priority,
      selectedStatus: _status,
    );
  }
  @override
  Future<void> close() {
    _taskSubscription?.cancel();
    return super.close();
  }
}
