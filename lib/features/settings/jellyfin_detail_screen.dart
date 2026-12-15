import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/widgets/cockpit_button.dart';
import '../../core/widgets/cockpit_panel.dart';
import '../../core/widgets/cockpit_switch.dart';
import '../../core/widgets/subpage_shell.dart';
import 'jellyfin_controller.dart';
import 'settings_widgets.dart';

/// Jellyfin server detail: connection summary on the left, pairing and
/// connection state on the right. Quick Connect remains the only sign-in path.
class JellyfinDetailScreen extends StatefulWidget {
  const JellyfinDetailScreen({super.key});

  @override
  State<JellyfinDetailScreen> createState() => _JellyfinDetailScreenState();
}

class _JellyfinDetailScreenState extends State<JellyfinDetailScreen>
    with WidgetsBindingObserver {
  late final TextEditingController _url;
  final FocusNode _urlFocus = FocusNode();
  bool? _wasConfigured;

  @override
  void initState() {
    super.initState();
    final jellyfin = context.read<JellyfinController>();
    _url = TextEditingController(text: jellyfin.serverUrl);
    _wasConfigured = jellyfin.configured;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _url.dispose();
    _urlFocus.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    context.read<JellyfinController>().onAppResumed();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final theme = Theme.of(context);
    final jellyfin = context.watch<JellyfinController>();

    if (!_urlFocus.hasFocus && _url.text != jellyfin.serverUrl) {
      _url.value = TextEditingValue(
        text: jellyfin.serverUrl,
        selection: TextSelection.collapsed(offset: jellyfin.serverUrl.length),
      );
    }

    final configured = jellyfin.configured;
    if (_wasConfigured == false && configured) {
      _wasConfigured = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).popUntil((route) => route.isFirst);
      });
    } else if (configured) {
      _wasConfigured = true;
    } else {
      _wasConfigured = false;
    }

    final statusColor = _statusColor(jellyfin, colors);
    final statusLabel = _statusLabel(jellyfin);

    return SubpageShell(
      title: 'Jellyfin',
      subtitle: 'Music server & pairing',
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 500,
            child: CockpitPanel(
              padding: EdgeInsets.all(l.dp(22)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      SettingsIconChip(
                        iconAsset: 'assets/icons/headphones.svg',
                        size: l.dp(64),
                        iconSize: l.dp(34),
                      ),
                      SizedBox(width: l.dp(16)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Jellyfin server',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: settingsTitleStyle(context, 28),
                            ),
                            SizedBox(height: l.dp(3)),
                            Row(
                              children: [
                                Container(
                                  width: l.dp(9),
                                  height: l.dp(9),
                                  decoration: BoxDecoration(
                                    color: statusColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                SizedBox(width: l.dp(7)),
                                Expanded(
                                  child: Text(
                                    statusLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: settingsMutedStyle(
                                      context,
                                      19,
                                      color: statusColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: l.dp(16)),
                  const SettingsDivider(),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: l.dp(14)),
                          _ServerInfoRow(
                            label: 'Signed in as',
                            value: jellyfin.userName?.trim().isNotEmpty == true
                                ? jellyfin.userName!.trim()
                                : '—',
                          ),
                          _ServerInfoRow(
                            label: 'Server',
                            value: jellyfin.serverUrl.trim().isEmpty
                                ? 'Not set'
                                : jellyfin.serverUrl.trim(),
                          ),
                          SizedBox(height: l.dp(6)),
                          SettingsDivider(),
                          SizedBox(height: l.dp(14)),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Jellyfin',
                                      style: settingsTitleStyle(context, 24),
                                    ),
                                    SizedBox(height: l.dp(3)),
                                    Text(
                                      jellyfin.enabled
                                          ? 'Library and playback enabled'
                                          : 'Off — no network requests',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: settingsMutedStyle(context, 16),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: l.dp(12)),
                              CockpitSwitch(
                                value: jellyfin.enabled,
                                semanticsLabel: jellyfin.enabled
                                    ? 'Turn off Jellyfin'
                                    : 'Turn on Jellyfin',
                                onChanged: (value) {
                                  unawaited(jellyfin.setEnabled(value));
                                },
                              ),
                            ],
                          ),
                          if (jellyfin.error != null &&
                              !jellyfin.needsRepair) ...[
                            SizedBox(height: l.dp(10)),
                            Text(
                              jellyfin.error!,
                              style: settingsMutedStyle(
                                context,
                                17,
                                color: colors.danger,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (jellyfin.connected) ...[
                    SizedBox(height: l.dp(14)),
                    CockpitButton(
                      label: 'Remove pairing',
                      variant: CockpitButtonVariant.danger,
                      expand: true,
                      height: l.dp(60),
                      fontSize: l.sp(21),
                      onTap: () {
                        unawaited(jellyfin.removePairing());
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(width: l.dp(16)),
          Expanded(
            flex: 540,
            child: CockpitPanel(
              padding: EdgeInsets.all(l.dp(22)),
              child: SingleChildScrollView(
                child: _buildConnectionPanel(context, theme, jellyfin, colors),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionPanel(
    BuildContext context,
    ThemeData theme,
    JellyfinController jellyfin,
    AppColors colors,
  ) {
    final l = context.layout;
    final busy = jellyfin.busy;

    Widget titleBlock(String title, String subtitle) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: settingsTitleStyle(context, 28)),
          SizedBox(height: l.dp(4)),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: settingsMutedStyle(context, 18),
          ),
        ],
      );
    }

    if (jellyfin.needsRepair) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          titleBlock(
            'Pair again',
            'The saved Jellyfin pairing is no longer valid.',
          ),
          SizedBox(height: l.dp(16)),
          if (jellyfin.error != null)
            Container(
              padding: EdgeInsets.all(l.dp(14)),
              decoration: BoxDecoration(
                color: colors.dangerSoft,
                borderRadius: BorderRadius.circular(l.dp(16)),
                border: Border.all(
                  color: colors.danger.withValues(alpha: 0.35),
                  width: l.dp(1.25),
                ),
              ),
              child: Text(
                jellyfin.error!,
                style: settingsMutedStyle(context, 18, color: colors.danger),
              ),
            ),
          SizedBox(height: l.dp(16)),
          CockpitButton(
            label: 'Pair again',
            iconAsset: 'assets/icons/headphones.svg',
            expand: true,
            height: l.dp(60),
            fontSize: l.sp(21),
            onTap: () => unawaited(jellyfin.pairAgain()),
          ),
        ],
      );
    }

    if (jellyfin.pairing) {
      final code = jellyfin.quickConnectCode ?? '';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          titleBlock(
            'Quick Connect',
            'Open Jellyfin, choose Quick Connect and approve this device.',
          ),
          SizedBox(height: l.dp(16)),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: l.dp(20),
              vertical: l.dp(16),
            ),
            decoration: BoxDecoration(
              color: colors.accentSoft,
              borderRadius: BorderRadius.circular(l.dp(18)),
              border: Border.all(
                color: colors.accent.withValues(alpha: 0.35),
                width: l.dp(1.25),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quick Connect code',
                  style: settingsMutedStyle(context, 16),
                ),
                SizedBox(height: l.dp(6)),
                SelectableText(
                  code,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(48),
                    fontWeight: FontWeight.w800,
                    fontVariations: const [FontVariation('wght', 800)],
                    height: 1.05,
                    letterSpacing: l.sp(8),
                    color: colors.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: l.dp(12)),
          Row(
            children: [
              SizedBox(
                width: l.dp(22),
                height: l.dp(22),
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: colors.accent,
                ),
              ),
              SizedBox(width: l.dp(10)),
              Expanded(
                child: Text(
                  jellyfin.error ?? 'Waiting for approval in Jellyfin…',
                  style: settingsMutedStyle(
                    context,
                    18,
                    color: jellyfin.error != null
                        ? colors.danger
                        : colors.inkMuted,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: l.dp(18)),
          CockpitButton(
            label: 'Cancel',
            variant: CockpitButtonVariant.raised,
            expand: true,
            height: l.dp(60),
            fontSize: l.sp(21),
            onTap: jellyfin.cancelPairing,
          ),
        ],
      );
    }

    if (!jellyfin.enabled) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          titleBlock(
            'Jellyfin is off',
            'Turn Jellyfin on to connect your server and stream the music library.',
          ),
          SizedBox(height: l.dp(18)),
          CockpitButton(
            label: 'Turn on Jellyfin',
            iconAsset: 'assets/icons/headphones.svg',
            expand: true,
            height: l.dp(60),
            fontSize: l.sp(21),
            onTap: () => unawaited(jellyfin.setEnabled(true)),
          ),
        ],
      );
    }

    if (jellyfin.connected) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          titleBlock(
            jellyfin.serverName?.trim().isNotEmpty == true
                ? jellyfin.serverName!.trim()
                : 'Connected',
            'CarDash Jellyfin reuses this pairing and checks the server every minute.',
          ),
          SizedBox(height: l.dp(16)),
          Row(
            children: [
              Container(
                width: l.dp(14),
                height: l.dp(14),
                decoration: BoxDecoration(
                  color: colors.accent,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: l.dp(10)),
              Expanded(
                child: Text(
                  'Connected · ${jellyfin.userName ?? 'Signed in'}',
                  style: settingsMutedStyle(context, 18, color: colors.accent),
                ),
              ),
            ],
          ),
          SizedBox(height: l.dp(18)),
          CockpitButton(
            label: busy ? 'Checking…' : 'Check now',
            iconAsset: 'assets/icons/refresh-cw.svg',
            variant: CockpitButtonVariant.raised,
            expand: true,
            height: l.dp(60),
            fontSize: l.sp(21),
            enabled: !busy,
            onTap: () => unawaited(jellyfin.checkNow()),
          ),
          if (jellyfin.error != null) ...[
            SizedBox(height: l.dp(12)),
            Text(
              jellyfin.error!,
              style: settingsMutedStyle(context, 17, color: colors.danger),
            ),
          ],
        ],
      );
    }

    final offline = jellyfin.status == JellyfinStatus.offline;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        titleBlock(
          'Connect server',
          offline
              ? 'Jellyfin is paused until the connection returns. It will retry automatically.'
              : 'Enter the address of your Jellyfin server to pair it with CarDash Jellyfin.',
        ),
        SizedBox(height: l.dp(16)),
        TextField(
          controller: _url,
          focusNode: _urlFocus,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.go,
          autocorrect: false,
          enabled: !busy,
          style: theme.textTheme.bodyLarge,
          onSubmitted: (value) {
            _urlFocus.unfocus();
            unawaited(jellyfin.connect(value));
          },
          decoration: const InputDecoration(
            labelText: 'Server URL',
            hintText: 'https://jellyfin.example.com',
            isDense: true,
          ),
        ),
        SizedBox(height: l.dp(12)),
        CockpitButton(
          label: busy ? 'Connecting…' : 'Connect',
          iconAsset: 'assets/icons/globe.svg',
          expand: true,
          height: l.dp(60),
          fontSize: l.sp(21),
          enabled: !busy,
          onTap: () {
            _urlFocus.unfocus();
            unawaited(jellyfin.connect(_url.text));
          },
        ),
        if (jellyfin.error != null) ...[
          SizedBox(height: l.dp(12)),
          Text(
            jellyfin.error!,
            style: settingsMutedStyle(context, 17, color: colors.danger),
          ),
        ],
        if (offline) ...[
          SizedBox(height: l.dp(12)),
          CockpitButton(
            label: 'Retry now',
            variant: CockpitButtonVariant.raised,
            expand: true,
            height: l.dp(56),
            fontSize: l.sp(20),
            onTap: () => unawaited(jellyfin.checkNow()),
          ),
        ],
        if (busy) ...[
          SizedBox(height: l.dp(12)),
          Row(
            children: [
              SizedBox(
                width: l.dp(22),
                height: l.dp(22),
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: colors.accent,
                ),
              ),
              SizedBox(width: l.dp(10)),
              Text(
                'Checking the server…',
                style: settingsMutedStyle(context, 16),
              ),
            ],
          ),
        ] else ...[
          SizedBox(height: l.dp(14)),
          Text(
            jellyfin.hasSession
                ? 'CarDash Jellyfin reuses the saved pairing. Connect to check it, or enter a different server URL.'
                : 'Press Connect to pair this server with a Quick Connect code.',
            style: settingsMutedStyle(context, 16),
          ),
        ],
      ],
    );
  }

  String _statusLabel(JellyfinController jellyfin) {
    if (jellyfin.connected) {
      final name = jellyfin.serverName?.trim();
      return name == null || name.isEmpty ? 'Connected' : 'Connected · $name';
    }
    if (jellyfin.needsRepair) return 'Pairing needed';
    if (jellyfin.status == JellyfinStatus.offline) {
      return 'No connection — retrying';
    }
    if (jellyfin.pairing) return 'Waiting for approval';
    if (jellyfin.busy || jellyfin.status == JellyfinStatus.connecting) {
      return 'Connecting…';
    }
    if (!jellyfin.enabled) return 'Off';
    return 'Not connected';
  }

  Color _statusColor(JellyfinController jellyfin, AppColors colors) {
    if (jellyfin.connected) return colors.accent;
    if (jellyfin.error != null ||
        jellyfin.status == JellyfinStatus.error ||
        jellyfin.needsRepair) {
      return colors.danger;
    }
    if (jellyfin.status == JellyfinStatus.offline) return colors.warning;
    return colors.inkMuted;
  }
}

class _ServerInfoRow extends StatelessWidget {
  const _ServerInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: l.dp(10)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: settingsMutedStyle(context, 18)),
          SizedBox(width: l.dp(14)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: l.sp(20),
                fontWeight: FontWeight.w700,
                fontVariations: const [FontVariation('wght', 700)],
                height: 1.15,
                color: colors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
