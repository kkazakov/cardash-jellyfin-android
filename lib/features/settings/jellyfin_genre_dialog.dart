import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/layout_scale.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/cockpit_button.dart';
import '../../core/widgets/overlay_sheet.dart';
import '../../core/widgets/pressable.dart';
import '../../data/models/jellyfin_library.dart';
import '../../data/models/jellyfin_models.dart';
import '../../data/services/jellyfin_library_service.dart';
import 'settings_widgets.dart';

Future<List<JellyfinGenreSelection>?> showJellyfinGenreDialog(
  BuildContext context, {
  required JellyfinLibraryService library,
  required List<JellyfinGenreSelection> selected,
}) {
  return showHorizonOverlay<List<JellyfinGenreSelection>>(
    context,
    (_) => JellyfinGenreDialog(library: library, selected: selected),
  );
}

/// Full-screen two-column genre family picker for the Random row. At most five
/// families; the server genre list is fetched each time so new tags appear
/// after a library scan.
class JellyfinGenreDialog extends StatefulWidget {
  const JellyfinGenreDialog({
    super.key,
    required this.library,
    required this.selected,
  });

  final JellyfinLibraryService library;
  final List<JellyfinGenreSelection> selected;

  @override
  State<JellyfinGenreDialog> createState() => _JellyfinGenreDialogState();
}

class _JellyfinGenreDialogState extends State<JellyfinGenreDialog> {
  static const _maxSelections = 5;

  final TextEditingController _search = TextEditingController();
  List<JellyfinGenreFamily>? _families;
  final Set<String> _selectedIds = {};
  bool _loading = true;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selectedIds.addAll(widget.selected.map((selection) => selection.id));
    unawaited(_load());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final families = await widget.library.genreFamilies(force: true);
      if (!mounted) return;
      final ids = families.map((family) => family.id).toSet();
      setState(() {
        _families = families;
        _selectedIds.removeWhere((id) => !ids.contains(id));
        _loading = false;
      });
    } on JellyfinException catch (exception) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = exception.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load the music library.';
      });
    }
  }

  void _toggle(JellyfinGenreFamily family) {
    final selected = _selectedIds.contains(family.id);
    if (!selected && _selectedIds.length >= _maxSelections) return;
    setState(() {
      if (selected) {
        _selectedIds.remove(family.id);
      } else {
        _selectedIds.add(family.id);
      }
    });
  }

  void _save() {
    final families = _families;
    if (families == null) return;
    final selections = families
        .where((family) => _selectedIds.contains(family.id))
        .map(
          (family) =>
              JellyfinGenreSelection(id: family.id, label: family.label),
        )
        .toList(growable: false);
    Navigator.of(context).pop(selections);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(l.dp(34)),
        border: Border.all(color: colors.borderStrong, width: l.dp(2.5)),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.4),
            blurRadius: l.dp(30),
            offset: Offset(0, l.dp(12)),
          ),
        ],
      ),
      padding: EdgeInsets.all(l.dp(26)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Random genres',
                      style: settingsTitleStyle(context, 42),
                    ),
                    SizedBox(height: l.dp(4)),
                    Text(
                      'Choose up to five genre families',
                      style: settingsMutedStyle(context, 21),
                    ),
                  ],
                ),
              ),
              SizedBox(width: l.dp(16)),
              Container(
                height: l.dp(54),
                padding: EdgeInsets.symmetric(horizontal: l.dp(18)),
                decoration: BoxDecoration(
                  color: _selectedIds.length >= _maxSelections
                      ? colors.accentSoft
                      : colors.surfaceLayer,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: _selectedIds.length >= _maxSelections
                        ? colors.accent
                        : colors.borderStrong,
                    width: l.dp(2),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${_selectedIds.length} / $_maxSelections',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: l.sp(24),
                    fontWeight: FontWeight.w800,
                    fontVariations: const [FontVariation('wght', 800)],
                    color: _selectedIds.length >= _maxSelections
                        ? colors.accent
                        : colors.inkMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: l.dp(14)),
          Expanded(child: _buildContent(context)),
          SizedBox(height: l.dp(14)),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CockpitButton(
                label: 'Cancel',
                variant: CockpitButtonVariant.raised,
                height: l.dp(64),
                fontSize: l.sp(24),
                padding: EdgeInsets.symmetric(horizontal: l.dp(28)),
                onTap: () => Navigator.of(context).pop(),
              ),
              SizedBox(width: l.dp(12)),
              CockpitButton(
                label: 'Save',
                height: l.dp(64),
                fontSize: l.sp(24),
                padding: EdgeInsets.symmetric(horizontal: l.dp(32)),
                enabled: !_loading && _error == null,
                onTap: _save,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = _error;
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              error,
              textAlign: TextAlign.center,
              style: settingsMutedStyle(context, 22),
            ),
            SizedBox(height: l.dp(12)),
            CockpitButton(
              label: 'Retry',
              variant: CockpitButtonVariant.raised,
              height: l.dp(64),
              fontSize: l.sp(24),
              onTap: _load,
            ),
          ],
        ),
      );
    }

    final families = _families ?? const <JellyfinGenreFamily>[];
    if (families.isEmpty) {
      return Center(
        child: Text(
          'No genres found in the music library.',
          style: settingsMutedStyle(context, 22),
        ),
      );
    }

    final query = _query.trim().toLowerCase();
    final visible = query.isEmpty
        ? families
        : families
              .where(
                (family) =>
                    family.label.toLowerCase().contains(query) ||
                    family.rawGenres.any(
                      (raw) => raw.toLowerCase().contains(query),
                    ),
              )
              .toList(growable: false);
    final atLimit = _selectedIds.length >= _maxSelections;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: l.dp(70),
          child: TextField(
            controller: _search,
            onChanged: (value) => setState(() => _query = value),
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: l.sp(23),
              fontWeight: FontWeight.w600,
              fontVariations: const [FontVariation('wght', 600)],
              color: colors.ink,
            ),
            decoration: InputDecoration(
              hintText: 'Search genres',
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: l.dp(20),
                vertical: l.dp(14),
              ),
              prefixIcon: Padding(
                padding: EdgeInsets.only(left: l.dp(6)),
                child: AppIcon(
                  'assets/icons/search.svg',
                  size: l.dp(26),
                  color: colors.inkMuted,
                ),
              ),
              prefixIconConstraints: BoxConstraints(
                minWidth: l.dp(48),
                minHeight: l.dp(48),
              ),
            ),
          ),
        ),
        if (atLimit) ...[
          SizedBox(height: l.dp(8)),
          Text(
            'Deselect one to choose another.',
            style: settingsMutedStyle(context, 20),
          ),
        ],
        SizedBox(height: l.dp(12)),
        Expanded(
          child: visible.isEmpty
              ? Center(
                  child: Text(
                    'No genres match that search.',
                    style: settingsMutedStyle(context, 22),
                  ),
                )
              : GridView.builder(
                  padding: EdgeInsets.zero,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: l.dp(14),
                    mainAxisSpacing: l.dp(14),
                    mainAxisExtent: l.dp(96),
                  ),
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final family = visible[index];
                    final selected = _selectedIds.contains(family.id);
                    final enabled = selected || !atLimit;
                    return _GenreFamilyCard(
                      key: ValueKey('genre-card-${family.id}'),
                      family: family,
                      selected: selected,
                      enabled: enabled,
                      onTap: enabled ? () => _toggle(family) : null,
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _GenreFamilyCard extends StatelessWidget {
  const _GenreFamilyCard({
    super.key,
    required this.family,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final JellyfinGenreFamily family;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l = context.layout;
    final count = family.rawCount;
    return Opacity(
      opacity: enabled ? 1 : 0.42,
      child: Pressable(
        onTap: onTap,
        semanticLabel: '${family.label}, $count genres',
        pressedScale: 0.97,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(horizontal: l.dp(20)),
          decoration: BoxDecoration(
            color: selected ? colors.accentSoft : colors.surfaceStrong,
            borderRadius: BorderRadius.circular(l.dp(22)),
            border: Border.all(
              color: selected ? colors.accent : colors.borderStrong,
              width: l.dp(selected ? 2.5 : 2),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      family.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: l.sp(27),
                        fontWeight: FontWeight.w800,
                        fontVariations: const [FontVariation('wght', 800)],
                        height: 1.1,
                        color: colors.ink,
                      ),
                    ),
                    SizedBox(height: l.dp(2)),
                    Text(
                      '$count ${count == 1 ? 'genre' : 'genres'}',
                      style: settingsMutedStyle(context, 19),
                    ),
                  ],
                ),
              ),
              SizedBox(width: l.dp(10)),
              Container(
                width: l.dp(40),
                height: l.dp(40),
                decoration: BoxDecoration(
                  color: selected ? colors.accent : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? colors.accent : colors.borderStrong,
                    width: l.dp(2.5),
                  ),
                ),
                alignment: Alignment.center,
                child: selected
                    ? AppIcon(
                        'assets/icons/check.svg',
                        size: l.dp(22),
                        color: colors.accentInk,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
