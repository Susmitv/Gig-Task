import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../blocs/bloc.dart';
import '../blocs/event.dart';
import '../blocs/state.dart';
import '../models/task.dart';
import '../services/auth.dart';
import '../services/task.dart';
import '../utils/colors.dart';
import '../widget/card.dart';
import 'screentask.dart';
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TaskBloc(TaskService())..add(LoadTasks()),
      child: const DashboardView(),
    );
  }
}
class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  final searchCtrl = TextEditingController();
  String search = '';
  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.email?.split('@').first ?? 'there';
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            if (state is TaskLoading || state is TaskInitial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is TaskError) {
              return Center(child: Text(state.message));
            }
            if (state is TaskLoaded) {
              final tasks = state.tasks;
              final done = tasks.where((t) => t.isCompleted).length;
              final pending = tasks.length - done;
              final progress = tasks.isEmpty ? 0.0 : done / tasks.length;

              final filtered = state.filteredTasks.where((t) {
                return t.title.toLowerCase().contains(search.toLowerCase()) ||
                    t.description.toLowerCase().contains(search.toLowerCase());
              }).toList();
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.task_alt_rounded,
                            color: AppColors.primary,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'GigTask',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkText,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () async {
                            await AuthService().logout();
                          },
                          icon: const Icon(Icons.logout_rounded),
                          tooltip: 'Logout',
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary,
                            AppColors.primary.withValues(alpha: 0.78),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'YOUR WORKSPACE',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              letterSpacing: 1.3,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Hello, $name 👋',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Let’s make today productive.',
                            style: TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 22),
                          Row(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: LinearProgressIndicator(
                                    value: progress,
                                    minHeight: 8,
                                    backgroundColor: Colors.white30,
                                    valueColor:
                                        const AlwaysStoppedAnimation(
                                      Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '${(progress * 100).round()}%',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 7),
                          Text(
                            '$done of ${tasks.length} tasks completed',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    const Text(
                      'Overview',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _summaryCard(
                            'Total',
                            tasks.length.toString(),
                            Icons.list_alt_rounded,
                            AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _summaryCard(
                            'Pending',
                            pending.toString(),
                            Icons.schedule_rounded,
                            Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _summaryCard(
                            'Done',
                            done.toString(),
                            Icons.check_circle_outline,
                            Colors.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        const Text(
                          'My Tasks',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkText,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${filtered.length} tasks',
                          style: const TextStyle(
                            color: AppColors.greyText,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: searchCtrl,
                      onChanged: (value) {
                        setState(() => search = value);
                      },
                      decoration: InputDecoration(
                        hintText: 'Search your tasks...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: search.isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  searchCtrl.clear();
                                  setState(() => search = '');
                                },
                                icon: const Icon(Icons.close),
                              ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Priority',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),
                    _buildFilter(
                      context,
                      ['All', 'High', 'Medium', 'Low'],
                      state.selectedPriority,
                      true,
                      state.selectedStatus,
                    ),

                    const SizedBox(height: 18),
                    const Text(
                      'Status',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),
                    _buildFilter(
                      context,
                      ['All', 'Incomplete', 'Completed'],
                      state.selectedStatus,
                      false,
                      state.selectedPriority,
                    ),

                    const SizedBox(height: 20),
                    if (filtered.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(30),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 45,
                              color: AppColors.greyText,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'No tasks found',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkText,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Try changing your search or filters.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.greyText,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...filtered.map((task) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TaskCard(
                            task: task,
                            onTap: () => _openTaskForm(context, task),
                            onDelete: () => _confirmDelete(context, task),
                            onToggle: () {
                              context.read<TaskBloc>().add(ToggleTask(task));
                            },
                          ),
                        );
                      }),
                  ],
                ),
              );
            }
            return const SizedBox();
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openTaskForm(context, null),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
    );
  }
  Widget _summaryCard(
    String title,
    String count,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 12),
          Text(
            count,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.greyText,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilter(
    BuildContext context,
    List<String> options,
    String selected,
    bool isPriority,
    String otherFilter,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((option) {
          final active = option == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(option),
              selected: active,
              selectedColor: AppColors.primary,
              backgroundColor: Colors.white,
              showCheckmark: false,
              side: BorderSide.none,
              labelStyle: TextStyle(
                color: active ? Colors.white : AppColors.darkText,
              ),
              onSelected: (_) {
                context.read<TaskBloc>().add(
                  FilterTasks(
                    priority: isPriority ? option : otherFilter,
                    status: isPriority ? otherFilter : option,
                  ),
                );
              },
            ),
          );
        }).toList(),
      ),
    );
  }
  void _openTaskForm(BuildContext context, TaskModel? task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<TaskBloc>(),
          child: TaskFormScreen(task: task),
        ),
      ),
    );
  }
  void _confirmDelete(BuildContext context, TaskModel task) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete task?'),
          content: Text('Are you sure you want to delete "${task.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                context.read<TaskBloc>().add(DeleteTask(task.id));
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }
}
