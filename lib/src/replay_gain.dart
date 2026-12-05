/// ReplayGain mode enumeration for audio playback loudness normalization.
enum ReplayGainMode {
  off(0),
  track(1),
  album(2);

  final int value;
  const ReplayGainMode(this.value);

  static ReplayGainMode fromValue(int v) =>
      ReplayGainMode.values.firstWhere(
        (m) => m.value == v,
        orElse: () => off,
      );
}

/// ReplayGain settings for the audio engine.
class ReplayGainSettings {
  /// Whether ReplayGain is enabled globally.
  final bool enabled;

  /// ReplayGain mode: Off, Track, or Album.
  final ReplayGainMode mode;

  /// Target loudness in LUFS (default -14 for Spotify standard).
  final double targetLufs;

  /// Peak clamp threshold in dBFS (default -1.0 dBFS).
  final double peakClampDb;

  const ReplayGainSettings({
    required this.enabled,
    required this.mode,
    required this.targetLufs,
    required this.peakClampDb,
  });

  /// Default settings: ReplayGain disabled, Track mode, Spotify standard values.
  factory ReplayGainSettings.defaultSettings() => const ReplayGainSettings(
        enabled: false,
        mode: ReplayGainMode.track,
        targetLufs: -14.0,
        peakClampDb: -1.0,
      );

  ReplayGainSettings copyWith({
    bool? enabled,
    ReplayGainMode? mode,
    double? targetLufs,
    double? peakClampDb,
  }) {
    return ReplayGainSettings(
      enabled: enabled ?? this.enabled,
      mode: mode ?? this.mode,
      targetLufs: targetLufs ?? this.targetLufs,
      peakClampDb: peakClampDb ?? this.peakClampDb,
    );
  }
}

/// ReplayGain tags extracted from an audio file.
class ReplayGainTags {
  /// Track gain in dB (from REPLAYGAIN_TRACK_GAIN tag).
  final double? trackGainDb;

  /// Track peak (from REPLAYGAIN_TRACK_PEAK tag, as linear value 0.0-1.0).
  final double? trackPeak;

  /// Album gain in dB (from REPLAYGAIN_ALBUM_GAIN tag).
  final double? albumGainDb;

  /// Album peak (from REPLAYGAIN_ALBUM_PEAK tag, as linear value 0.0-1.0).
  final double? albumPeak;

  const ReplayGainTags({
    this.trackGainDb,
    this.trackPeak,
    this.albumGainDb,
    this.albumPeak,
  });

  /// Returns the gain to apply for the current mode.
  double get appliedGain {
    // If we have album gain and mode is album, use that
    if (albumGainDb != null && albumPeak != null && albumPeak! > 0) {
      return albumGainDb!;
    }
    else if (trackGainDb != null && trackPeak != null && trackPeak! > 0) {
      return trackGainDb!;
    }
    return 0.0;
  }

  /// Returns the peak factor (ratio of max peak to 1.0).
  double get peakFactor {
    final peak = trackPeak ?? albumPeak ?? 1.0;
    // If peak is >= 1.0, we need to clamp
    if (peak <= 1.0) return 1.0;
    return peak;
  }

  /// Whether this track has valid ReplayGain tags.
  bool get hasValidTags =>
      (trackGainDb != null && trackPeak != null) ||
      (albumGainDb != null && albumPeak != null);
}