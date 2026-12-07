import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/feedback/feedback_service.dart';
import '../core/prefs/app_prefs.dart';
import '../database/app_database.dart';
import '../features/projects/data/project_repository.dart';
import '../features/projects/domain/project.dart';

final clockProvider = Provider<Clock>((ref) => SystemClock());

final databaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError('initialisée au démarrage'));

final projectRepositoryProvider = Provider<ProjectRepository>(
  (ref) => ProjectRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

/// Flux unique de tous les projets : toutes les vues dérivent de ce flux.
final projectsProvider = StreamProvider<List<ProjectSnapshot>>(
  (ref) => ref.watch(projectRepositoryProvider).watchAll(),
);

final projectProvider = Provider.family<AsyncValue<ProjectSnapshot?>, String>((ref, id) {
  return ref.watch(projectsProvider).whenData((all) {
    for (final p in all) {
      if (p.id == id) return p;
    }
    return null;
  });
});

final feedbackProvider = Provider<FeedbackService>((ref) {
  final s = FeedbackService(clock: ref.watch(clockProvider));
  s.updatePrefs(ref.read(prefsProvider));
  ref.listen<AppPrefs>(prefsProvider, (_, next) => s.updatePrefs(next));
  ref.onDispose(s.dispose);
  return s;
});
