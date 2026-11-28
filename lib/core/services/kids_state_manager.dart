import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'kids_storage.dart';

class KidsSavedLocation {
  final int levelNumber;
  final String activityType; // skill_quiz, speaking_quest, letter_tracing, word_fox, matching, bubbles, coloring, storybook, videos
  final String? skill;
  final int itemIndex;
  final String label;

  const KidsSavedLocation({
    required this.levelNumber,
    required this.activityType,
    this.skill,
    required this.itemIndex,
    required this.label,
  });

  factory KidsSavedLocation.fromJson(Map<String, dynamic> json) {
    return KidsSavedLocation(
      levelNumber: json['levelNumber'] as int? ?? 1,
      activityType: json['activityType'] as String? ?? 'skill_quiz',
      skill: json['skill'] as String?,
      itemIndex: json['itemIndex'] as int? ?? 0,
      label: json['label'] as String? ?? 'Continue',
    );
  }

  Map<String, dynamic> toJson() => {
        'levelNumber': levelNumber,
        'activityType': activityType,
        'skill': skill,
        'itemIndex': itemIndex,
        'label': label,
      };
}

/// Persistent state manager for Kids track.
/// Tracks exact last question/letter/page across every level, skill, and mini-game,
/// solved questions milestones for unlocks, and quick-resume destination.
class KidsStateManager {
  static final KidsStateManager _instance = KidsStateManager._internal();
  factory KidsStateManager() => _instance;
  KidsStateManager._internal();

  static KidsStateManager get instance => _instance;

  Map<String, dynamic> _cache = {};
  bool _isLoaded = false;
  Future<void>? _loadingFuture;

  /// Incremented whenever state changes so listeners (like HUD Quick Resume) rebuild cleanly.
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  Future<void> init() {
    if (_isLoaded) return Future.value();
    _loadingFuture ??= _doInit();
    return _loadingFuture!;
  }

  Future<void> _doInit() async {
    try {
      final text = await readKidsStateJson();
      if (text != null && text.isNotEmpty) {
        final decoded = jsonDecode(text);
        if (decoded is Map<String, dynamic>) {
          _cache = decoded;
        }
      }
    } catch (e) {
      debugPrint('[KidsStateManager] Init fallback: $e');
    }
    _isLoaded = true;
    revision.value++;
  }

  Future<void> _persist() async {
    revision.value++;
    try {
      await writeKidsStateJson(jsonEncode(_cache));
    } catch (e) {
      debugPrint('[KidsStateManager] Persist error: $e');
    }
  }

  // --- Last Active Level ---
  int getLastLevel(int fallback) {
    return _cache['last_level'] as int? ?? fallback;
  }

  Future<void> setLastLevel(int levelNumber) async {
    await init();
    _cache['last_level'] = levelNumber;
    await _persist();
  }

  // --- Exact Quick Resume Location ---
  KidsSavedLocation? getLastSavedLocation() {
    final raw = _cache['last_location'];
    if (raw is Map<String, dynamic>) {
      return KidsSavedLocation.fromJson(raw);
    }
    if (raw is Map) {
      return KidsSavedLocation.fromJson(Map<String, dynamic>.from(raw));
    }
    return null;
  }

  Future<void> setLastLocation({
    required int levelNumber,
    required String activityType,
    String? skill,
    required int itemIndex,
    required String label,
  }) async {
    await init();
    _cache['last_level'] = levelNumber;
    _cache['last_location'] = KidsSavedLocation(
      levelNumber: levelNumber,
      activityType: activityType,
      skill: skill,
      itemIndex: itemIndex,
      label: label,
    ).toJson();
    await setActivityIndex(levelNumber, _activityKey(activityType, skill), itemIndex);
  }

  String _activityKey(String activityType, String? skill) {
    return skill != null && skill.isNotEmpty ? '${activityType}_$skill' : activityType;
  }

  // --- Generic Per-Level / Per-Activity Exact Item Index ---
  int getActivityIndex(int levelNumber, String key) {
    return _cache['idx_lvl_${levelNumber}_$key'] as int? ?? 0;
  }

  Future<void> setActivityIndex(int levelNumber, String key, int index) async {
    await init();
    _cache['idx_lvl_${levelNumber}_$key'] = index;
    await _persist();
  }

  // --- Legacy helpers preserved for full compatibility ---
  int getLastTracedLetterIndex(int levelNumber) {
    return _cache['trace_idx_lvl_$levelNumber'] as int? ??
        getActivityIndex(levelNumber, 'letter_tracing');
  }

  Future<void> setLastTracedLetterIndex(int levelNumber, int index) async {
    await init();
    _cache['trace_idx_lvl_$levelNumber'] = index;
    await setLastLocation(
      levelNumber: levelNumber,
      activityType: 'letter_tracing',
      skill: 'writing',
      itemIndex: index,
      label: 'Lv.$levelNumber Trace #${index + 1}',
    );
  }

  int getLastStoryPageIndex(int levelNumber) {
    return _cache['story_page_lvl_$levelNumber'] as int? ??
        getActivityIndex(levelNumber, 'storybook');
  }

  Future<void> setLastStoryPageIndex(int levelNumber, int pageIndex) async {
    await init();
    _cache['story_page_lvl_$levelNumber'] = pageIndex;
    await setLastLocation(
      levelNumber: levelNumber,
      activityType: 'storybook',
      itemIndex: pageIndex,
      label: 'Lv.$levelNumber Story P.${pageIndex + 1}',
    );
  }

  // --- Total Solved Questions for Progressive Game Unlocks ---
  int getSolvedQuestionsCount(int levelNumber) {
    return _cache['solved_questions_lvl_$levelNumber'] as int? ?? 0;
  }

  Future<void> incrementSolvedQuestions(int levelNumber, {int count = 1}) async {
    await init();
    final current = getSolvedQuestionsCount(levelNumber);
    _cache['solved_questions_lvl_$levelNumber'] = current + count;
    await _persist();
  }

  // --- 8-Unit Adventure Progress & Treasure Chest Milestones ---
  bool isUnitCompleted(int levelNumber, int unitNumber) {
    return _cache['unit_done_${levelNumber}_$unitNumber'] == true;
  }

  Future<void> markUnitCompleted(int levelNumber, int unitNumber) async {
    await init();
    _cache['unit_done_${levelNumber}_$unitNumber'] = true;
    await _persist();
  }

  int getCompletedUnitsCount(int levelNumber) {
    int count = 0;
    for (int u = 1; u <= 8; u++) {
      if (isUnitCompleted(levelNumber, u)) count++;
    }
    return count;
  }

  bool isChestOpened(int levelNumber, int unitNumber) {
    return _cache['chest_open_${levelNumber}_$unitNumber'] == true;
  }

  Future<void> markChestOpened(int levelNumber, int unitNumber) async {
    await init();
    _cache['chest_open_${levelNumber}_$unitNumber'] = true;
    await _persist();
  }

  // --- Explorer Character Customization (Buddy, Names, Outfits, Coins, Badges) ---
  static const Map<String, String> defaultBuddyNames = {
    'fox': 'Trixie',
    'lion': 'Leo',
    'monster': 'Bloop',
  };

  static String defaultNameForBuddy(String buddyId) {
    return defaultBuddyNames[buddyId] ?? 'Trixie';
  }

  String getSelectedBuddy() {
    final val = _cache['explorer_buddy'] as String?;
    if (val == 'lion' || val == 'fox' || val == 'monster') return val!;
    return 'fox';
  }

  String getBuddyName(String buddyId) {
    final custom = (_cache['buddy_name_$buddyId'] as String?)?.trim();
    if (custom != null && custom.isNotEmpty) return custom;
    return defaultNameForBuddy(buddyId);
  }

  Future<void> setBuddyName(String buddyId, String name) async {
    await init();
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      _cache.remove('buddy_name_$buddyId');
    } else {
      _cache['buddy_name_$buddyId'] = trimmed;
    }
    await _persist();
  }

  Map<String, String?> getEquippedOutfits() {
    return getEquippedOutfitsForBuddy(getSelectedBuddy());
  }

  int getExplorerCoins() {
    return _cache['explorer_coins'] as int? ?? 250;
  }

  Future<void> addExplorerCoins(int delta) async {
    await init();
    final next = (getExplorerCoins() + delta).clamp(0, 999999);
    _cache['explorer_coins'] = next;
    await _persist();
  }

  static const Set<String> _starterOwnedOutfits = {
    'safari',
    'cool',
    'fox_leaf_cap',
    'fox_sun_specs',
    'lion_safari_hat',
    'lion_amber_shades',
    'monster_bolt_cap',
    'monster_cyber_visor',
  };

  Set<String> getOwnedOutfits() {
    final raw = _cache['explorer_owned_outfits'];
    if (raw is List) {
      return {..._starterOwnedOutfits, ...raw.whereType<String>()};
    }
    return Set<String>.from(_starterOwnedOutfits);
  }

  Future<void> unlockOutfit(String outfitId) async {
    await init();
    final owned = getOwnedOutfits().toSet();
    if (owned.add(outfitId)) {
      _cache['explorer_owned_outfits'] = owned.toList();
      await _persist();
    }
  }

  // --- Magic Star Chest & Explorer Rank Progression ---
  static const int starChestTarget = 50;

  int getStarChestPool() {
    return _cache['star_chest_pool'] as int? ?? 0;
  }

  int getStarChestClaims() {
    return _cache['star_chest_claims'] as int? ?? 0;
  }

  bool isStarChestReady() => getStarChestPool() >= starChestTarget;

  Future<void> addStarsToChestPool(int delta) async {
    if (delta <= 0) return;
    await init();
    _cache['star_chest_pool'] = (getStarChestPool() + delta).clamp(0, 999999);
    await _persist();
  }

  Future<void> claimStarChest({int bonusCoins = 80}) async {
    await init();
    final pool = getStarChestPool();
    final nextPool = (pool - starChestTarget).clamp(0, 999999);
    _cache['star_chest_pool'] = nextPool;
    _cache['star_chest_claims'] = getStarChestClaims() + 1;
    _cache['explorer_coins'] =
        (getExplorerCoins() + bonusCoins).clamp(0, 999999);
    await _persist();
  }

  ExplorerRankInfo getExplorerRank(int totalStars) {
    if (totalStars >= 500) {
      return const ExplorerRankInfo(
        title: 'Grand Legend',
        emoji: '👑',
        minStars: 500,
        nextTargetStars: 500,
        progress: 1.0,
      );
    } else if (totalStars >= 300) {
      return ExplorerRankInfo(
        title: 'Phonics Champion',
        emoji: '🏆',
        minStars: 300,
        nextTargetStars: 500,
        progress: ((totalStars - 300) / 200).clamp(0.0, 1.0),
      );
    } else if (totalStars >= 150) {
      return ExplorerRankInfo(
        title: 'Island Adventurer',
        emoji: '🧭',
        minStars: 150,
        nextTargetStars: 300,
        progress: ((totalStars - 150) / 150).clamp(0.0, 1.0),
      );
    } else if (totalStars >= 50) {
      return ExplorerRankInfo(
        title: 'Star Scout',
        emoji: '🌟',
        minStars: 50,
        nextTargetStars: 150,
        progress: ((totalStars - 50) / 100).clamp(0.0, 1.0),
      );
    }
    return ExplorerRankInfo(
      title: 'Rookie Explorer',
      emoji: '🌱',
      minStars: 0,
      nextTargetStars: 50,
      progress: (totalStars / 50).clamp(0.0, 1.0),
    );
  }

  Set<String> getUnlockedBadges() {
    final raw = _cache['explorer_badges'];
    if (raw is List) {
      return raw.whereType<String>().toSet();
    }
    return const {'Phonics Pioneer', 'Word Builder'};
  }

  Future<void> unlockBadge(String badgeName) async {
    await init();
    final current = getUnlockedBadges().toList();
    if (!current.contains(badgeName)) {
      current.add(badgeName);
      _cache['explorer_badges'] = current;
      await _persist();
    }
  }

  Future<void> saveExplorerSetup({
    required String buddyId,
    required Map<String, String?> outfits,
    int? coins,
    Set<String>? ownedOutfits,
    Map<String, String>? buddyNames,
  }) async {
    await init();
    _cache['explorer_buddy'] = buddyId;
    final cleanMap = {
      'hat': outfits['hat'],
      'glasses': outfits['glasses'],
      'cape': outfits['cape'],
      'boots': outfits['boots'],
      'badge': outfits['badge'],
    };
    _cache['explorer_outfits_$buddyId'] = cleanMap;
    _cache['explorer_outfits'] = cleanMap;
    if (coins != null) {
      _cache['explorer_coins'] = coins;
    }
    if (ownedOutfits != null) {
      _cache['explorer_owned_outfits'] = ownedOutfits.toList();
    }
    if (buddyNames != null) {
      buddyNames.forEach((id, n) {
        final trimmed = n.trim();
        if (trimmed.isEmpty) {
          _cache.remove('buddy_name_$id');
        } else {
          _cache['buddy_name_$id'] = trimmed;
        }
      });
    }
    await _persist();
  }

  // --- Personal Child / Explorer Name & Personalized Greetings ---
  String getExplorerUserName() {
    final name = (_cache['explorer_user_name'] as String?)?.trim();
    if (name != null && name.isNotEmpty) return name;
    return '';
  }

  bool hasExplorerUserName() => getExplorerUserName().isNotEmpty;

  Future<void> setExplorerUserName(String name) async {
    await init();
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      _cache.remove('explorer_user_name');
    } else {
      _cache['explorer_user_name'] = trimmed;
    }
    await _persist();
  }

  /// Inserts personalized greeting prefix ("Hello Mohamed! ...") cleanly.
  String personalizedMessage(String body, {String greetingPrefix = 'Hello'}) {
    final name = getExplorerUserName();
    if (name.isEmpty) return body;
    return '$greetingPrefix $name! $body';
  }

  // --- Separate Per-Character Bespoke Outfits ---
  static Map<String, String?> defaultOutfitsForBuddy(String buddyId) {
    switch (buddyId) {
      case 'lion':
        return const {
          'hat': 'lion_safari_hat',
          'glasses': null,
          'cape': null,
          'boots': null,
          'badge': null,
        };
      case 'monster':
        return const {
          'hat': 'monster_bolt_cap',
          'glasses': null,
          'cape': null,
          'boots': null,
          'badge': null,
        };
      case 'fox':
      default:
        return const {
          'hat': 'fox_leaf_cap',
          'glasses': null,
          'cape': null,
          'boots': null,
          'badge': null,
        };
    }
  }

  static List<BespokeOutfitSpec> bespokeCatalogForBuddy(String buddyId) {
    switch (buddyId) {
      case 'lion':
        return const [
          BespokeOutfitSpec(
            id: 'lion_safari_hat',
            buddyId: 'lion',
            slot: 'hat',
            label: 'Savanna Pith Hat',
            price: 0,
            subtitle: 'Tailored around Leo\'s golden mane',
          ),
          BespokeOutfitSpec(
            id: 'lion_royal_crown',
            buddyId: 'lion',
            slot: 'hat',
            label: 'Sun King Crown',
            price: 90,
            subtitle: 'Fits squarely atop Leo\'s tuft',
          ),
          BespokeOutfitSpec(
            id: 'lion_amber_shades',
            buddyId: 'lion',
            slot: 'glasses',
            label: 'Savanna Aviators',
            price: 0,
            subtitle: 'Custom wide bridge for Leo',
          ),
          BespokeOutfitSpec(
            id: 'lion_scarlet_cape',
            buddyId: 'lion',
            slot: 'cape',
            label: 'Brave Lion Mantle',
            price: 100,
            subtitle: 'Drapes behind Leo\'s shoulders',
          ),
          BespokeOutfitSpec(
            id: 'lion_trail_boots',
            buddyId: 'lion',
            slot: 'boots',
            label: 'Paw Trail Boots',
            price: 85,
            subtitle: 'Cushioned boots for lion paws',
          ),
          BespokeOutfitSpec(
            id: 'lion_roar_badge',
            buddyId: 'lion',
            slot: 'badge',
            label: 'Golden Sun Medallion',
            price: 60,
            subtitle: 'Pins right on Leo\'s chest',
          ),
        ];
      case 'monster':
        return const [
          BespokeOutfitSpec(
            id: 'monster_bolt_cap',
            buddyId: 'monster',
            slot: 'hat',
            label: 'Star Antenna Cap',
            price: 0,
            subtitle: 'Clips neatly between Bloop\'s horns',
          ),
          BespokeOutfitSpec(
            id: 'monster_galaxy_helm',
            buddyId: 'monster',
            slot: 'hat',
            label: 'Galaxy Dome Hat',
            price: 95,
            subtitle: 'Curved wide fit for Bloop',
          ),
          BespokeOutfitSpec(
            id: 'monster_cyber_visor',
            buddyId: 'monster',
            slot: 'glasses',
            label: 'Cosmic Visor',
            price: 0,
            subtitle: 'Sleek wrap lens for Bloop\'s big eyes',
          ),
          BespokeOutfitSpec(
            id: 'monster_jet_wings',
            buddyId: 'monster',
            slot: 'cape',
            label: 'Nebula Jetpack',
            price: 110,
            subtitle: 'Dual booster pack for Bloop',
          ),
          BespokeOutfitSpec(
            id: 'monster_comet_boots',
            buddyId: 'monster',
            slot: 'boots',
            label: 'Comet Bounce Shoes',
            price: 85,
            subtitle: 'Wide grip soles for monster feet',
          ),
          BespokeOutfitSpec(
            id: 'monster_orb_badge',
            buddyId: 'monster',
            slot: 'badge',
            label: 'Nova Energy Badge',
            price: 60,
            subtitle: 'Glows over Bloop\'s tummy spot',
          ),
        ];
      case 'fox':
      default:
        return const [
          BespokeOutfitSpec(
            id: 'fox_leaf_cap',
            buddyId: 'fox',
            slot: 'hat',
            label: 'Woodland Ranger Cap',
            price: 0,
            subtitle: 'Cutouts for Trixie\'s fox ears',
          ),
          BespokeOutfitSpec(
            id: 'fox_acorn_crown',
            buddyId: 'fox',
            slot: 'hat',
            label: 'Acorn Princess Tiara',
            price: 90,
            subtitle: 'Nestles between Trixie\'s pointed ears',
          ),
          BespokeOutfitSpec(
            id: 'fox_sun_specs',
            buddyId: 'fox',
            slot: 'glasses',
            label: 'Starlight Glasses',
            price: 0,
            subtitle: 'Angled nose rest for a fox snout',
          ),
          BespokeOutfitSpec(
            id: 'fox_emerald_cape',
            buddyId: 'fox',
            slot: 'cape',
            label: 'Forest Hero Cloak',
            price: 100,
            subtitle: 'Flows cleanly above Trixie\'s bushy tail',
          ),
          BespokeOutfitSpec(
            id: 'fox_swift_boots',
            buddyId: 'fox',
            slot: 'boots',
            label: 'Swift Fox Boots',
            price: 85,
            subtitle: 'Slender laced boots for nimble paws',
          ),
          BespokeOutfitSpec(
            id: 'fox_compass_badge',
            buddyId: 'fox',
            slot: 'badge',
            label: 'Fox Scout Compass',
            price: 60,
            subtitle: 'Pinned neatly on Trixie\'s collar',
          ),
        ];
    }
  }

  Map<String, String?> getEquippedOutfitsForBuddy(String buddyId) {
    final raw = _cache['explorer_outfits_$buddyId'];
    if (raw is Map) {
      return {
        'hat': raw['hat'] as String?,
        'glasses': raw['glasses'] as String?,
        'cape': raw['cape'] as String?,
        'boots': raw['boots'] as String?,
        'badge': raw['badge'] as String?,
      };
    }
    if (buddyId == getSelectedBuddy()) {
      final legacy = _cache['explorer_outfits'];
      if (legacy is Map) {
        return {
          'hat': legacy['hat'] as String?,
          'glasses': legacy['glasses'] as String?,
          'cape': legacy['cape'] as String?,
          'boots': legacy['boots'] as String?,
          'badge': legacy['badge'] as String?,
        };
      }
    }
    return Map<String, String?>.from(defaultOutfitsForBuddy(buddyId));
  }

  Future<void> saveBuddyOutfits(
    String buddyId,
    Map<String, String?> outfits, {
    bool alsoSelectBuddy = false,
  }) async {
    await init();
    final cleanMap = {
      'hat': outfits['hat'],
      'glasses': outfits['glasses'],
      'cape': outfits['cape'],
      'boots': outfits['boots'],
      'badge': outfits['badge'],
    };
    _cache['explorer_outfits_$buddyId'] = cleanMap;
    if (alsoSelectBuddy) {
      _cache['explorer_buddy'] = buddyId;
    }
    if (buddyId == getSelectedBuddy()) {
      _cache['explorer_outfits'] = cleanMap;
    }
    await _persist();
  }

  // --- Mistakes Bank (Child Review & Progress Reference) ---
  List<MistakeEntry> getMistakes() {
    final raw = _cache['mistakes_bank'];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((m) => MistakeEntry.fromJson(Map<String, dynamic>.from(m)))
          .toList()
        ..sort((a, b) => b.timestampMs.compareTo(a.timestampMs));
    }
    return const [];
  }

  Future<void> recordMistake({
    required int levelNumber,
    int? unitNumber,
    required String skill,
    required String question,
    required String chosenAnswer,
    required String correctAnswer,
    required String tip,
  }) async {
    await init();
    final list = getMistakes().toList();
    // Deduplicate identical question+correctAnswer so bank remains tidy
    list.removeWhere(
      (e) =>
          e.question.trim().toLowerCase() == question.trim().toLowerCase() &&
          e.correctAnswer.trim().toLowerCase() ==
              correctAnswer.trim().toLowerCase(),
    );
    list.insert(
      0,
      MistakeEntry(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        levelNumber: levelNumber,
        unitNumber: unitNumber,
        skill: skill,
        question: question.trim(),
        chosenAnswer: chosenAnswer.trim(),
        correctAnswer: correctAnswer.trim(),
        tip: tip.trim(),
        timestampMs: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    if (list.length > 60) {
      list.removeRange(60, list.length);
    }
    _cache['mistakes_bank'] = list.map((e) => e.toJson()).toList();
    await _persist();
  }

  Future<void> removeMistake(String id) async {
    await init();
    final list = getMistakes()..removeWhere((e) => e.id == id);
    _cache['mistakes_bank'] = list.map((e) => e.toJson()).toList();
    await _persist();
  }

  Future<void> clearAllMistakes() async {
    await init();
    _cache.remove('mistakes_bank');
    await _persist();
  }

  // --- Admin Per-Unit Content, Song & Video Overrides ---
  UnitMediaConfig? getUnitMediaConfig(int levelNumber, int unitNumber) {
    final raw = _cache['unit_media_${levelNumber}_$unitNumber'];
    if (raw is Map) {
      return UnitMediaConfig.fromJson(Map<String, dynamic>.from(raw));
    }
    return null;
  }

  Future<void> saveUnitMediaConfig(UnitMediaConfig config) async {
    await init();
    _cache['unit_media_${config.levelNumber}_${config.unitNumber}'] =
        config.toJson();
    await _persist();
  }

  Future<void> clearUnitMediaConfig(int levelNumber, int unitNumber) async {
    await init();
    _cache.remove('unit_media_${levelNumber}_$unitNumber');
    await _persist();
  }
}

class BespokeOutfitSpec {
  final String id;
  final String buddyId;
  final String slot;
  final String label;
  final int price;
  final String subtitle;

  const BespokeOutfitSpec({
    required this.id,
    required this.buddyId,
    required this.slot,
    required this.label,
    required this.price,
    required this.subtitle,
  });
}

class MistakeEntry {
  final String id;
  final int levelNumber;
  final int? unitNumber;
  final String skill;
  final String question;
  final String chosenAnswer;
  final String correctAnswer;
  final String tip;
  final int timestampMs;

  const MistakeEntry({
    required this.id,
    required this.levelNumber,
    this.unitNumber,
    required this.skill,
    required this.question,
    required this.chosenAnswer,
    required this.correctAnswer,
    required this.tip,
    required this.timestampMs,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'levelNumber': levelNumber,
        'unitNumber': unitNumber,
        'skill': skill,
        'question': question,
        'chosenAnswer': chosenAnswer,
        'correctAnswer': correctAnswer,
        'tip': tip,
        'timestampMs': timestampMs,
      };

  factory MistakeEntry.fromJson(Map<String, dynamic> json) => MistakeEntry(
        id: json['id'] as String? ?? '0',
        levelNumber: json['levelNumber'] as int? ?? 1,
        unitNumber: json['unitNumber'] as int?,
        skill: json['skill'] as String? ?? 'Quiz',
        question: json['question'] as String? ?? '',
        chosenAnswer: json['chosenAnswer'] as String? ?? '',
        correctAnswer: json['correctAnswer'] as String? ?? '',
        tip: json['tip'] as String? ?? '',
        timestampMs: json['timestampMs'] as int? ?? 0,
      );
}

class UnitMediaConfig {
  final int levelNumber;
  final int unitNumber;
  final String customTitle;
  final String customSubtitle;
  final String audioSource;
  final String videoSource;
  final String lyrics;
  final String sceneName;

  const UnitMediaConfig({
    required this.levelNumber,
    required this.unitNumber,
    this.customTitle = '',
    this.customSubtitle = '',
    this.audioSource = '',
    this.videoSource = '',
    this.lyrics = '',
    this.sceneName = 'sunnyMeadow',
  });

  Map<String, dynamic> toJson() => {
        'levelNumber': levelNumber,
        'unitNumber': unitNumber,
        'customTitle': customTitle,
        'customSubtitle': customSubtitle,
        'audioSource': audioSource,
        'videoSource': videoSource,
        'lyrics': lyrics,
        'sceneName': sceneName,
      };

  factory UnitMediaConfig.fromJson(Map<String, dynamic> json) =>
      UnitMediaConfig(
        levelNumber: json['levelNumber'] as int? ?? 1,
        unitNumber: json['unitNumber'] as int? ?? 1,
        customTitle: json['customTitle'] as String? ?? '',
        customSubtitle: json['customSubtitle'] as String? ?? '',
        audioSource: json['audioSource'] as String? ?? '',
        videoSource: json['videoSource'] as String? ?? '',
        lyrics: json['lyrics'] as String? ?? '',
        sceneName: json['sceneName'] as String? ?? 'sunnyMeadow',
      );
}

class ExplorerRankInfo {
  final String title;
  final String emoji;
  final int minStars;
  final int nextTargetStars;
  final double progress;

  const ExplorerRankInfo({
    required this.title,
    required this.emoji,
    required this.minStars,
    required this.nextTargetStars,
    required this.progress,
  });
}
