import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../core/api.dart';

// Provider untuk menyimpan filter task yang dipilih (default: "ongoing")
final selectedFilterProvider = StateProvider<String>((ref) => "ongoing");

// Provider untuk mengambil daftar task dari API dengan filter
final taskProvider = StateNotifierProvider<TaskNotifier, AsyncValue<List<Task>>>((ref) {
  return TaskNotifier(ref);
});

final taskDetailProvider = FutureProvider.autoDispose.family<Task, int>((ref, taskId) async {
  final response = await Api.get("/tasks/$taskId");
  print(response);
  return Task.fromJson(response.data);
});

// TaskNotifier untuk mengelola state daftar task
class TaskNotifier extends StateNotifier<AsyncValue<List<Task>>> {
  final Ref ref;

  TaskNotifier(this.ref) : super(const AsyncValue.loading()) {
    fetchTasks();
  }

  //  Fetch task dari API berdasarkan filter
  Future<void> fetchTasks() async {
    try {
      final filter = ref.read(selectedFilterProvider);
      final response = await Api.get("/tasks?filter=$filter"); // API request dengan filter

      print("list task : ${response}");

      final List<Task> tasks = (response.data["tasks"] as List).map((json) => Task.fromJson(json)).toList();

      state = AsyncValue.data(tasks);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  // Tambahkan task baru ke backend
  Future<void> updateTask({
    required taskId,
    required String title,
    required String description,
    required String deadline,
    required List<Map<String, dynamic>> subtasks,
  }) async {
    try {
      final newTaskData = {
        "title": title,
        "description": description,
        "deadline": deadline,
        "completed": false,
        "sub_tasks": subtasks,
      };

      final response = await Api.put('/tasks/${taskId}', newTaskData);
      if (response.statusCode == 200) {
        await fetchTasks();
      }

    } catch (e) {
      print("Gagal mengupdate task: $e");
    }
  }

  // Tambahkan task baru ke backend
  Future<void> addTask({
    required String title,
    required String description,
    required String deadline,
    required List<Map<String, dynamic>> subtasks,
  }) async {
    try {
      final newTaskData = {
        "title": title,
        "description": description,
        "deadline": deadline,
        "completed": false,
        "sub_tasks": subtasks.map((sub) => {"title": sub["title"], "completed": sub["completed"]}).toList(),
      };

      print(newTaskData);

      final response = await Api.post('/tasks', newTaskData);
      if (response.statusCode == 201) {
        print(response);
        await fetchTasks();
      }

    } catch (e) {
      print("Gagal menambahkan task: $e");
    }
  }

  Future<bool> deleteTask(int taskId) async {
    try {
      final response = await Api.delete("/tasks/$taskId");

      if (response.statusCode == 200) {

        state = state.whenData((tasks) => tasks.where((task) => task.id != taskId).toList());
        return true;
      } else {
        print("Gagal menghapus task: ${response.statusMessage}");
        return false;
      }
    } catch (e) {
      print("Error deleting task: $e");
      return false;
    }
  }

  Future<bool> toggleTaskChecklist(int taskId) async {
    try {
      final response = await Api.put("/tasks/$taskId/checklist", {});

      if (response.statusCode == 200) {
        await fetchTasks();
        return true;
      }

      return false;
    } catch (e) {
      print("Gagal memperbarui checklist: $e");
      return false;
    }
  }

  Future<bool> toggleSubtaskChecklist(int taskId) async {
    try {
      final response = await Api.put("/subtasks/$taskId/checklist", {});

      if (response.statusCode == 200) {
        await fetchTasks();
        return true;
      }

      return false;
    } catch (e) {
      print("Gagal memperbarui checklist: $e");
      return false;
    }
  }
}