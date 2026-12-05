import 'package:clingfy/ui/platform/widgets/app_form_row.dart';
import 'package:clingfy/ui/platform/widgets/app_settings_group.dart';
import 'package:clingfy/ui/platform/widgets/app_sidebar_rail_button.dart';
import 'package:clingfy/ui/platform/widgets/app_sidebar_tokens.dart';
import 'package:clingfy/ui/platform/widgets/responsive_shell_scope.dart';
import 'package:flutter/material.dart' hide PlatformMenuItem;
import 'package:clingfy/core/models/app_models.dart';
import 'package:clingfy/core/overlay/overlay_mode.dart';
import 'package:clingfy/app/home/recording/widgets/recording_audio_section.dart';
import 'package:clingfy/app/home/recording/widgets/recording_camera_section.dart';
import 'package:clingfy/app/home/recording/widgets/recording_capture_settings_section.dart';
import 'package:clingfy/app/home/recording/widgets/recording_output_section.dart';
import 'package:clingfy/app/home/recording/widgets/recording_overlay_section.dart';
import 'package:clingfy/app/home/recording/widgets/recording_source_section.dart';
import 'package:clingfy/app/home/recording/widgets/overlay_segmented.dart';
import 'package:clingfy/l10n/app_localizations.dart';
import 'package:clingfy/ui/platform/widgets/app_pane_header.dart';
import 'package:clingfy/ui/platform/platform_kind.dart';

class RecordingSidebarRail extends StatelessWidget {
  const RecordingSidebarRail({
    super.key,
    required this.selectedIndex,
    required this.onSelectedIndexChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelectedIndexChanged;

  @override
  Widget build(BuildContext context) {
    final metrics = context.shellMetricsOrNull;
    final sectionGap =
        metrics?.sidebarSectionGap ?? AppSidebarTokens.sectionGap;
    return Column(
      children: [
        SizedBox(height: sectionGap),
        _RecordingRailItem(
          icon: Icons.monitor,
          label: AppLocalizations.of(context)!.tabScreenAudio,
          index: 0,
          isSelected: selectedIndex == 0,
          onTap: onSelectedIndexChanged,
        ),
        SizedBox(height: sectionGap),
        _RecordingRailItem(
          icon: Icons.face,
          label: AppLocalizations.of(context)!.tabFaceCam,
          index: 1,
          isSelected: selectedIndex == 1,
          onTap: onSelectedIndexChanged,
        ),
        SizedBox(height: sectionGap),
        _RecordingRailItem(
          icon: Icons.tune,
          label: AppLocalizations.of(context)!.output,
          index: 2,
          isSelected: selectedIndex == 2,
          onTap: onSelectedIndexChanged,
        ),
      ],
    );
  }
}

class _RecordingRailItem extends StatelessWidget {
  const _RecordingRailItem({
    required this.icon,
    required this.label,
    required this.index,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int index;
  final bool isSelected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final metrics = context.shellMetricsOrNull;
    final verticalPadding =
        metrics?.sidebarRailItemVerticalPadding ??
        AppSidebarTokens.railItemVerticalPadding;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      child: AppSidebarRailButton(
        buttonKey: ValueKey('recording_sidebar_rail_tile_$index'),
        icon: icon,
        tooltip: label,
        semanticsLabel: label,
        selected: isSelected,
        onTap: () => onTap(index),
      ),
    );
  }
}

class RecordingOptionsSidebar extends StatelessWidget {
  final bool isRecording;
  final int selectedIndex;

  // Record Tab
  final DisplayTargetMode targetMode;
  final List<DisplayInfo> displays;
  final int? selectedDisplayId;
  final List<AppWindowInfo> appWindows;
  final int? selectedAppWindowId;
  final bool loadingAppWindows;
  final List<AudioSource> audioSources;
  final String selectedAudioSourceId;
  final bool loadingAudio;
  final bool systemAudioEnabled;

  /// See [RecordingAudioSection.systemAudioBleedRisk]. Defaults false so a
  /// caller that cannot probe the output route simply shows no warning.
  final bool systemAudioBleedRisk;
  final double micInputLevelLinear;
  final double micInputLevelDbfs;
  final bool micInputTooLow;
  final List<CamSource> cams;
  final String? selectedCamId;
  final bool loadingCams;

  final int? areaDisplayId;
  final Rect? areaRect;

  final Function(DisplayTargetMode) onTargetModeChanged;
  final void Function(int? id, Map<String, String> labels) onDisplayChanged;
  final VoidCallback onRefreshDisplays;
  final void Function(Map<String, String> labels) onIdentifyDisplays;
  final bool identifySupported;
  final Function(int?) onAppWindowChanged;
  final VoidCallback onRefreshAppWindows;
  final Function(String?) onAudioSourceChanged;
  final VoidCallback onRefreshAudio;
  final Function(bool) onSystemAudioEnabledChanged;
  final bool excludeMicFromSystemAudio;
  final Function(bool) onExcludeMicFromSystemAudioChanged;
  final bool micEchoCancellationEnabled;
  final Function(bool) onMicEchoCancellationEnabledChanged;
  final Function(String?) onCamSourceChanged;
  final VoidCallback onRefreshCams;
  final VoidCallback onPickArea;
  final VoidCallback onRevealArea;
  final VoidCallback onClearArea;

  // Output Tab
  final int captureFrameRate;
  final bool autoStopEnabled;
  final Duration autoStopAfter;

  final bool countdownEnabled;
  final int countdownDuration;

  final Function(int) onFrameRateChanged;
  final Function(bool) onAutoStopEnabledChanged;
  final Function(Duration) onAutoStopAfterChanged;

  final Function(bool) onCountdownEnabledChanged;
  final Function(int) onCountdownDurationChanged;

  // Capture Settings
  final bool excludeRecorderAppFromCapture;
  final Function(bool) onExcludeRecorderAppFromCaptureChanged;

  // Settings Tab
  final OverlayMode overlayMode;
  final OverlayShape overlayShape;
  final double overlaySize;
  final OverlayShadow overlayShadow;
  final OverlayBorder overlayBorder;
  final OverlayPosition overlayPosition;
  final bool overlayUseCustomPosition;
  final double overlayRoundness;

  final bool indicatorPinned;
  final bool cursorEnabled;
  final bool cursorLinkedToRecording;

  final Function(OverlayMode) onOverlayModeChanged;
  final Function(OverlayShape) onOverlayShapeChanged;
  final Function(double) onOverlaySizeChanged;
  final Function(OverlayShadow) onOverlayShadowChanged;
  final Function(OverlayBorder) onOverlayBorderChanged;
  final Function(OverlayPosition) onOverlayPositionChanged;
  final Function(double) onOverlayRoundnessChanged;
  final double overlayOpacity;
  final Function(double) onOverlayOpacityChanged;
  final bool overlayMirror;
  final Function(bool) onOverlayMirrorChanged;
  final bool overlayRecordingHighlightEnabled;
  final double overlayRecordingHighlightStrength;
  final Function(bool) onOverlayRecordingHighlightEnabledChanged;
  final Function(double) onOverlayRecordingHighlightStrengthChanged;
  final double overlayBorderWidth;
  final int overlayBorderColor;
  final Function(double) onOverlayBorderWidthChanged;
  final Function(int) onOverlayBorderColorChanged;

  final bool chromaKeyEnabled;
  final double chromaKeyStrength;
  final int chromaKeyColor;
  final Function(bool) onChromaKeyEnabledChanged;
  final Function(double) onChromaKeyStrengthChanged;
  final Function(int) onChromaKeyColorChanged;

  final Function(bool) onIndicatorPinnedChanged;
  final Function(OverlayMode) onCursorModeChanged;

  const RecordingOptionsSidebar({
    super.key,
    required this.isRecording,
    required this.selectedIndex,
    this.availableWidth = double.infinity,
    this.isCompact = false,
    // Record Tab
    required this.targetMode,
    required this.displays,
    required this.selectedDisplayId,
    required this.appWindows,
    required this.selectedAppWindowId,
    required this.loadingAppWindows,
    required this.audioSources,
    required this.selectedAudioSourceId,
    required this.loadingAudio,
    required this.systemAudioEnabled,
    this.systemAudioBleedRisk = false,
    this.micInputLevelLinear = 0.0,
    this.micInputLevelDbfs = -160.0,
    this.micInputTooLow = false,
    required this.cams,
    required this.selectedCamId,
    required this.loadingCams,
    this.areaDisplayId,
    this.areaRect,
    required this.onPickArea,
    required this.onRevealArea,
    required this.onClearArea,
    required this.onTargetModeChanged,
    required this.onDisplayChanged,
    required this.onRefreshDisplays,
    required this.onIdentifyDisplays,
    required this.identifySupported,
    required this.onAppWindowChanged,
    required this.onRefreshAppWindows,
    required this.onAudioSourceChanged,
    required this.onRefreshAudio,
    required this.onSystemAudioEnabledChanged,
    required this.excludeMicFromSystemAudio,
    required this.onExcludeMicFromSystemAudioChanged,
    required this.micEchoCancellationEnabled,
    required this.onMicEchoCancellationEnabledChanged,
    required this.onCamSourceChanged,
    required this.onRefreshCams,
    // Output Tab
    required this.captureFrameRate,
    required this.autoStopEnabled,
    required this.autoStopAfter,

    required this.onFrameRateChanged,
    required this.onAutoStopEnabledChanged,
    required this.onAutoStopAfterChanged,

    required this.countdownEnabled,
    required this.countdownDuration,
    required this.onCountdownEnabledChanged,
    required this.onCountdownDurationChanged,
    // Capture Settings
    required this.excludeRecorderAppFromCapture,
    required this.onExcludeRecorderAppFromCaptureChanged,
    // Settings Tab
    required this.overlayMode,
    required this.overlayShape,
    required this.overlaySize,
    required this.overlayShadow,
    required this.overlayBorder,
    required this.overlayPosition,
    required this.overlayUseCustomPosition,
    required this.overlayRoundness,

    required this.indicatorPinned,
    required this.cursorEnabled,
    required this.cursorLinkedToRecording,
    required this.onOverlayModeChanged,
    required this.onOverlayShapeChanged,
    required this.onOverlaySizeChanged,
    required this.onOverlayShadowChanged,
    required this.onOverlayBorderChanged,
    required this.onOverlayPositionChanged,
    required this.onOverlayRoundnessChanged,
    required this.overlayOpacity,
    required this.onOverlayOpacityChanged,
    required this.overlayMirror,
    required this.onOverlayMirrorChanged,
    required this.overlayRecordingHighlightEnabled,
    required this.overlayRecordingHighlightStrength,
    required this.onOverlayRecordingHighlightEnabledChanged,
    required this.onOverlayRecordingHighlightStrengthChanged,
    required this.overlayBorderWidth,
    required this.overlayBorderColor,
    required this.onOverlayBorderWidthChanged,
    required this.onOverlayBorderColorChanged,
    required this.chromaKeyEnabled,
    required this.chromaKeyStrength,
    required this.chromaKeyColor,
    required this.onChromaKeyEnabledChanged,
    required this.onChromaKeyStrengthChanged,
    required this.onChromaKeyColorChanged,

    required this.onIndicatorPinnedChanged,
    required this.onCursorModeChanged,
    this.showHeader = true,
    this.captureSourceGuideAnchorKey,
    this.cameraGuideAnchorKey,
    this.outputGuideAnchorKey,
  });

  final double availableWidth;
  final bool isCompact;
  final bool showHeader;
  final Key? captureSourceGuideAnchorKey;
  final Key? cameraGuideAnchorKey;
  final Key? outputGuideAnchorKey;

  @override
  Widget build(BuildContext context) {
    final metrics = context.shellMetricsOrNull;
    final compactWidthThreshold = metrics?.sidebarCompactWidthBreakpoint ?? 320;
    final useCompactSpacing =
        isCompact || availableWidth <= compactWidthThreshold;
    final horizontalPadding = useCompactSpacing
        ? metrics?.sidebarContentHorizontalPaddingCompact ?? 10.0
        : metrics?.sidebarContentHorizontalPadding ??
              AppSidebarTokens.contentHorizontalPadding;
    final topSpacer =
        metrics?.sidebarHeaderContentGap ?? AppSidebarTokens.headerContentGap;
    final bottomSpacer = metrics?.sidebarRowGap ?? AppSidebarTokens.rowGap;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showHeader)
          AppPaneHeader(
            headerKey: const Key('recording_sidebar_header'),
            title: _getHeaderTitle(context),
            isCompact: useCompactSpacing,
          ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            children: [
              SizedBox(
                key: const Key('recording_sidebar_top_spacer'),
                height: topSpacer,
              ),
              if (selectedIndex == 0) ..._buildScreenTab(context),
              if (selectedIndex == 1) ..._buildCameraTab(context),
              if (selectedIndex == 2) ..._buildOutputTab(context),
              SizedBox(
                key: const Key('recording_sidebar_bottom_spacer'),
                height: bottomSpacer,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getHeaderTitle(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (selectedIndex) {
      case 0:
        return l10n.tabScreenAudio;
      case 1:
        return l10n.tabFaceCam;
      case 2:
        return l10n.output;
      default:
        return '';
    }
  }

  List<Widget> _buildScreenTab(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return [
      RecordingSourceSection(
        isRecording: isRecording,
        guideAnchorKey: captureSourceGuideAnchorKey,
        targetMode: targetMode,
        displays: displays,
        selectedDisplayId: selectedDisplayId,
        appWindows: appWindows,
        selectedAppWindowId: selectedAppWindowId,
        areaDisplayId: areaDisplayId,
        areaRect: areaRect,
        onTargetModeChanged: onTargetModeChanged,
        onDisplayChanged: onDisplayChanged,
        onRefreshDisplays: onRefreshDisplays,
        onIdentifyDisplays: onIdentifyDisplays,
        identifySupported: identifySupported,
        onAppWindowChanged: onAppWindowChanged,
        onRefreshAppWindows: onRefreshAppWindows,
        onPickArea: onPickArea,
        onRevealArea: onRevealArea,
        onClearArea: onClearArea,
      ),
      RecordingAudioSection(
        isRecording: isRecording,
        audioSources: audioSources,
        selectedAudioSourceId: selectedAudioSourceId,
        loadingAudio: loadingAudio,
        systemAudioEnabled: systemAudioEnabled,
        systemAudioBleedRisk: systemAudioBleedRisk,
        excludeMicFromSystemAudio: excludeMicFromSystemAudio,
        micEchoCancellationEnabled: micEchoCancellationEnabled,
        micInputLevelLinear: micInputLevelLinear,
        micInputLevelDbfs: micInputLevelDbfs,
        micInputTooLow: micInputTooLow,
        onAudioSourceChanged: onAudioSourceChanged,
        onRefreshAudio: onRefreshAudio,
        onSystemAudioEnabledChanged: onSystemAudioEnabledChanged,
        onExcludeMicFromSystemAudioChanged: onExcludeMicFromSystemAudioChanged,
        onMicEchoCancellationEnabledChanged:
            onMicEchoCancellationEnabledChanged,
      ),
      // Windows: the live cursor-highlight overlay is built (W11, #647),
      // but its control stays hidden until the halo is checked on screen
      // and in a recording. Remove the gate to unhide it.
      // Post-processing cursor rendering is separate and real.
      if (!isWindows())
        AppSettingsGroup(
          title: l10n.pointer,
          showHeader: false,
          children: [
            AppFormRow(
              label: l10n.cursorHighlightVisibility,
              infoTooltip:
                  cursorEnabled && cursorLinkedToRecording && !isRecording
                  ? l10n.cursorHint
                  : null,
              control: _buildSegmentedControl(
                mode: cursorEnabled
                    ? (cursorLinkedToRecording
                          ? OverlayMode.whileRecording
                          : OverlayMode.alwaysOn)
                    : OverlayMode.off,
                onChanged: onCursorModeChanged,
              ),
            ),
          ],
        ),
    ];
  }

  List<Widget> _buildCameraTab(BuildContext context) {
    final hasSelectedCam =
        selectedCamId != null && cams.any((cam) => cam.id == selectedCamId);

    return [
      RecordingCameraSection(
        isRecording: isRecording,
        guideAnchorKey: cameraGuideAnchorKey,
        cams: cams,
        selectedCamId: selectedCamId,
        loadingCams: loadingCams,
        onRefreshCams: onRefreshCams,
        onCamSourceChanged: onCamSourceChanged,
      ),
      if (hasSelectedCam) ...[
        RecordingOverlaySection(
          isRecording: isRecording,
          overlayMode: overlayMode,
          overlayShape: overlayShape,
          overlaySize: overlaySize,
          overlayShadow: overlayShadow,
          overlayBorder: overlayBorder,
          overlayPosition: overlayPosition,
          overlayUseCustomPosition: overlayUseCustomPosition,
          overlayRoundness: overlayRoundness,
          overlayOpacity: overlayOpacity,
          overlayMirror: overlayMirror,
          overlayRecordingHighlightEnabled: overlayRecordingHighlightEnabled,
          overlayRecordingHighlightStrength: overlayRecordingHighlightStrength,
          overlayBorderWidth: overlayBorderWidth,
          overlayBorderColor: overlayBorderColor,
          chromaKeyEnabled: chromaKeyEnabled,
          chromaKeyStrength: chromaKeyStrength,
          chromaKeyColor: chromaKeyColor,
          onOverlayModeChanged: onOverlayModeChanged,
          onOverlayShapeChanged: onOverlayShapeChanged,
          onOverlaySizeChanged: onOverlaySizeChanged,
          onOverlayShadowChanged: onOverlayShadowChanged,
          onOverlayBorderChanged: onOverlayBorderChanged,
          onOverlayPositionChanged: onOverlayPositionChanged,
          onOverlayRoundnessChanged: onOverlayRoundnessChanged,
          onOverlayOpacityChanged: onOverlayOpacityChanged,
          onOverlayMirrorChanged: onOverlayMirrorChanged,
          onOverlayRecordingHighlightEnabledChanged:
              onOverlayRecordingHighlightEnabledChanged,
          onOverlayRecordingHighlightStrengthChanged:
              onOverlayRecordingHighlightStrengthChanged,
          onOverlayBorderWidthChanged: onOverlayBorderWidthChanged,
          onOverlayBorderColorChanged: onOverlayBorderColorChanged,
          onChromaKeyEnabledChanged: onChromaKeyEnabledChanged,
          onChromaKeyStrengthChanged: onChromaKeyStrengthChanged,
          onChromaKeyColorChanged: onChromaKeyColorChanged,
        ),
      ],
    ];
  }

  List<Widget> _buildOutputTab(BuildContext context) {
    return [
      RecordingOutputSection(
        isRecording: isRecording,
        startAndStopGuideAnchorKey: outputGuideAnchorKey,
        captureFrameRate: captureFrameRate,
        autoStopEnabled: autoStopEnabled,
        autoStopAfter: autoStopAfter,
        countdownEnabled: countdownEnabled,
        countdownDuration: countdownDuration,
        onFrameRateChanged: onFrameRateChanged,
        onAutoStopEnabledChanged: onAutoStopEnabledChanged,
        onAutoStopAfterChanged: onAutoStopAfterChanged,
        onCountdownEnabledChanged: onCountdownEnabledChanged,
        onCountdownDurationChanged: onCountdownDurationChanged,
      ),
      // Phase 10.3 (Windows): setExcludeRecorderApp is a native no-op (and
      // the obvious implementation inherits the hybrid-GPU WDA trap), so the
      // toggle is hidden rather than silently ignored.
      if (targetMode != DisplayTargetMode.singleAppWindow && !isWindows())
        RecordingCaptureSettingsSection(
          isRecording: isRecording,
          excludeRecorderAppFromCapture: excludeRecorderAppFromCapture,
          onExcludeRecorderAppFromCaptureChanged:
              onExcludeRecorderAppFromCaptureChanged,
        ),
    ];
  }

  Widget _buildSegmentedControl({
    required OverlayMode mode,
    required ValueChanged<OverlayMode> onChanged,
  }) {
    return Builder(
      builder: (context) {
        final metrics = context.shellMetricsOrNull;
        return ConstrainedBox(
          constraints: BoxConstraints(
            minWidth:
                metrics?.sidebarControlMinWidth ??
                AppSidebarTokens.controlMinWidth,
            maxWidth:
                metrics?.sidebarControlMaxWidth ??
                AppSidebarTokens.controlMaxWidth,
          ),
          child: OverlaySegmented(mode: mode, onChanged: onChanged),
        );
      },
    );
  }
}
