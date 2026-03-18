import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/api_object.dart';
import '../services/api_service.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

final ownedIdsProvider = StateProvider<Set<String>>((ref) => {});

final objectsProvider = AsyncNotifierProvider<ObjectsNotifier, List<ApiObject>>(
  ObjectsNotifier.new,
);

class ObjectsNotifier extends AsyncNotifier<List<ApiObject>> {
  @override
  Future<List<ApiObject>> build() => ref.read(apiServiceProvider).getAll();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(apiServiceProvider).getAll(),
    );
  }

  Future<ApiObject> create(String name, Map<String, dynamic>? data) async {
    final obj = await ref.read(apiServiceProvider).create(name, data);
    ref.read(ownedIdsProvider.notifier).update((s) => {...s, obj.id});
    state = state.whenData((list) => [...list, obj]);
    return obj;
  }

  Future<ApiObject> updateObject(
      String id, String name, Map<String, dynamic>? data) async {
    final obj = await ref.read(apiServiceProvider).update(id, name, data);
    state = state.whenData(
      (list) => list.map((e) => e.id == id ? obj : e).toList(),
    );
    return obj;
  }

  Future<void> delete(String id) async {
    await ref.read(apiServiceProvider).delete(id);
    ref
        .read(ownedIdsProvider.notifier)
        .update((s) => s.where((e) => e != id).toSet());
    state = state.whenData(
      (list) => list.where((e) => e.id != id).toList(),
    );
  }
}

final objectDetailProvider =
    FutureProvider.family<ApiObject, String>((ref, id) {
  return ref.read(apiServiceProvider).getById(id);
});
