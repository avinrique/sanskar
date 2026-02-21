import 'package:get/get.dart';
import '../model/group_model.dart';
import '../model/user_model.dart';
import '../service/api_service.dart';

class GroupController extends GetxController {
  final ApiService _api = ApiService();

  final RxList<GroupModel> groups = <GroupModel>[].obs;
  final Rx<GroupModel?> selectedGroup = Rx<GroupModel?>(null);
  final RxList<UserModel> searchResults = <UserModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchGroups();
  }

  Future<void> fetchGroups() async {
    try {
      isLoading.value = true;
      final response = await _api.getGroups();
      final list = response.data['groups'] as List;
      groups.value = list.map((g) => GroupModel.fromJson(g)).toList();
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createGroup(String name, {String? description, String? icon}) async {
    try {
      final response = await _api.createGroup(
        name: name,
        description: description,
        icon: icon,
      );
      final group = GroupModel.fromJson(response.data['group']);
      groups.insert(0, group);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteGroup(String id) async {
    try {
      await _api.deleteGroup(id);
      groups.removeWhere((g) => g.id == id);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> fetchGroupDetails(String id) async {
    try {
      final response = await _api.getGroupById(id);
      selectedGroup.value = GroupModel.fromJson(response.data['group']);
    } catch (_) {}
  }

  Future<bool> addMember(String groupId, String userId) async {
    try {
      final response = await _api.addMember(groupId, userId);
      final updated = GroupModel.fromJson(response.data['group']);
      final idx = groups.indexWhere((g) => g.id == groupId);
      if (idx != -1) groups[idx] = updated;
      selectedGroup.value = updated;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> removeMember(String groupId, String userId) async {
    try {
      final response = await _api.removeMember(groupId, userId);
      final updated = GroupModel.fromJson(response.data['group']);
      final idx = groups.indexWhere((g) => g.id == groupId);
      if (idx != -1) groups[idx] = updated;
      selectedGroup.value = updated;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> searchUsers(String query) async {
    if (query.length < 2) {
      searchResults.clear();
      return;
    }
    try {
      final response = await _api.searchUsers(query);
      final list = response.data['users'] as List;
      searchResults.value = list.map((u) => UserModel.fromJson(u)).toList();
    } catch (_) {
      searchResults.clear();
    }
  }
}
