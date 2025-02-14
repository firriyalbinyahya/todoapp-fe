import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app_frontend/colors.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../widgets/task_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool isLoading = false;
  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() {
      isLoading = true;
    });
    try {
      await ref.read(taskProvider.notifier).fetchTasks();
    } catch (e) {
      print("Error fetching tasks: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasksState = ref.watch(taskProvider);
    final selectedFilter = ref.watch(selectedFilterProvider);

    void _showConfirmationDialog() {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: AppColors.background,
            title: Text("Confirm"),
            content: Text("Are you sure you want to sign out?"),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text("No"),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ref.read(authProvider.notifier).logout();
                  Navigator.pushReplacementNamed(context, '/login');
                },
                child: Text("Yes"),
              ),
            ],
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 80,
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Hello",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.power_settings_new, color: Colors.black54, size: 24),
            onPressed: () {
              _showConfirmationDialog();
            },
          ),
          SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          // ✅ Filter Tabs
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildFilterButton("Ongoing"),
              _buildFilterButton("Completed"),
              _buildFilterButton("Overdue"),
            ],
          ),
          SizedBox(height: 16),

          // Tampilkan Task berdasarkan API
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : tasksState.when(
              loading: () => Center(child: CircularProgressIndicator()),
              data: (tasks) {
                if (tasks.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/no_task_state.png',
                          width: 150,
                          height: 150,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(height: 16),
                        Text(
                          "No Task",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.placeholderText,
                              fontFamily: 'Poppins'),
                        ),
                        SizedBox(height: 16),
                        Text(
                          "It seems there are no task added yet",
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.placeholderText,
                              fontFamily: 'Poppins'),
                        ),

                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _loadTasks,
                  child: ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return InkWell(
                        onTap: () async {
                          bool? updated = await Navigator.pushNamed(
                            context,
                            '/detail_task',
                            arguments: task.id,
                          ) as bool?;

                          if (updated == true) {
                            ref.read(taskProvider.notifier).fetchTasks();
                          }
                        },
                        child: TaskCard(task: task),
                      );
                    },
                  ),
                );
              },
              error: (error, _) => Center(child: Text("Gagal memuat task: $error")),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/add_task').then((_) {
            _loadTasks();
          });
        },
        backgroundColor: AppColors.primary,
        shape: CircleBorder(),
        child: Icon(Icons.add, size: 32, color: Colors.white),
      ),
    );
  }

  // Widget untuk tombol filter
  Widget _buildFilterButton(String filter) {
    final selectedFilter = ref.watch(selectedFilterProvider);
    final isSelected = selectedFilter == filter.toLowerCase();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4),
      child: ElevatedButton(
        onPressed: () {
          if (!isLoading) {
            ref.read(selectedFilterProvider.notifier).state = filter.toLowerCase();
            _loadTasks();
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? AppColors.primary : AppColors.background,
          foregroundColor: isSelected ? Colors.white : Colors.black,
          side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(filter),
      ),
    );
  }
}