import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/clock.dart';
import '../../../core/engine/engine.dart';
import '../../../core/notifications/reminder_planner.dart';
import '../../../database/app_database.dart';
import '../../projects/domain/project.dart';

class InboxItem {
  const InboxItem({required this.id, required this.projectId, required this.dueDate, required this.read});
  final String id;
  final String projectId;
  final CivilDate dueDate;
  final bool read;
}

/// Liste locale des rappels (lus / non lus), dérivée des échéances passées non couvertes.
class InboxRepository {
  InboxRepository(this.db, this.clock);
  final AppDatabase db;
  final Clock clock;

  Stream<List<InboxItem>> watch() =>
      (db.select(db.inboxItems)..orderBy([(t) => OrderingTerm.desc(t.dueDate)])).watch().map(
        (rows) => [
          for (final r in rows)
            InboxItem(id: r.id, projectId: r.projectId, dueDate: CivilDate.parse(r.dueDate), read: r.readAt != null),
        ],
      );

  /// Ajoute les rappels échus manquants (dédupliqués par identifiant d'échéance).
  Future<void> sync(List<ProjectSnapshot> projects) async {
    final items = dueInboxItems(projects, clock.today());
    if (items.isEmpty) return;
    final now = clock.now().toUtc().millisecondsSinceEpoch;
    await db.batch((b) {
      for (final (pid, iid, due) in items) {
        b.insert(
          db.inboxItems,
          InboxItemsCompanion.insert(id: iid, projectId: pid, kind: 'due', dueDate: due.toIso(), createdAt: now),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  Future<void> markRead(String id) => (db.update(db.inboxItems)..where((t) => t.id.equals(id))).write(
    InboxItemsCompanion(readAt: Value(clock.now().toUtc().millisecondsSinceEpoch)),
  );

  Future<void> markAllRead() => (db.update(db.inboxItems)..where((t) => t.readAt.isNull())).write(
    InboxItemsCompanion(readAt: Value(clock.now().toUtc().millisecondsSinceEpoch)),
  );

  Future<void> clear() => db.delete(db.inboxItems).go();
}

/// Brouillons locaux (désactivables), supprimés après enregistrement ou abandon explicite.
class DraftStore {
  DraftStore(this.db);
  final AppDatabase db;

  Future<Map<String, dynamic>?> read(String name) async {
    final r = await (db.select(db.appSettings)..where((t) => t.key.equals('draft:$name'))).getSingleOrNull();
    if (r == null) return null;
    try {
      return jsonDecode(r.value) as Map<String, dynamic>;
    } on Object {
      return null;
    }
  }

  Future<void> save(String name, Map<String, dynamic> data) => db
      .into(db.appSettings)
      .insertOnConflictUpdate(AppSettingsCompanion.insert(key: 'draft:$name', value: jsonEncode(data)));

  Future<void> clear(String name) => (db.delete(db.appSettings)..where((t) => t.key.equals('draft:$name'))).go();
}
