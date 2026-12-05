// ignore_for_file: use_build_context_synchronously, empty_catches

import 'package:flutter/material.dart';
import 'package:wmimo/app/modules/profile_manager.dart';
import 'package:wmimo/i18n/strings.g.dart';
import 'package:wmimo/screens/dialog_utils.dart';
import 'package:wmimo/screens/theme_define.dart';
import 'package:wmimo/screens/widgets/framework.dart';
import 'package:wmimo/screens/widgets/text_field.dart';
import 'package:wmimo/screens/widgets/wmimo_app_bar.dart';

class AddMergedProfileScreen extends LasyRenderingStatefulWidget {
  static RouteSettings routSettings() {
    return const RouteSettings(name: "AddMergedProfileScreen");
  }

  final ProfileSetting? editingProfile;
  const AddMergedProfileScreen({super.key, this.editingProfile});

  @override
  State<AddMergedProfileScreen> createState() =>
      _AddMergedProfileScreenState();
}

class _AddMergedProfileScreenState
    extends LasyRenderingState<AddMergedProfileScreen> {
  final _remarkController = TextEditingController();
  final List<String> _selectedIds = [];
  String _ruleSourceId = "";
  bool _saving = false;

  late List<ProfileSetting> _candidateProfiles;

  @override
  void initState() {
    super.initState();
    final editing = widget.editingProfile;
    _candidateProfiles = ProfileManager.getProfiles()
        .where((p) => !p.isMerged() && p.id != editing?.id)
        .toList();

    if (editing != null) {
      _remarkController.text = editing.remark;
      final candidateIds = _candidateProfiles.map((e) => e.id).toSet();
      for (final id in editing.mergedSourceIds) {
        if (candidateIds.contains(id) && !_selectedIds.contains(id)) {
          _selectedIds.add(id);
        }
      }
      if (_selectedIds.contains(editing.mergedRuleSourceId)) {
        _ruleSourceId = editing.mergedRuleSourceId;
      }
    }
  }

  @override
  void dispose() {
    _remarkController.dispose();
    super.dispose();
  }

  void _toggleSource(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_ruleSourceId == id) {
          _ruleSourceId = "";
        }
      } else {
        _selectedIds.add(id);
      }
    });
  }

  Future<void> _onSave() async {
    final tcontext = Translations.of(context);
    if (_selectedIds.length < 2) {
      await DialogUtils.showAlertDialog(
        context,
        tcontext.meta.mergeMinTwoError,
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final remark = _remarkController.text.trim();
      final editing = widget.editingProfile;
      if (editing != null) {
        final err = await ProfileManager.updateMergedProfile(
          id: editing.id,
          remark: remark,
          sourceIds: List<String>.from(_selectedIds),
          ruleSourceId: _ruleSourceId,
        );
        if (!mounted) return;
        if (err != null) {
          await DialogUtils.showAlertDialog(
            context,
            err.message,
            showCopy: true,
            withVersion: true,
          );
          return;
        }
      } else {
        final res = await ProfileManager.addMergedProfile(
          remark: remark,
          sourceIds: List<String>.from(_selectedIds),
          ruleSourceId: _ruleSourceId,
        );
        if (!mounted) return;
        if (res.error != null) {
          await DialogUtils.showAlertDialog(
            context,
            res.error!.message,
            showCopy: true,
            withVersion: true,
          );
          return;
        }
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tcontext = Translations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final selectedCandidates = _candidateProfiles
        .where((p) => _selectedIds.contains(p.id))
        .toList();

    return Scaffold(
      appBar: WmimoAppBar(
        title: tcontext.meta.mergeProfiles,
        actions: [
          if (_saving)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            IconButton(
              tooltip: tcontext.meta.save,
              icon: const Icon(Icons.check_rounded, size: 22),
              onPressed: _onSave,
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Description banner
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: ThemeDefine.kColorBlue.withValues(
                          alpha: isDark ? 0.14 : 0.08,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: ThemeDefine.kColorBlue.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.layers_rounded,
                            color: ThemeDefine.kColorBlue,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              tcontext.meta.mergeProfilesDesc,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Remark Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                        child: TextFieldEx(
                          controller: _remarkController,
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            labelText: tcontext.meta.remark,
                            hintText: tcontext.meta.required,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Source Profiles Card
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 6),
                      child: Row(
                        children: [
                          Text(
                            tcontext.meta.mergeSelectSources,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.8),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: (_selectedIds.length >= 2
                                      ? ThemeDefine.kColorGreenBright
                                      : Colors.orange)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              "${_selectedIds.length} / ${_candidateProfiles.length}",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: _selectedIds.length >= 2
                                    ? ThemeDefine.kColorGreenBright
                                    : Colors.orange,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Card(
                      child: _candidateProfiles.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(20),
                              child: Center(
                                child: Text(
                                  tcontext.meta.mergeMinTwoError,
                                  style: TextStyle(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.6),
                                  ),
                                ),
                              ),
                            )
                          : Column(
                              children: [
                                for (var i = 0;
                                    i < _candidateProfiles.length;
                                    i++) ...[
                                  if (i > 0)
                                    Divider(
                                      height: 1,
                                      color: theme.dividerColor
                                          .withValues(alpha: 0.35),
                                    ),
                                  CheckboxListTile(
                                    value: _selectedIds.contains(
                                      _candidateProfiles[i].id,
                                    ),
                                    onChanged: (_) => _toggleSource(
                                      _candidateProfiles[i].id,
                                    ),
                                    activeColor: ThemeDefine.kColorBlue,
                                    title: Text(
                                      _candidateProfiles[i].getShowName(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _candidateProfiles[i]
                                                    .isRemote()
                                                ? ThemeDefine.kColorBlue
                                                    .withValues(alpha: 0.12)
                                                : Colors.purple
                                                    .withValues(alpha: 0.12),
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            _candidateProfiles[i].isRemote()
                                                ? tcontext
                                                    .meta
                                                    .remoteSubscription
                                                : tcontext.meta.localProfile,
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              color: _candidateProfiles[i]
                                                      .isRemote()
                                                  ? ThemeDefine.kColorBlue
                                                  : Colors.purple,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    controlAffinity:
                                        ListTileControlAffinity.leading,
                                  ),
                                ],
                              ],
                            ),
                    ),
                    const SizedBox(height: 14),

                    // Routing Rules Source Selector
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 6),
                      child: Text(
                        tcontext.meta.mergeRuleSource,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                    Card(
                      child: Column(
                        children: [
                          RadioListTile<String>(
                            value: "",
                            groupValue: _ruleSourceId,
                            activeColor: ThemeDefine.kColorBlue,
                            onChanged: (val) {
                              setState(() {
                                _ruleSourceId = val ?? "";
                              });
                            },
                            title: Text(
                              tcontext.meta.mergeRuleDefault,
                              style: const TextStyle(fontSize: 13.5),
                            ),
                          ),
                          for (final src in selectedCandidates) ...[
                            Divider(
                              height: 1,
                              color:
                                  theme.dividerColor.withValues(alpha: 0.35),
                            ),
                            RadioListTile<String>(
                              value: src.id,
                              groupValue: _ruleSourceId,
                              activeColor: ThemeDefine.kColorBlue,
                              onChanged: (val) {
                                setState(() {
                                  _ruleSourceId = val ?? "";
                                });
                              },
                              title: Text(
                                src.getShowName(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13.5),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Save Button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: (_saving || _selectedIds.length < 2)
                      ? null
                      : _onSave,
                  icon: _saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.layers_rounded, size: 18),
                  label: Text(
                    tcontext.meta.save,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
