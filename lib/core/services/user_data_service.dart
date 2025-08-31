import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import '../models/cycle_data.dart';

class UserDataService {
  static const String _userProfileKey = 'user_profile';
  static const String _cycleDataKey = 'cycle_data_list';

  static UserDataService? _instance;
  static UserDataService get instance => _instance ??= UserDataService._();
  UserDataService._();

  SharedPreferences? _prefs;
  UserProfile? _currentUser;
  List<CycleData> _cycleDataList = [];

  // Stream controllers for reactive updates
  final List<Function(UserProfile)> _profileUpdateListeners = [];
  final List<Function(List<CycleData>)> _cycleDataUpdateListeners = [];

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadUserProfile();
    await _loadCycleData();
  }

  // User Profile Management
  Future<UserProfile> getUserProfile() async {
    if (_currentUser == null) {
      await _loadUserProfile();
    }
    return _currentUser ?? UserProfile.getDefault();
  }

  Future<void> updateUserProfile(UserProfile profile) async {
    _currentUser = profile.copyWith(updatedAt: DateTime.now());
    await _saveUserProfile();
    _notifyProfileListeners();
  }

  Future<void> _loadUserProfile() async {
    final profileData = _prefs?.getString(_userProfileKey);
    if (profileData != null) {
      final profileJson = jsonDecode(profileData);
      _currentUser = UserProfile.fromJson(profileJson);
    } else {
      _currentUser = UserProfile.getDefault();
      await _saveUserProfile();
    }
  }

  Future<void> _saveUserProfile() async {
    if (_currentUser != null) {
      final profileJson = jsonEncode(_currentUser!.toJson());
      await _prefs?.setString(_userProfileKey, profileJson);
    }
  }

  // Cycle Data Management
  Future<List<CycleData>> getCycleData() async {
    if (_cycleDataList.isEmpty) {
      await _loadCycleData();
    }
    return _cycleDataList;
  }

  Future<void> addCycleData(CycleData cycleData) async {
    _cycleDataList.add(cycleData);
    _cycleDataList.sort((a, b) => b.startDate.compareTo(a.startDate));
    await _saveCycleData();
    _notifyCycleDataListeners();
  }

  Future<void> updateCycleData(CycleData cycleData) async {
    final index = _cycleDataList.indexWhere((data) => data.id == cycleData.id);
    if (index != -1) {
      _cycleDataList[index] = cycleData.copyWith(updatedAt: DateTime.now());
      await _saveCycleData();
      _notifyCycleDataListeners();
    }
  }

  Future<void> _loadCycleData() async {
    final cycleDataString = _prefs?.getString(_cycleDataKey);
    if (cycleDataString != null) {
      final cycleDataJson = jsonDecode(cycleDataString) as List;
      _cycleDataList =
          cycleDataJson.map((data) => CycleData.fromJson(data)).toList();
    } else {
      _cycleDataList = _generateMockCycleData();
      await _saveCycleData();
    }
  }

  Future<void> _saveCycleData() async {
    final cycleDataJson =
        jsonEncode(_cycleDataList.map((data) => data.toJson()).toList());
    await _prefs?.setString(_cycleDataKey, cycleDataJson);
  }

  // Generate mock cycle data for new users
  List<CycleData> _generateMockCycleData() {
    final now = DateTime.now();
    return [
      CycleData(
        id: 'cycle_1',
        startDate: DateTime(now.year, now.month - 5, 15),
        cycleLength: 28,
        periodDuration: 5,
        symptoms: ['cramps', 'fatigue'],
        moodRatings: {'overall': 6, 'energy': 4, 'anxiety': 3},
        createdAt: DateTime(now.year, now.month - 5, 15),
        updatedAt: DateTime(now.year, now.month - 5, 15),
      ),
      CycleData(
        id: 'cycle_2',
        startDate: DateTime(now.year, now.month - 4, 12),
        cycleLength: 30,
        periodDuration: 4,
        symptoms: ['bloating', 'headache'],
        moodRatings: {'overall': 7, 'energy': 6, 'anxiety': 4},
        createdAt: DateTime(now.year, now.month - 4, 12),
        updatedAt: DateTime(now.year, now.month - 4, 12),
      ),
      CycleData(
        id: 'cycle_3',
        startDate: DateTime(now.year, now.month - 3, 11),
        cycleLength: 27,
        periodDuration: 6,
        symptoms: ['cramps', 'mood_swings', 'fatigue'],
        moodRatings: {'overall': 5, 'energy': 5, 'anxiety': 6},
        createdAt: DateTime(now.year, now.month - 3, 11),
        updatedAt: DateTime(now.year, now.month - 3, 11),
      ),
      CycleData(
        id: 'cycle_4',
        startDate: DateTime(now.year, now.month - 2, 8),
        cycleLength: 29,
        periodDuration: 5,
        symptoms: ['tender_breasts', 'fatigue'],
        moodRatings: {'overall': 8, 'energy': 7, 'anxiety': 2},
        createdAt: DateTime(now.year, now.month - 2, 8),
        updatedAt: DateTime(now.year, now.month - 2, 8),
      ),
      CycleData(
        id: 'cycle_5',
        startDate: DateTime(now.year, now.month - 1, 6),
        cycleLength: 28,
        periodDuration: 4,
        symptoms: ['cramps', 'bloating'],
        moodRatings: {'overall': 7, 'energy': 6, 'anxiety': 3},
        createdAt: DateTime(now.year, now.month - 1, 6),
        updatedAt: DateTime(now.year, now.month - 1, 6),
      ),
      CycleData(
        id: 'cycle_current',
        startDate: DateTime(now.year, now.month, 3),
        cycleLength: 28,
        periodDuration: 5,
        symptoms: ['mild_cramps'],
        moodRatings: {'overall': 6, 'energy': 5, 'anxiety': 4},
        createdAt: DateTime(now.year, now.month, 3),
        updatedAt: DateTime(now.year, now.month, 3),
      ),
    ];
  }

  // Analytics and Insights
  Map<String, dynamic> getCycleAnalytics() {
    if (_cycleDataList.isEmpty) {
      return {
        'averageCycleLength': 28,
        'averagePeriodDuration': 5,
        'predictionAccuracy': 0.0,
        'commonSymptoms': <String>[],
        'moodTrends': <String, double>{},
      };
    }

    final cycleLengths =
        _cycleDataList.map((data) => data.cycleLength).toList();
    final periodDurations =
        _cycleDataList.map((data) => data.periodDuration).toList();

    final avgCycleLength =
        cycleLengths.reduce((a, b) => a + b) / cycleLengths.length;
    final avgPeriodDuration =
        periodDurations.reduce((a, b) => a + b) / periodDurations.length;

    // Calculate prediction accuracy based on cycle consistency
    final cycleVariance =
        _calculateVariance(cycleLengths.map((e) => e.toDouble()).toList());
    final predictionAccuracy = (1.0 - (cycleVariance / 100)).clamp(0.0, 1.0);

    // Find common symptoms
    final allSymptoms = <String>[];
    for (final cycle in _cycleDataList) {
      allSymptoms.addAll(cycle.symptoms);
    }
    final symptomCounts = <String, int>{};
    for (final symptom in allSymptoms) {
      symptomCounts[symptom] = (symptomCounts[symptom] ?? 0) + 1;
    }
    final commonSymptoms = symptomCounts.entries
        .where((entry) => entry.value > _cycleDataList.length * 0.3)
        .map((entry) => entry.key)
        .toList();

    // Calculate mood trends
    final moodTrends = <String, double>{};
    final moodCategories = ['overall', 'energy', 'anxiety'];
    for (final category in moodCategories) {
      final ratings = _cycleDataList
          .map((cycle) => cycle.moodRatings[category])
          .where((rating) => rating != null)
          .cast<int>()
          .toList();
      if (ratings.isNotEmpty) {
        moodTrends[category] = ratings.reduce((a, b) => a + b) / ratings.length;
      }
    }

    return {
      'averageCycleLength': avgCycleLength.round(),
      'averagePeriodDuration': avgPeriodDuration.round(),
      'predictionAccuracy': predictionAccuracy,
      'commonSymptoms': commonSymptoms,
      'moodTrends': moodTrends,
    };
  }

  double _calculateVariance(List<double> values) {
    if (values.isEmpty) return 0.0;
    final mean = values.reduce((a, b) => a + b) / values.length;
    final squaredDifferences =
        values.map((value) => (value - mean) * (value - mean));
    return squaredDifferences.reduce((a, b) => a + b) / values.length;
  }

  CycleData? getCurrentCycle() {
    final now = DateTime.now();
    return _cycleDataList.where((cycle) {
      final daysSinceStart = now.difference(cycle.startDate).inDays;
      return daysSinceStart >= 0 && daysSinceStart < cycle.cycleLength;
    }).firstOrNull;
  }

  // Listener management
  void addProfileUpdateListener(Function(UserProfile) listener) {
    _profileUpdateListeners.add(listener);
  }

  void removeProfileUpdateListener(Function(UserProfile) listener) {
    _profileUpdateListeners.remove(listener);
  }

  void addCycleDataUpdateListener(Function(List<CycleData>) listener) {
    _cycleDataUpdateListeners.add(listener);
  }

  void removeCycleDataUpdateListener(Function(List<CycleData>) listener) {
    _cycleDataUpdateListeners.remove(listener);
  }

  void _notifyProfileListeners() {
    if (_currentUser != null) {
      for (final listener in _profileUpdateListeners) {
        listener(_currentUser!);
      }
    }
  }

  void _notifyCycleDataListeners() {
    for (final listener in _cycleDataUpdateListeners) {
      listener(_cycleDataList);
    }
  }

  // Clear all data (for testing/reset)
  Future<void> clearAllData() async {
    await _prefs?.remove(_userProfileKey);
    await _prefs?.remove(_cycleDataKey);
    _currentUser = null;
    _cycleDataList.clear();
  }
}
