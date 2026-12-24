import 'package:flutter/material.dart';
import '../data/checklist_data.dart';
import '../data/fire_catalog_data.dart';
import '../models/checklist_and_quiz_models.dart';
import '../models/fire_models.dart';
import '../models/user_account.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/local_storage_service.dart';
import '../services/security_helper.dart';

class AppStateController extends ChangeNotifier {
  AppStateController({
    AuthService? authService,
    DatabaseService? db,
    LocalStorageService? prefs,
  })  : _auth = authService ?? AuthService(),
        _db = db ?? DatabaseService.instance,
        _prefs = prefs ?? LocalStorageService();

  final AuthService _auth;
  final DatabaseService _db;
  final LocalStorageService _prefs;

  bool initialized = false;
  ThemeMode themeMode = ThemeMode.light;
  UserAccount? currentUser;

  int currentTabIndex = 0;
  int guideSubTab = 0; // 0 = Classes, 1 = PASS
  int prepareSubTab = 0; // 0 = Checklist, 1 = Go-Bag, 2 = Quiz

  Set<int> passCompleted = {0, 1};
  List<SafetyReminder> reminders = List.of(FireCatalogData.defaultReminders);
  List<ChecklistEntry> lifeSafetyItems = List.of(ChecklistData.defaultLifeSafety);
  List<ChecklistEntry> goBagItems = List.of(ChecklistData.defaultGoBag);
  List<QuizAttempt> quizAttempts = [];

  Future<void> init() async {
    themeMode = await _prefs.loadThemeMode();
    currentUser = await _auth.restoreSession();
    if (currentUser != null) {
      await _loadUserData(currentUser!.id);
    }
    initialized = true;
    notifyListeners();
  }

  Future<void> _loadUserData(String userId) async {
    final progress = await _db.getModuleProgress(userId);
    if (progress.isNotEmpty) {
      passCompleted = {
        for (var i = 0; i < 4; i++)
          if (progress['pass_$i'] == true) i,
      };
      reminders = FireCatalogData.defaultReminders
          .map((r) => r.copyWith(done: progress['rem_${r.id}'] ?? r.done))
          .toList();
    } else {
      passCompleted = {};
      reminders = List.of(FireCatalogData.defaultReminders);
    }

    final savedChecks = await _db.getEntries('checklist_states', userId);
    if (savedChecks.isEmpty) {
      lifeSafetyItems = List.of(ChecklistData.defaultLifeSafety);
      for (final item in lifeSafetyItems) {
        await _db.upsertEntry('checklist_states', userId, item);
      }
    } else {
      lifeSafetyItems = savedChecks;
    }

    final savedBag = await _db.getEntries('go_bag_items', userId);
    if (savedBag.isEmpty) {
      goBagItems = List.of(ChecklistData.defaultGoBag);
      for (final item in goBagItems) {
        await _db.upsertEntry('go_bag_items', userId, item);
      }
    } else {
      goBagItems = savedBag;
    }

    quizAttempts = await _db.getQuizAttempts(userId);
  }

  double get readinessScore {
    final checkRatio = lifeSafetyItems.isEmpty
        ? 0.0
        : lifeSafetyItems.where((e) => e.done).length / lifeSafetyItems.length;
    final passRatio = passCompleted.length / 4.0;
    final quizBonus = quizAttempts.any((q) => q.score > 0 && q.score / q.total >= 0.6) ? 1.0 : 0.0;
    return (checkRatio * 0.45 + passRatio * 0.35 + quizBonus * 0.20).clamp(0.0, 1.0);
  }

  int get activeRemindersCount => reminders.where((r) => !r.done).length;
  int get lifeSafetyDoneCount => lifeSafetyItems.where((e) => e.done).length;
  int get goBagDoneCount => goBagItems.where((e) => e.done).length;

  void setTab(int index) {
    currentTabIndex = index;
    notifyListeners();
  }

  void openGuide({int subTab = 0}) {
    guideSubTab = subTab;
    currentTabIndex = 1;
    notifyListeners();
  }

  void openPrepare({int subTab = 0}) {
    prepareSubTab = subTab;
    currentTabIndex = 2;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    await _prefs.saveThemeMode(mode);
    notifyListeners();
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    currentUser = await _auth.register(
      fullName: fullName,
      email: email,
      password: password,
      confirmPassword: confirmPassword,
    );
    await _loadUserData(currentUser!.id);
    currentTabIndex = 0;
    notifyListeners();
  }

  Future<void> login({required String email, required String password}) async {
    currentUser = await _auth.login(email: email, password: password);
    await _loadUserData(currentUser!.id);
    currentTabIndex = 0;
    notifyListeners();
  }

  Future<void> logout() async {
    await _auth.logout();
    currentUser = null;
    quizAttempts = [];
    currentTabIndex = 0;
    notifyListeners();
  }

  Future<void> togglePassStep(int order) async {
    final added = !passCompleted.contains(order);
    if (added) {
      passCompleted.add(order);
    } else {
      passCompleted.remove(order);
    }
    if (currentUser != null) {
      await _db.setModuleProgress(currentUser!.id, 'pass_$order', added);
    }
    notifyListeners();
  }

  Future<void> toggleReminder(String id) async {
    final idx = reminders.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    final next = reminders[idx].copyWith(done: !reminders[idx].done);
    reminders[idx] = next;
    if (currentUser != null) {
      await _db.setModuleProgress(currentUser!.id, 'rem_$id', next.done);
    }
    notifyListeners();
  }

  Future<void> toggleEntry({required bool isGoBag, required String id}) async {
    final list = isGoBag ? goBagItems : lifeSafetyItems;
    final table = isGoBag ? 'go_bag_items' : 'checklist_states';
    final idx = list.indexWhere((e) => e.id == id);
    if (idx == -1) return;
    final updated = list[idx].copyWith(done: !list[idx].done);
    list[idx] = updated;
    if (currentUser != null) {
      await _db.upsertEntry(table, currentUser!.id, updated);
    }
    notifyListeners();
  }

  Future<void> setAllEntries({required bool isGoBag, required bool done}) async {
    final list = isGoBag ? goBagItems : lifeSafetyItems;
    final table = isGoBag ? 'go_bag_items' : 'checklist_states';
    for (var i = 0; i < list.length; i++) {
      list[i] = list[i].copyWith(done: done);
      if (currentUser != null) {
        await _db.upsertEntry(table, currentUser!.id, list[i]);
      }
    }
    notifyListeners();
  }

  Future<void> addCustomEntry({
    required bool isGoBag,
    required String category,
    required String text,
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    final list = isGoBag ? goBagItems : lifeSafetyItems;
    final table = isGoBag ? 'go_bag_items' : 'checklist_states';
    final entry = ChecklistEntry(
      id: SecurityHelper.generateId(isGoBag ? 'bg' : 'ck'),
      category: category,
      text: clean,
      isCustom: true,
    );
    list.add(entry);
    if (currentUser != null) {
      await _db.upsertEntry(table, currentUser!.id, entry);
    }
    notifyListeners();
  }

  Future<void> removeCustomEntry({required bool isGoBag, required String id}) async {
    final list = isGoBag ? goBagItems : lifeSafetyItems;
    final table = isGoBag ? 'go_bag_items' : 'checklist_states';
    list.removeWhere((e) => e.id == id);
    if (currentUser != null) {
      await _db.deleteEntry(table, currentUser!.id, id);
    }
    notifyListeners();
  }

  Future<void> recordQuizAttempt({
    required int score,
    required int total,
    String category = 'Fire Safety Quiz',
  }) async {
    if (currentUser == null) return;
    final attempt = QuizAttempt(
      id: SecurityHelper.generateId('qa'),
      userId: currentUser!.id,
      score: score,
      total: total,
      category: category,
      takenAtIso: DateTime.now().toIso8601String(),
    );
    await _db.insertQuizAttempt(attempt);
    quizAttempts.insert(0, attempt);
    notifyListeners();
  }
}
