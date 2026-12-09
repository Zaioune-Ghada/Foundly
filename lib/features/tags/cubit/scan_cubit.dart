import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/tag_service.dart';

enum ScanMode { linkTag, findTag }

enum ScanOutcome { openTag, createTag, finderPortal, invalid }

class ScanResult {
  const ScanResult(this.outcome, [this.tagId = '']);

  final ScanOutcome outcome;
  final String tagId;

  bool get isInvalid => outcome == ScanOutcome.invalid;
}

class ScanState {
  const ScanState({
    this.mode = ScanMode.linkTag,
    this.resolving = false,
    this.error,
  });

  final ScanMode mode;
  final bool resolving;
  final String? error;

  ScanState copyWith({
    ScanMode? mode,
    bool? resolving,
    String? error,
    bool clearError = false,
  }) {
    return ScanState(
      mode: mode ?? this.mode,
      resolving: resolving ?? this.resolving,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Drives the scan portal. Two modes:
///  * [ScanMode.linkTag] – scan a tag you own and link it to an item.
///  * [ScanMode.findTag] – you found an item: open the public finder portal.
class ScanCubit extends Cubit<ScanState> {
  ScanCubit({ScanMode initialMode = ScanMode.linkTag})
    : super(ScanState(mode: initialMode));

  void setMode(ScanMode mode) {
    if (state.mode == mode) return;
    emit(ScanState(mode: mode));
  }

  static String? extractTagId(String raw) {
    final upper = raw.trim().toUpperCase();
    final match = RegExp(r'TAG-[A-Z0-9]{4,12}').firstMatch(upper);
    if (match != null) return match.group(0);

    if (upper.contains('/T/')) {
      final segment = upper.split('/T/').last.split('?').first.split('/').first;
      if (segment.isNotEmpty) return TagService.normaliseCode(segment);
    }
    if (RegExp(r'^[A-Z0-9]{4,12}$').hasMatch(upper)) {
      return TagService.normaliseCode(upper);
    }
    return null;
  }

  /// Resolves a scanned value (or a typed code) according to the active mode.
  Future<ScanResult> resolve(String raw) async {
    final tagId = extractTagId(raw);
    if (tagId == null) return const ScanResult(ScanOutcome.invalid);
    if (isClosed) return const ScanResult(ScanOutcome.invalid);

    if (state.mode == ScanMode.findTag) {
      return ScanResult(ScanOutcome.finderPortal, tagId);
    }

    emit(state.copyWith(resolving: true, clearError: true));
    try {
      final tag =
          TagService.instance.byId(tagId) ??
          await TagService.instance.fetchById(tagId);
      if (isClosed) return const ScanResult(ScanOutcome.invalid);
      emit(state.copyWith(resolving: false));
      return ScanResult(
        tag == null ? ScanOutcome.createTag : ScanOutcome.openTag,
        tagId,
      );
    } catch (error) {
      if (!isClosed) {
        emit(state.copyWith(resolving: false, error: '$error'));
      }
      return ScanResult(ScanOutcome.createTag, tagId);
    }
  }
}
