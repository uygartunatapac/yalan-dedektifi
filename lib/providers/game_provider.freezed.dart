// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'game_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$GameState {
  List<SuspectResponse> get messages => throw _privateConstructorUsedError;
  List<String> get userMessages => throw _privateConstructorUsedError;
  int get currentStressLevel => throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;
  bool get isConfessed => throw _privateConstructorUsedError;
  bool get stressFlash => throw _privateConstructorUsedError;
  String? get selectedCharacterId => throw _privateConstructorUsedError;
  String? get lastExpression => throw _privateConstructorUsedError;
  String? get lastLieResult => throw _privateConstructorUsedError;
  List<bool> get messageLieFlags => throw _privateConstructorUsedError;
  Set<int> get checkedMessageIndices => throw _privateConstructorUsedError;
  List<String> get usedEvidenceIds => throw _privateConstructorUsedError;
  String? get lastPresentedEvidenceName => throw _privateConstructorUsedError;
  int get hintCount => throw _privateConstructorUsedError;
  bool get isHintLoading => throw _privateConstructorUsedError;
  String? get lastHintMessage => throw _privateConstructorUsedError;
  String get languageCode =>
      throw _privateConstructorUsedError; // U3: İstatistikler
  int get totalLiesCaught => throw _privateConstructorUsedError;
  int get totalWrongAccusations => throw _privateConstructorUsedError;
  int get totalEvidencePresented => throw _privateConstructorUsedError;
  int get turnsUsed => throw _privateConstructorUsedError;
  int get maxTurns => throw _privateConstructorUsedError;
  bool get isGameOver => throw _privateConstructorUsedError;

  /// Create a copy of GameState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $GameStateCopyWith<GameState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GameStateCopyWith<$Res> {
  factory $GameStateCopyWith(GameState value, $Res Function(GameState) then) =
      _$GameStateCopyWithImpl<$Res, GameState>;
  @useResult
  $Res call({
    List<SuspectResponse> messages,
    List<String> userMessages,
    int currentStressLevel,
    bool isLoading,
    bool isConfessed,
    bool stressFlash,
    String? selectedCharacterId,
    String? lastExpression,
    String? lastLieResult,
    List<bool> messageLieFlags,
    Set<int> checkedMessageIndices,
    List<String> usedEvidenceIds,
    String? lastPresentedEvidenceName,
    int hintCount,
    bool isHintLoading,
    String? lastHintMessage,
    String languageCode,
    int totalLiesCaught,
    int totalWrongAccusations,
    int totalEvidencePresented,
    int turnsUsed,
    int maxTurns,
    bool isGameOver,
  });
}

/// @nodoc
class _$GameStateCopyWithImpl<$Res, $Val extends GameState>
    implements $GameStateCopyWith<$Res> {
  _$GameStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of GameState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? messages = null,
    Object? userMessages = null,
    Object? currentStressLevel = null,
    Object? isLoading = null,
    Object? isConfessed = null,
    Object? stressFlash = null,
    Object? selectedCharacterId = freezed,
    Object? lastExpression = freezed,
    Object? lastLieResult = freezed,
    Object? messageLieFlags = null,
    Object? checkedMessageIndices = null,
    Object? usedEvidenceIds = null,
    Object? lastPresentedEvidenceName = freezed,
    Object? hintCount = null,
    Object? isHintLoading = null,
    Object? lastHintMessage = freezed,
    Object? languageCode = null,
    Object? totalLiesCaught = null,
    Object? totalWrongAccusations = null,
    Object? totalEvidencePresented = null,
    Object? turnsUsed = null,
    Object? maxTurns = null,
    Object? isGameOver = null,
  }) {
    return _then(
      _value.copyWith(
            messages: null == messages
                ? _value.messages
                : messages // ignore: cast_nullable_to_non_nullable
                      as List<SuspectResponse>,
            userMessages: null == userMessages
                ? _value.userMessages
                : userMessages // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            currentStressLevel: null == currentStressLevel
                ? _value.currentStressLevel
                : currentStressLevel // ignore: cast_nullable_to_non_nullable
                      as int,
            isLoading: null == isLoading
                ? _value.isLoading
                : isLoading // ignore: cast_nullable_to_non_nullable
                      as bool,
            isConfessed: null == isConfessed
                ? _value.isConfessed
                : isConfessed // ignore: cast_nullable_to_non_nullable
                      as bool,
            stressFlash: null == stressFlash
                ? _value.stressFlash
                : stressFlash // ignore: cast_nullable_to_non_nullable
                      as bool,
            selectedCharacterId: freezed == selectedCharacterId
                ? _value.selectedCharacterId
                : selectedCharacterId // ignore: cast_nullable_to_non_nullable
                      as String?,
            lastExpression: freezed == lastExpression
                ? _value.lastExpression
                : lastExpression // ignore: cast_nullable_to_non_nullable
                      as String?,
            lastLieResult: freezed == lastLieResult
                ? _value.lastLieResult
                : lastLieResult // ignore: cast_nullable_to_non_nullable
                      as String?,
            messageLieFlags: null == messageLieFlags
                ? _value.messageLieFlags
                : messageLieFlags // ignore: cast_nullable_to_non_nullable
                      as List<bool>,
            checkedMessageIndices: null == checkedMessageIndices
                ? _value.checkedMessageIndices
                : checkedMessageIndices // ignore: cast_nullable_to_non_nullable
                      as Set<int>,
            usedEvidenceIds: null == usedEvidenceIds
                ? _value.usedEvidenceIds
                : usedEvidenceIds // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            lastPresentedEvidenceName: freezed == lastPresentedEvidenceName
                ? _value.lastPresentedEvidenceName
                : lastPresentedEvidenceName // ignore: cast_nullable_to_non_nullable
                      as String?,
            hintCount: null == hintCount
                ? _value.hintCount
                : hintCount // ignore: cast_nullable_to_non_nullable
                      as int,
            isHintLoading: null == isHintLoading
                ? _value.isHintLoading
                : isHintLoading // ignore: cast_nullable_to_non_nullable
                      as bool,
            lastHintMessage: freezed == lastHintMessage
                ? _value.lastHintMessage
                : lastHintMessage // ignore: cast_nullable_to_non_nullable
                      as String?,
            languageCode: null == languageCode
                ? _value.languageCode
                : languageCode // ignore: cast_nullable_to_non_nullable
                      as String,
            totalLiesCaught: null == totalLiesCaught
                ? _value.totalLiesCaught
                : totalLiesCaught // ignore: cast_nullable_to_non_nullable
                      as int,
            totalWrongAccusations: null == totalWrongAccusations
                ? _value.totalWrongAccusations
                : totalWrongAccusations // ignore: cast_nullable_to_non_nullable
                      as int,
            totalEvidencePresented: null == totalEvidencePresented
                ? _value.totalEvidencePresented
                : totalEvidencePresented // ignore: cast_nullable_to_non_nullable
                      as int,
            turnsUsed: null == turnsUsed
                ? _value.turnsUsed
                : turnsUsed // ignore: cast_nullable_to_non_nullable
                      as int,
            maxTurns: null == maxTurns
                ? _value.maxTurns
                : maxTurns // ignore: cast_nullable_to_non_nullable
                      as int,
            isGameOver: null == isGameOver
                ? _value.isGameOver
                : isGameOver // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$GameStateImplCopyWith<$Res>
    implements $GameStateCopyWith<$Res> {
  factory _$$GameStateImplCopyWith(
    _$GameStateImpl value,
    $Res Function(_$GameStateImpl) then,
  ) = __$$GameStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    List<SuspectResponse> messages,
    List<String> userMessages,
    int currentStressLevel,
    bool isLoading,
    bool isConfessed,
    bool stressFlash,
    String? selectedCharacterId,
    String? lastExpression,
    String? lastLieResult,
    List<bool> messageLieFlags,
    Set<int> checkedMessageIndices,
    List<String> usedEvidenceIds,
    String? lastPresentedEvidenceName,
    int hintCount,
    bool isHintLoading,
    String? lastHintMessage,
    String languageCode,
    int totalLiesCaught,
    int totalWrongAccusations,
    int totalEvidencePresented,
    int turnsUsed,
    int maxTurns,
    bool isGameOver,
  });
}

/// @nodoc
class __$$GameStateImplCopyWithImpl<$Res>
    extends _$GameStateCopyWithImpl<$Res, _$GameStateImpl>
    implements _$$GameStateImplCopyWith<$Res> {
  __$$GameStateImplCopyWithImpl(
    _$GameStateImpl _value,
    $Res Function(_$GameStateImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of GameState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? messages = null,
    Object? userMessages = null,
    Object? currentStressLevel = null,
    Object? isLoading = null,
    Object? isConfessed = null,
    Object? stressFlash = null,
    Object? selectedCharacterId = freezed,
    Object? lastExpression = freezed,
    Object? lastLieResult = freezed,
    Object? messageLieFlags = null,
    Object? checkedMessageIndices = null,
    Object? usedEvidenceIds = null,
    Object? lastPresentedEvidenceName = freezed,
    Object? hintCount = null,
    Object? isHintLoading = null,
    Object? lastHintMessage = freezed,
    Object? languageCode = null,
    Object? totalLiesCaught = null,
    Object? totalWrongAccusations = null,
    Object? totalEvidencePresented = null,
    Object? turnsUsed = null,
    Object? maxTurns = null,
    Object? isGameOver = null,
  }) {
    return _then(
      _$GameStateImpl(
        messages: null == messages
            ? _value._messages
            : messages // ignore: cast_nullable_to_non_nullable
                  as List<SuspectResponse>,
        userMessages: null == userMessages
            ? _value._userMessages
            : userMessages // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        currentStressLevel: null == currentStressLevel
            ? _value.currentStressLevel
            : currentStressLevel // ignore: cast_nullable_to_non_nullable
                  as int,
        isLoading: null == isLoading
            ? _value.isLoading
            : isLoading // ignore: cast_nullable_to_non_nullable
                  as bool,
        isConfessed: null == isConfessed
            ? _value.isConfessed
            : isConfessed // ignore: cast_nullable_to_non_nullable
                  as bool,
        stressFlash: null == stressFlash
            ? _value.stressFlash
            : stressFlash // ignore: cast_nullable_to_non_nullable
                  as bool,
        selectedCharacterId: freezed == selectedCharacterId
            ? _value.selectedCharacterId
            : selectedCharacterId // ignore: cast_nullable_to_non_nullable
                  as String?,
        lastExpression: freezed == lastExpression
            ? _value.lastExpression
            : lastExpression // ignore: cast_nullable_to_non_nullable
                  as String?,
        lastLieResult: freezed == lastLieResult
            ? _value.lastLieResult
            : lastLieResult // ignore: cast_nullable_to_non_nullable
                  as String?,
        messageLieFlags: null == messageLieFlags
            ? _value._messageLieFlags
            : messageLieFlags // ignore: cast_nullable_to_non_nullable
                  as List<bool>,
        checkedMessageIndices: null == checkedMessageIndices
            ? _value._checkedMessageIndices
            : checkedMessageIndices // ignore: cast_nullable_to_non_nullable
                  as Set<int>,
        usedEvidenceIds: null == usedEvidenceIds
            ? _value._usedEvidenceIds
            : usedEvidenceIds // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        lastPresentedEvidenceName: freezed == lastPresentedEvidenceName
            ? _value.lastPresentedEvidenceName
            : lastPresentedEvidenceName // ignore: cast_nullable_to_non_nullable
                  as String?,
        hintCount: null == hintCount
            ? _value.hintCount
            : hintCount // ignore: cast_nullable_to_non_nullable
                  as int,
        isHintLoading: null == isHintLoading
            ? _value.isHintLoading
            : isHintLoading // ignore: cast_nullable_to_non_nullable
                  as bool,
        lastHintMessage: freezed == lastHintMessage
            ? _value.lastHintMessage
            : lastHintMessage // ignore: cast_nullable_to_non_nullable
                  as String?,
        languageCode: null == languageCode
            ? _value.languageCode
            : languageCode // ignore: cast_nullable_to_non_nullable
                  as String,
        totalLiesCaught: null == totalLiesCaught
            ? _value.totalLiesCaught
            : totalLiesCaught // ignore: cast_nullable_to_non_nullable
                  as int,
        totalWrongAccusations: null == totalWrongAccusations
            ? _value.totalWrongAccusations
            : totalWrongAccusations // ignore: cast_nullable_to_non_nullable
                  as int,
        totalEvidencePresented: null == totalEvidencePresented
            ? _value.totalEvidencePresented
            : totalEvidencePresented // ignore: cast_nullable_to_non_nullable
                  as int,
        turnsUsed: null == turnsUsed
            ? _value.turnsUsed
            : turnsUsed // ignore: cast_nullable_to_non_nullable
                  as int,
        maxTurns: null == maxTurns
            ? _value.maxTurns
            : maxTurns // ignore: cast_nullable_to_non_nullable
                  as int,
        isGameOver: null == isGameOver
            ? _value.isGameOver
            : isGameOver // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc

class _$GameStateImpl implements _GameState {
  const _$GameStateImpl({
    final List<SuspectResponse> messages = const [],
    final List<String> userMessages = const [],
    this.currentStressLevel = 0,
    this.isLoading = false,
    this.isConfessed = false,
    this.stressFlash = false,
    this.selectedCharacterId,
    this.lastExpression,
    this.lastLieResult,
    final List<bool> messageLieFlags = const [],
    final Set<int> checkedMessageIndices = const {},
    final List<String> usedEvidenceIds = const [],
    this.lastPresentedEvidenceName,
    this.hintCount = 1,
    this.isHintLoading = false,
    this.lastHintMessage,
    this.languageCode = 'tr',
    this.totalLiesCaught = 0,
    this.totalWrongAccusations = 0,
    this.totalEvidencePresented = 0,
    this.turnsUsed = 0,
    this.maxTurns = 25,
    this.isGameOver = false,
  }) : _messages = messages,
       _userMessages = userMessages,
       _messageLieFlags = messageLieFlags,
       _checkedMessageIndices = checkedMessageIndices,
       _usedEvidenceIds = usedEvidenceIds;

  final List<SuspectResponse> _messages;
  @override
  @JsonKey()
  List<SuspectResponse> get messages {
    if (_messages is EqualUnmodifiableListView) return _messages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_messages);
  }

  final List<String> _userMessages;
  @override
  @JsonKey()
  List<String> get userMessages {
    if (_userMessages is EqualUnmodifiableListView) return _userMessages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_userMessages);
  }

  @override
  @JsonKey()
  final int currentStressLevel;
  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isConfessed;
  @override
  @JsonKey()
  final bool stressFlash;
  @override
  final String? selectedCharacterId;
  @override
  final String? lastExpression;
  @override
  final String? lastLieResult;
  final List<bool> _messageLieFlags;
  @override
  @JsonKey()
  List<bool> get messageLieFlags {
    if (_messageLieFlags is EqualUnmodifiableListView) return _messageLieFlags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_messageLieFlags);
  }

  final Set<int> _checkedMessageIndices;
  @override
  @JsonKey()
  Set<int> get checkedMessageIndices {
    if (_checkedMessageIndices is EqualUnmodifiableSetView)
      return _checkedMessageIndices;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableSetView(_checkedMessageIndices);
  }

  final List<String> _usedEvidenceIds;
  @override
  @JsonKey()
  List<String> get usedEvidenceIds {
    if (_usedEvidenceIds is EqualUnmodifiableListView) return _usedEvidenceIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_usedEvidenceIds);
  }

  @override
  final String? lastPresentedEvidenceName;
  @override
  @JsonKey()
  final int hintCount;
  @override
  @JsonKey()
  final bool isHintLoading;
  @override
  final String? lastHintMessage;
  @override
  @JsonKey()
  final String languageCode;
  // U3: İstatistikler
  @override
  @JsonKey()
  final int totalLiesCaught;
  @override
  @JsonKey()
  final int totalWrongAccusations;
  @override
  @JsonKey()
  final int totalEvidencePresented;
  @override
  @JsonKey()
  final int turnsUsed;
  @override
  @JsonKey()
  final int maxTurns;
  @override
  @JsonKey()
  final bool isGameOver;

  @override
  String toString() {
    return 'GameState(messages: $messages, userMessages: $userMessages, currentStressLevel: $currentStressLevel, isLoading: $isLoading, isConfessed: $isConfessed, stressFlash: $stressFlash, selectedCharacterId: $selectedCharacterId, lastExpression: $lastExpression, lastLieResult: $lastLieResult, messageLieFlags: $messageLieFlags, checkedMessageIndices: $checkedMessageIndices, usedEvidenceIds: $usedEvidenceIds, lastPresentedEvidenceName: $lastPresentedEvidenceName, hintCount: $hintCount, isHintLoading: $isHintLoading, lastHintMessage: $lastHintMessage, languageCode: $languageCode, totalLiesCaught: $totalLiesCaught, totalWrongAccusations: $totalWrongAccusations, totalEvidencePresented: $totalEvidencePresented, turnsUsed: $turnsUsed, maxTurns: $maxTurns, isGameOver: $isGameOver)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GameStateImpl &&
            const DeepCollectionEquality().equals(other._messages, _messages) &&
            const DeepCollectionEquality().equals(
              other._userMessages,
              _userMessages,
            ) &&
            (identical(other.currentStressLevel, currentStressLevel) ||
                other.currentStressLevel == currentStressLevel) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isConfessed, isConfessed) ||
                other.isConfessed == isConfessed) &&
            (identical(other.stressFlash, stressFlash) ||
                other.stressFlash == stressFlash) &&
            (identical(other.selectedCharacterId, selectedCharacterId) ||
                other.selectedCharacterId == selectedCharacterId) &&
            (identical(other.lastExpression, lastExpression) ||
                other.lastExpression == lastExpression) &&
            (identical(other.lastLieResult, lastLieResult) ||
                other.lastLieResult == lastLieResult) &&
            const DeepCollectionEquality().equals(
              other._messageLieFlags,
              _messageLieFlags,
            ) &&
            const DeepCollectionEquality().equals(
              other._checkedMessageIndices,
              _checkedMessageIndices,
            ) &&
            const DeepCollectionEquality().equals(
              other._usedEvidenceIds,
              _usedEvidenceIds,
            ) &&
            (identical(
                  other.lastPresentedEvidenceName,
                  lastPresentedEvidenceName,
                ) ||
                other.lastPresentedEvidenceName == lastPresentedEvidenceName) &&
            (identical(other.hintCount, hintCount) ||
                other.hintCount == hintCount) &&
            (identical(other.isHintLoading, isHintLoading) ||
                other.isHintLoading == isHintLoading) &&
            (identical(other.lastHintMessage, lastHintMessage) ||
                other.lastHintMessage == lastHintMessage) &&
            (identical(other.languageCode, languageCode) ||
                other.languageCode == languageCode) &&
            (identical(other.totalLiesCaught, totalLiesCaught) ||
                other.totalLiesCaught == totalLiesCaught) &&
            (identical(other.totalWrongAccusations, totalWrongAccusations) ||
                other.totalWrongAccusations == totalWrongAccusations) &&
            (identical(other.totalEvidencePresented, totalEvidencePresented) ||
                other.totalEvidencePresented == totalEvidencePresented) &&
            (identical(other.turnsUsed, turnsUsed) ||
                other.turnsUsed == turnsUsed) &&
            (identical(other.maxTurns, maxTurns) ||
                other.maxTurns == maxTurns) &&
            (identical(other.isGameOver, isGameOver) ||
                other.isGameOver == isGameOver));
  }

  @override
  int get hashCode => Object.hashAll([
    runtimeType,
    const DeepCollectionEquality().hash(_messages),
    const DeepCollectionEquality().hash(_userMessages),
    currentStressLevel,
    isLoading,
    isConfessed,
    stressFlash,
    selectedCharacterId,
    lastExpression,
    lastLieResult,
    const DeepCollectionEquality().hash(_messageLieFlags),
    const DeepCollectionEquality().hash(_checkedMessageIndices),
    const DeepCollectionEquality().hash(_usedEvidenceIds),
    lastPresentedEvidenceName,
    hintCount,
    isHintLoading,
    lastHintMessage,
    languageCode,
    totalLiesCaught,
    totalWrongAccusations,
    totalEvidencePresented,
    turnsUsed,
    maxTurns,
    isGameOver,
  ]);

  /// Create a copy of GameState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$GameStateImplCopyWith<_$GameStateImpl> get copyWith =>
      __$$GameStateImplCopyWithImpl<_$GameStateImpl>(this, _$identity);
}

abstract class _GameState implements GameState {
  const factory _GameState({
    final List<SuspectResponse> messages,
    final List<String> userMessages,
    final int currentStressLevel,
    final bool isLoading,
    final bool isConfessed,
    final bool stressFlash,
    final String? selectedCharacterId,
    final String? lastExpression,
    final String? lastLieResult,
    final List<bool> messageLieFlags,
    final Set<int> checkedMessageIndices,
    final List<String> usedEvidenceIds,
    final String? lastPresentedEvidenceName,
    final int hintCount,
    final bool isHintLoading,
    final String? lastHintMessage,
    final String languageCode,
    final int totalLiesCaught,
    final int totalWrongAccusations,
    final int totalEvidencePresented,
    final int turnsUsed,
    final int maxTurns,
    final bool isGameOver,
  }) = _$GameStateImpl;

  @override
  List<SuspectResponse> get messages;
  @override
  List<String> get userMessages;
  @override
  int get currentStressLevel;
  @override
  bool get isLoading;
  @override
  bool get isConfessed;
  @override
  bool get stressFlash;
  @override
  String? get selectedCharacterId;
  @override
  String? get lastExpression;
  @override
  String? get lastLieResult;
  @override
  List<bool> get messageLieFlags;
  @override
  Set<int> get checkedMessageIndices;
  @override
  List<String> get usedEvidenceIds;
  @override
  String? get lastPresentedEvidenceName;
  @override
  int get hintCount;
  @override
  bool get isHintLoading;
  @override
  String? get lastHintMessage;
  @override
  String get languageCode; // U3: İstatistikler
  @override
  int get totalLiesCaught;
  @override
  int get totalWrongAccusations;
  @override
  int get totalEvidencePresented;
  @override
  int get turnsUsed;
  @override
  int get maxTurns;
  @override
  bool get isGameOver;

  /// Create a copy of GameState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$GameStateImplCopyWith<_$GameStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
