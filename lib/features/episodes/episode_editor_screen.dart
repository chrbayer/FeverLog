import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/analysis.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../common/date_time_buttons.dart';
import '../common/save_bar.dart';
import '../common/undo_snack_bar.dart';
import '../profiles/profile_header.dart';
import 'episode_period.dart';

/// Creates an episode for [profile], or edits [episode]. [existing] are all
/// of the profile's episodes: they must not overlap.
class EpisodeEditorScreen extends ConsumerStatefulWidget {
  final Profile profile;
  final Episode? episode;
  final List<Episode> existing;

  const EpisodeEditorScreen({
    super.key,
    required this.profile,
    required this.existing,
    this.episode,
  });

  @override
  ConsumerState<EpisodeEditorScreen> createState() =>
      _EpisodeEditorScreenState();
}

class _EpisodeEditorScreenState extends ConsumerState<EpisodeEditorScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.episode?.name);
  late DateTime _start = widget.episode?.startedAt ?? DateTime.now();
  late bool _running = widget.episode?.endedAtMs == null;
  late DateTime _end = widget.episode?.endedAt ?? DateTime.now();
  String? _startError;
  String? _endError;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool _validateTimes() {
    final l10n = context.l10n;
    final now = DateTime.now();
    // A running episode covers everything to come, too.
    final open = DateTime(9999);
    final period = Period(_start, _running ? open : _end);
    Episode? other;
    for (final e in widget.existing) {
      if (e.id != widget.episode?.id &&
          Period(e.startedAt, e.endedAt ?? open).overlaps(period)) {
        other = e;
      }
    }
    setState(() {
      _startError = _start.isAfter(now)
          ? l10n.timeInFuture
          : other == null
              ? null
              : l10n.episodeOverlaps(other.name);
      _endError = _running
          ? null
          : _end.isAfter(now)
              ? l10n.timeInFuture
              : !_end.isAfter(_start)
                  ? l10n.episodeEndBeforeStart
                  : null;
    });
    return _startError == null && _endError == null;
  }

  Future<void> _save() async {
    if (_busy) return;
    final timesValid = _validateTimes();
    if (!_form.currentState!.validate() || !timesValid) return;
    setState(() => _busy = true);
    final repository = ref.read(episodeRepositoryProvider);
    final navigator = Navigator.of(context);
    final name = _name.text.trim();
    final endedAtMs = _running ? null : _end.millisecondsSinceEpoch;
    if (widget.episode case final episode?) {
      await repository.update(episode.copyWith(
        name: name,
        startedAtMs: _start.millisecondsSinceEpoch,
        endedAtMs: Value(endedAtMs),
      ));
    } else {
      await repository.add(EpisodesCompanion.insert(
        profileId: widget.profile.id,
        name: name,
        startedAtMs: _start.millisecondsSinceEpoch,
        endedAtMs: Value(endedAtMs),
      ));
    }
    navigator.pop();
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final repository = ref.read(episodeRepositoryProvider);
    final episode = widget.episode!;
    await repository.delete(episode.id);
    navigator.pop();
    showUndoSnackBar(messenger,
        message: l10n.episodeDeleted,
        undoLabel: l10n.undo,
        onUndo: () => repository.restore(episode));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title:
            Text(widget.episode == null ? l10n.newEpisode : l10n.editEpisode),
        actions: [
          if (widget.episode != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: l10n.delete,
              onPressed: _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ProfileHeader(widget.profile),
              TextFormField(
                controller: _name,
                autofocus: widget.episode == null,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                    labelText: l10n.name, hintText: l10n.episodeNameHint),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? l10n.nameMissing : null,
              ),
              const SizedBox(height: 16),
              Text(l10n.episodeStart, style: theme.textTheme.labelLarge),
              DateTimeButtons(
                value: _start,
                errorText: _startError,
                onChanged: (at) {
                  _start = at;
                  _validateTimes();
                },
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.episodeRunning),
                subtitle: Text(l10n.episodeRunningHint),
                value: _running,
                onChanged: (value) {
                  _running = value;
                  _validateTimes();
                },
              ),
              if (!_running) ...[
                Text(l10n.episodeEnd, style: theme.textTheme.labelLarge),
                DateTimeButtons(
                  value: _end,
                  errorText: _endError,
                  onChanged: (at) {
                    _end = at;
                    _validateTimes();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: SaveBar(onPressed: _busy ? null : _save),
    );
  }
}
