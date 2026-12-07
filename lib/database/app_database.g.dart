// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProjectsTable extends Projects with TableInfo<$ProjectsTable, ProjectRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 80),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _illustrationMeta = const VerificationMeta('illustration');
  @override
  late final GeneratedColumn<String> illustration = GeneratedColumn<String>(
    'illustration',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 500),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 3, maxTextLength: 3),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMinorMeta = const VerificationMeta('targetMinor');
  @override
  late final GeneratedColumn<int> targetMinor = GeneratedColumn<int>(
    'target_minor',
    aliasedName,
    false,
    check: () => ComparableExpr(targetMinor).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _initialMinorMeta = const VerificationMeta('initialMinor');
  @override
  late final GeneratedColumn<int> initialMinor = GeneratedColumn<int>(
    'initial_minor',
    aliasedName,
    false,
    check: () => ComparableExpr(initialMinor).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _initialDateMeta = const VerificationMeta('initialDate');
  @override
  late final GeneratedColumn<String> initialDate = GeneratedColumn<String>(
    'initial_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta('priority');
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pausedAtMeta = const VerificationMeta('pausedAt');
  @override
  late final GeneratedColumn<int> pausedAt = GeneratedColumn<int>(
    'paused_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta('archivedAt');
  @override
  late final GeneratedColumn<int> archivedAt = GeneratedColumn<int>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    category,
    illustration,
    note,
    currency,
    targetMinor,
    initialMinor,
    initialDate,
    priority,
    status,
    createdAt,
    updatedAt,
    pausedAt,
    archivedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'projects';
  @override
  VerificationContext validateIntegrity(Insertable<ProjectRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta, category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('illustration')) {
      context.handle(_illustrationMeta, illustration.isAcceptableOrUnknown(data['illustration']!, _illustrationMeta));
    } else if (isInserting) {
      context.missing(_illustrationMeta);
    }
    if (data.containsKey('note')) {
      context.handle(_noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta, currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('target_minor')) {
      context.handle(_targetMinorMeta, targetMinor.isAcceptableOrUnknown(data['target_minor']!, _targetMinorMeta));
    } else if (isInserting) {
      context.missing(_targetMinorMeta);
    }
    if (data.containsKey('initial_minor')) {
      context.handle(_initialMinorMeta, initialMinor.isAcceptableOrUnknown(data['initial_minor']!, _initialMinorMeta));
    } else if (isInserting) {
      context.missing(_initialMinorMeta);
    }
    if (data.containsKey('initial_date')) {
      context.handle(_initialDateMeta, initialDate.isAcceptableOrUnknown(data['initial_date']!, _initialDateMeta));
    } else if (isInserting) {
      context.missing(_initialDateMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(_priorityMeta, priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta));
    } else if (isInserting) {
      context.missing(_priorityMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta, status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('paused_at')) {
      context.handle(_pausedAtMeta, pausedAt.isAcceptableOrUnknown(data['paused_at']!, _pausedAtMeta));
    }
    if (data.containsKey('archived_at')) {
      context.handle(_archivedAtMeta, archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProjectRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProjectRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      category: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      illustration: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}illustration'])!,
      note: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}note']),
      currency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      targetMinor: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}target_minor'])!,
      initialMinor: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}initial_minor'])!,
      initialDate: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}initial_date'])!,
      priority: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}priority'])!,
      status: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      pausedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}paused_at']),
      archivedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}archived_at']),
    );
  }

  @override
  $ProjectsTable createAlias(String alias) {
    return $ProjectsTable(attachedDatabase, alias);
  }
}

class ProjectRow extends DataClass implements Insertable<ProjectRow> {
  final String id;
  final String name;
  final String category;
  final String illustration;
  final String? note;
  final String currency;
  final int targetMinor;
  final int initialMinor;
  final String initialDate;
  final String priority;
  final String status;
  final int createdAt;
  final int updatedAt;
  final int? pausedAt;
  final int? archivedAt;
  const ProjectRow({
    required this.id,
    required this.name,
    required this.category,
    required this.illustration,
    this.note,
    required this.currency,
    required this.targetMinor,
    required this.initialMinor,
    required this.initialDate,
    required this.priority,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.pausedAt,
    this.archivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    map['illustration'] = Variable<String>(illustration);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['currency'] = Variable<String>(currency);
    map['target_minor'] = Variable<int>(targetMinor);
    map['initial_minor'] = Variable<int>(initialMinor);
    map['initial_date'] = Variable<String>(initialDate);
    map['priority'] = Variable<String>(priority);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || pausedAt != null) {
      map['paused_at'] = Variable<int>(pausedAt);
    }
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<int>(archivedAt);
    }
    return map;
  }

  ProjectsCompanion toCompanion(bool nullToAbsent) {
    return ProjectsCompanion(
      id: Value(id),
      name: Value(name),
      category: Value(category),
      illustration: Value(illustration),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      currency: Value(currency),
      targetMinor: Value(targetMinor),
      initialMinor: Value(initialMinor),
      initialDate: Value(initialDate),
      priority: Value(priority),
      status: Value(status),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      pausedAt: pausedAt == null && nullToAbsent ? const Value.absent() : Value(pausedAt),
      archivedAt: archivedAt == null && nullToAbsent ? const Value.absent() : Value(archivedAt),
    );
  }

  factory ProjectRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProjectRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      illustration: serializer.fromJson<String>(json['illustration']),
      note: serializer.fromJson<String?>(json['note']),
      currency: serializer.fromJson<String>(json['currency']),
      targetMinor: serializer.fromJson<int>(json['targetMinor']),
      initialMinor: serializer.fromJson<int>(json['initialMinor']),
      initialDate: serializer.fromJson<String>(json['initialDate']),
      priority: serializer.fromJson<String>(json['priority']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      pausedAt: serializer.fromJson<int?>(json['pausedAt']),
      archivedAt: serializer.fromJson<int?>(json['archivedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'illustration': serializer.toJson<String>(illustration),
      'note': serializer.toJson<String?>(note),
      'currency': serializer.toJson<String>(currency),
      'targetMinor': serializer.toJson<int>(targetMinor),
      'initialMinor': serializer.toJson<int>(initialMinor),
      'initialDate': serializer.toJson<String>(initialDate),
      'priority': serializer.toJson<String>(priority),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'pausedAt': serializer.toJson<int?>(pausedAt),
      'archivedAt': serializer.toJson<int?>(archivedAt),
    };
  }

  ProjectRow copyWith({
    String? id,
    String? name,
    String? category,
    String? illustration,
    Value<String?> note = const Value.absent(),
    String? currency,
    int? targetMinor,
    int? initialMinor,
    String? initialDate,
    String? priority,
    String? status,
    int? createdAt,
    int? updatedAt,
    Value<int?> pausedAt = const Value.absent(),
    Value<int?> archivedAt = const Value.absent(),
  }) => ProjectRow(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    illustration: illustration ?? this.illustration,
    note: note.present ? note.value : this.note,
    currency: currency ?? this.currency,
    targetMinor: targetMinor ?? this.targetMinor,
    initialMinor: initialMinor ?? this.initialMinor,
    initialDate: initialDate ?? this.initialDate,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    pausedAt: pausedAt.present ? pausedAt.value : this.pausedAt,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
  );
  ProjectRow copyWithCompanion(ProjectsCompanion data) {
    return ProjectRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      illustration: data.illustration.present ? data.illustration.value : this.illustration,
      note: data.note.present ? data.note.value : this.note,
      currency: data.currency.present ? data.currency.value : this.currency,
      targetMinor: data.targetMinor.present ? data.targetMinor.value : this.targetMinor,
      initialMinor: data.initialMinor.present ? data.initialMinor.value : this.initialMinor,
      initialDate: data.initialDate.present ? data.initialDate.value : this.initialDate,
      priority: data.priority.present ? data.priority.value : this.priority,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      pausedAt: data.pausedAt.present ? data.pausedAt.value : this.pausedAt,
      archivedAt: data.archivedAt.present ? data.archivedAt.value : this.archivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProjectRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('illustration: $illustration, ')
          ..write('note: $note, ')
          ..write('currency: $currency, ')
          ..write('targetMinor: $targetMinor, ')
          ..write('initialMinor: $initialMinor, ')
          ..write('initialDate: $initialDate, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    category,
    illustration,
    note,
    currency,
    targetMinor,
    initialMinor,
    initialDate,
    priority,
    status,
    createdAt,
    updatedAt,
    pausedAt,
    archivedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProjectRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.category == this.category &&
          other.illustration == this.illustration &&
          other.note == this.note &&
          other.currency == this.currency &&
          other.targetMinor == this.targetMinor &&
          other.initialMinor == this.initialMinor &&
          other.initialDate == this.initialDate &&
          other.priority == this.priority &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.pausedAt == this.pausedAt &&
          other.archivedAt == this.archivedAt);
}

class ProjectsCompanion extends UpdateCompanion<ProjectRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> category;
  final Value<String> illustration;
  final Value<String?> note;
  final Value<String> currency;
  final Value<int> targetMinor;
  final Value<int> initialMinor;
  final Value<String> initialDate;
  final Value<String> priority;
  final Value<String> status;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> pausedAt;
  final Value<int?> archivedAt;
  final Value<int> rowid;
  const ProjectsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.illustration = const Value.absent(),
    this.note = const Value.absent(),
    this.currency = const Value.absent(),
    this.targetMinor = const Value.absent(),
    this.initialMinor = const Value.absent(),
    this.initialDate = const Value.absent(),
    this.priority = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectsCompanion.insert({
    required String id,
    required String name,
    required String category,
    required String illustration,
    this.note = const Value.absent(),
    required String currency,
    required int targetMinor,
    required int initialMinor,
    required String initialDate,
    required String priority,
    required String status,
    required int createdAt,
    required int updatedAt,
    this.pausedAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       category = Value(category),
       illustration = Value(illustration),
       currency = Value(currency),
       targetMinor = Value(targetMinor),
       initialMinor = Value(initialMinor),
       initialDate = Value(initialDate),
       priority = Value(priority),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ProjectRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? illustration,
    Expression<String>? note,
    Expression<String>? currency,
    Expression<int>? targetMinor,
    Expression<int>? initialMinor,
    Expression<String>? initialDate,
    Expression<String>? priority,
    Expression<String>? status,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? pausedAt,
    Expression<int>? archivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (illustration != null) 'illustration': illustration,
      if (note != null) 'note': note,
      if (currency != null) 'currency': currency,
      if (targetMinor != null) 'target_minor': targetMinor,
      if (initialMinor != null) 'initial_minor': initialMinor,
      if (initialDate != null) 'initial_date': initialDate,
      if (priority != null) 'priority': priority,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (pausedAt != null) 'paused_at': pausedAt,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? category,
    Value<String>? illustration,
    Value<String?>? note,
    Value<String>? currency,
    Value<int>? targetMinor,
    Value<int>? initialMinor,
    Value<String>? initialDate,
    Value<String>? priority,
    Value<String>? status,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? pausedAt,
    Value<int?>? archivedAt,
    Value<int>? rowid,
  }) {
    return ProjectsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      illustration: illustration ?? this.illustration,
      note: note ?? this.note,
      currency: currency ?? this.currency,
      targetMinor: targetMinor ?? this.targetMinor,
      initialMinor: initialMinor ?? this.initialMinor,
      initialDate: initialDate ?? this.initialDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      pausedAt: pausedAt ?? this.pausedAt,
      archivedAt: archivedAt ?? this.archivedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (illustration.present) {
      map['illustration'] = Variable<String>(illustration.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (targetMinor.present) {
      map['target_minor'] = Variable<int>(targetMinor.value);
    }
    if (initialMinor.present) {
      map['initial_minor'] = Variable<int>(initialMinor.value);
    }
    if (initialDate.present) {
      map['initial_date'] = Variable<String>(initialDate.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (pausedAt.present) {
      map['paused_at'] = Variable<int>(pausedAt.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<int>(archivedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('illustration: $illustration, ')
          ..write('note: $note, ')
          ..write('currency: $currency, ')
          ..write('targetMinor: $targetMinor, ')
          ..write('initialMinor: $initialMinor, ')
          ..write('initialDate: $initialDate, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanVersionsTable extends PlanVersions with TableInfo<$PlanVersionsTable, PlanVersionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES projects (id) ON DELETE RESTRICT'),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _strategyMeta = const VerificationMeta('strategy');
  @override
  late final GeneratedColumn<String> strategy = GeneratedColumn<String>(
    'strategy',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _frequencyMeta = const VerificationMeta('frequency');
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
    'frequency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anchorDayMeta = const VerificationMeta('anchorDay');
  @override
  late final GeneratedColumn<int> anchorDay = GeneratedColumn<int>(
    'anchor_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstDueDateMeta = const VerificationMeta('firstDueDate');
  @override
  late final GeneratedColumn<String> firstDueDate = GeneratedColumn<String>(
    'first_due_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetDateMeta = const VerificationMeta('targetDate');
  @override
  late final GeneratedColumn<String> targetDate = GeneratedColumn<String>(
    'target_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta('amountMinor');
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    check: () => ComparableExpr(amountMinor).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baselineMinorMeta = const VerificationMeta('baselineMinor');
  @override
  late final GeneratedColumn<int> baselineMinor = GeneratedColumn<int>(
    'baseline_minor',
    aliasedName,
    false,
    check: () => ComparableExpr(baselineMinor).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _effectiveAtMeta = const VerificationMeta('effectiveAt');
  @override
  late final GeneratedColumn<String> effectiveAt = GeneratedColumn<String>(
    'effective_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rhythmMeta = const VerificationMeta('rhythm');
  @override
  late final GeneratedColumn<String> rhythm = GeneratedColumn<String>(
    'rhythm',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    version,
    mode,
    strategy,
    frequency,
    anchorDay,
    startDate,
    firstDueDate,
    targetDate,
    amountMinor,
    baselineMinor,
    effectiveAt,
    createdAt,
    reason,
    rhythm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_versions';
  @override
  VerificationContext validateIntegrity(Insertable<PlanVersionRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta, projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta, version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(_modeMeta, mode.isAcceptableOrUnknown(data['mode']!, _modeMeta));
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('strategy')) {
      context.handle(_strategyMeta, strategy.isAcceptableOrUnknown(data['strategy']!, _strategyMeta));
    } else if (isInserting) {
      context.missing(_strategyMeta);
    }
    if (data.containsKey('frequency')) {
      context.handle(_frequencyMeta, frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta));
    } else if (isInserting) {
      context.missing(_frequencyMeta);
    }
    if (data.containsKey('anchor_day')) {
      context.handle(_anchorDayMeta, anchorDay.isAcceptableOrUnknown(data['anchor_day']!, _anchorDayMeta));
    } else if (isInserting) {
      context.missing(_anchorDayMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta, startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('first_due_date')) {
      context.handle(_firstDueDateMeta, firstDueDate.isAcceptableOrUnknown(data['first_due_date']!, _firstDueDateMeta));
    }
    if (data.containsKey('target_date')) {
      context.handle(_targetDateMeta, targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta));
    }
    if (data.containsKey('amount_minor')) {
      context.handle(_amountMinorMeta, amountMinor.isAcceptableOrUnknown(data['amount_minor']!, _amountMinorMeta));
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('baseline_minor')) {
      context.handle(
        _baselineMinorMeta,
        baselineMinor.isAcceptableOrUnknown(data['baseline_minor']!, _baselineMinorMeta),
      );
    } else if (isInserting) {
      context.missing(_baselineMinorMeta);
    }
    if (data.containsKey('effective_at')) {
      context.handle(_effectiveAtMeta, effectiveAt.isAcceptableOrUnknown(data['effective_at']!, _effectiveAtMeta));
    } else if (isInserting) {
      context.missing(_effectiveAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(_reasonMeta, reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta));
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('rhythm')) {
      context.handle(_rhythmMeta, rhythm.isAcceptableOrUnknown(data['rhythm']!, _rhythmMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanVersionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanVersionRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      version: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      mode: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}mode'])!,
      strategy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}strategy'])!,
      frequency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}frequency'])!,
      anchorDay: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}anchor_day'])!,
      startDate: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}start_date'])!,
      firstDueDate: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}first_due_date']),
      targetDate: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}target_date']),
      amountMinor: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}amount_minor'])!,
      baselineMinor: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}baseline_minor'])!,
      effectiveAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}effective_at'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      reason: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}reason'])!,
      rhythm: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}rhythm']),
    );
  }

  @override
  $PlanVersionsTable createAlias(String alias) {
    return $PlanVersionsTable(attachedDatabase, alias);
  }
}

class PlanVersionRow extends DataClass implements Insertable<PlanVersionRow> {
  final String id;
  final String projectId;
  final int version;
  final String mode;
  final String strategy;
  final String frequency;
  final int anchorDay;
  final String startDate;
  final String? firstDueDate;
  final String? targetDate;
  final int amountMinor;
  final int baselineMinor;
  final String effectiveAt;
  final int createdAt;
  final String reason;

  /// Rythme des versements (JSON, schéma v4) ; absent = régulier.
  final String? rhythm;
  const PlanVersionRow({
    required this.id,
    required this.projectId,
    required this.version,
    required this.mode,
    required this.strategy,
    required this.frequency,
    required this.anchorDay,
    required this.startDate,
    this.firstDueDate,
    this.targetDate,
    required this.amountMinor,
    required this.baselineMinor,
    required this.effectiveAt,
    required this.createdAt,
    required this.reason,
    this.rhythm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['version'] = Variable<int>(version);
    map['mode'] = Variable<String>(mode);
    map['strategy'] = Variable<String>(strategy);
    map['frequency'] = Variable<String>(frequency);
    map['anchor_day'] = Variable<int>(anchorDay);
    map['start_date'] = Variable<String>(startDate);
    if (!nullToAbsent || firstDueDate != null) {
      map['first_due_date'] = Variable<String>(firstDueDate);
    }
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<String>(targetDate);
    }
    map['amount_minor'] = Variable<int>(amountMinor);
    map['baseline_minor'] = Variable<int>(baselineMinor);
    map['effective_at'] = Variable<String>(effectiveAt);
    map['created_at'] = Variable<int>(createdAt);
    map['reason'] = Variable<String>(reason);
    if (!nullToAbsent || rhythm != null) {
      map['rhythm'] = Variable<String>(rhythm);
    }
    return map;
  }

  PlanVersionsCompanion toCompanion(bool nullToAbsent) {
    return PlanVersionsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      version: Value(version),
      mode: Value(mode),
      strategy: Value(strategy),
      frequency: Value(frequency),
      anchorDay: Value(anchorDay),
      startDate: Value(startDate),
      firstDueDate: firstDueDate == null && nullToAbsent ? const Value.absent() : Value(firstDueDate),
      targetDate: targetDate == null && nullToAbsent ? const Value.absent() : Value(targetDate),
      amountMinor: Value(amountMinor),
      baselineMinor: Value(baselineMinor),
      effectiveAt: Value(effectiveAt),
      createdAt: Value(createdAt),
      reason: Value(reason),
      rhythm: rhythm == null && nullToAbsent ? const Value.absent() : Value(rhythm),
    );
  }

  factory PlanVersionRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanVersionRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      version: serializer.fromJson<int>(json['version']),
      mode: serializer.fromJson<String>(json['mode']),
      strategy: serializer.fromJson<String>(json['strategy']),
      frequency: serializer.fromJson<String>(json['frequency']),
      anchorDay: serializer.fromJson<int>(json['anchorDay']),
      startDate: serializer.fromJson<String>(json['startDate']),
      firstDueDate: serializer.fromJson<String?>(json['firstDueDate']),
      targetDate: serializer.fromJson<String?>(json['targetDate']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      baselineMinor: serializer.fromJson<int>(json['baselineMinor']),
      effectiveAt: serializer.fromJson<String>(json['effectiveAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      reason: serializer.fromJson<String>(json['reason']),
      rhythm: serializer.fromJson<String?>(json['rhythm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'version': serializer.toJson<int>(version),
      'mode': serializer.toJson<String>(mode),
      'strategy': serializer.toJson<String>(strategy),
      'frequency': serializer.toJson<String>(frequency),
      'anchorDay': serializer.toJson<int>(anchorDay),
      'startDate': serializer.toJson<String>(startDate),
      'firstDueDate': serializer.toJson<String?>(firstDueDate),
      'targetDate': serializer.toJson<String?>(targetDate),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'baselineMinor': serializer.toJson<int>(baselineMinor),
      'effectiveAt': serializer.toJson<String>(effectiveAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'reason': serializer.toJson<String>(reason),
      'rhythm': serializer.toJson<String?>(rhythm),
    };
  }

  PlanVersionRow copyWith({
    String? id,
    String? projectId,
    int? version,
    String? mode,
    String? strategy,
    String? frequency,
    int? anchorDay,
    String? startDate,
    Value<String?> firstDueDate = const Value.absent(),
    Value<String?> targetDate = const Value.absent(),
    int? amountMinor,
    int? baselineMinor,
    String? effectiveAt,
    int? createdAt,
    String? reason,
    Value<String?> rhythm = const Value.absent(),
  }) => PlanVersionRow(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    version: version ?? this.version,
    mode: mode ?? this.mode,
    strategy: strategy ?? this.strategy,
    frequency: frequency ?? this.frequency,
    anchorDay: anchorDay ?? this.anchorDay,
    startDate: startDate ?? this.startDate,
    firstDueDate: firstDueDate.present ? firstDueDate.value : this.firstDueDate,
    targetDate: targetDate.present ? targetDate.value : this.targetDate,
    amountMinor: amountMinor ?? this.amountMinor,
    baselineMinor: baselineMinor ?? this.baselineMinor,
    effectiveAt: effectiveAt ?? this.effectiveAt,
    createdAt: createdAt ?? this.createdAt,
    reason: reason ?? this.reason,
    rhythm: rhythm.present ? rhythm.value : this.rhythm,
  );
  PlanVersionRow copyWithCompanion(PlanVersionsCompanion data) {
    return PlanVersionRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      version: data.version.present ? data.version.value : this.version,
      mode: data.mode.present ? data.mode.value : this.mode,
      strategy: data.strategy.present ? data.strategy.value : this.strategy,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      anchorDay: data.anchorDay.present ? data.anchorDay.value : this.anchorDay,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      firstDueDate: data.firstDueDate.present ? data.firstDueDate.value : this.firstDueDate,
      targetDate: data.targetDate.present ? data.targetDate.value : this.targetDate,
      amountMinor: data.amountMinor.present ? data.amountMinor.value : this.amountMinor,
      baselineMinor: data.baselineMinor.present ? data.baselineMinor.value : this.baselineMinor,
      effectiveAt: data.effectiveAt.present ? data.effectiveAt.value : this.effectiveAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      reason: data.reason.present ? data.reason.value : this.reason,
      rhythm: data.rhythm.present ? data.rhythm.value : this.rhythm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanVersionRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('version: $version, ')
          ..write('mode: $mode, ')
          ..write('strategy: $strategy, ')
          ..write('frequency: $frequency, ')
          ..write('anchorDay: $anchorDay, ')
          ..write('startDate: $startDate, ')
          ..write('firstDueDate: $firstDueDate, ')
          ..write('targetDate: $targetDate, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('baselineMinor: $baselineMinor, ')
          ..write('effectiveAt: $effectiveAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('reason: $reason, ')
          ..write('rhythm: $rhythm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    version,
    mode,
    strategy,
    frequency,
    anchorDay,
    startDate,
    firstDueDate,
    targetDate,
    amountMinor,
    baselineMinor,
    effectiveAt,
    createdAt,
    reason,
    rhythm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanVersionRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.version == this.version &&
          other.mode == this.mode &&
          other.strategy == this.strategy &&
          other.frequency == this.frequency &&
          other.anchorDay == this.anchorDay &&
          other.startDate == this.startDate &&
          other.firstDueDate == this.firstDueDate &&
          other.targetDate == this.targetDate &&
          other.amountMinor == this.amountMinor &&
          other.baselineMinor == this.baselineMinor &&
          other.effectiveAt == this.effectiveAt &&
          other.createdAt == this.createdAt &&
          other.reason == this.reason &&
          other.rhythm == this.rhythm);
}

class PlanVersionsCompanion extends UpdateCompanion<PlanVersionRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<int> version;
  final Value<String> mode;
  final Value<String> strategy;
  final Value<String> frequency;
  final Value<int> anchorDay;
  final Value<String> startDate;
  final Value<String?> firstDueDate;
  final Value<String?> targetDate;
  final Value<int> amountMinor;
  final Value<int> baselineMinor;
  final Value<String> effectiveAt;
  final Value<int> createdAt;
  final Value<String> reason;
  final Value<String?> rhythm;
  final Value<int> rowid;
  const PlanVersionsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.version = const Value.absent(),
    this.mode = const Value.absent(),
    this.strategy = const Value.absent(),
    this.frequency = const Value.absent(),
    this.anchorDay = const Value.absent(),
    this.startDate = const Value.absent(),
    this.firstDueDate = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.baselineMinor = const Value.absent(),
    this.effectiveAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.reason = const Value.absent(),
    this.rhythm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanVersionsCompanion.insert({
    required String id,
    required String projectId,
    required int version,
    required String mode,
    required String strategy,
    required String frequency,
    required int anchorDay,
    required String startDate,
    this.firstDueDate = const Value.absent(),
    this.targetDate = const Value.absent(),
    required int amountMinor,
    required int baselineMinor,
    required String effectiveAt,
    required int createdAt,
    required String reason,
    this.rhythm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       version = Value(version),
       mode = Value(mode),
       strategy = Value(strategy),
       frequency = Value(frequency),
       anchorDay = Value(anchorDay),
       startDate = Value(startDate),
       amountMinor = Value(amountMinor),
       baselineMinor = Value(baselineMinor),
       effectiveAt = Value(effectiveAt),
       createdAt = Value(createdAt),
       reason = Value(reason);
  static Insertable<PlanVersionRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<int>? version,
    Expression<String>? mode,
    Expression<String>? strategy,
    Expression<String>? frequency,
    Expression<int>? anchorDay,
    Expression<String>? startDate,
    Expression<String>? firstDueDate,
    Expression<String>? targetDate,
    Expression<int>? amountMinor,
    Expression<int>? baselineMinor,
    Expression<String>? effectiveAt,
    Expression<int>? createdAt,
    Expression<String>? reason,
    Expression<String>? rhythm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (version != null) 'version': version,
      if (mode != null) 'mode': mode,
      if (strategy != null) 'strategy': strategy,
      if (frequency != null) 'frequency': frequency,
      if (anchorDay != null) 'anchor_day': anchorDay,
      if (startDate != null) 'start_date': startDate,
      if (firstDueDate != null) 'first_due_date': firstDueDate,
      if (targetDate != null) 'target_date': targetDate,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (baselineMinor != null) 'baseline_minor': baselineMinor,
      if (effectiveAt != null) 'effective_at': effectiveAt,
      if (createdAt != null) 'created_at': createdAt,
      if (reason != null) 'reason': reason,
      if (rhythm != null) 'rhythm': rhythm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanVersionsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<int>? version,
    Value<String>? mode,
    Value<String>? strategy,
    Value<String>? frequency,
    Value<int>? anchorDay,
    Value<String>? startDate,
    Value<String?>? firstDueDate,
    Value<String?>? targetDate,
    Value<int>? amountMinor,
    Value<int>? baselineMinor,
    Value<String>? effectiveAt,
    Value<int>? createdAt,
    Value<String>? reason,
    Value<String?>? rhythm,
    Value<int>? rowid,
  }) {
    return PlanVersionsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      version: version ?? this.version,
      mode: mode ?? this.mode,
      strategy: strategy ?? this.strategy,
      frequency: frequency ?? this.frequency,
      anchorDay: anchorDay ?? this.anchorDay,
      startDate: startDate ?? this.startDate,
      firstDueDate: firstDueDate ?? this.firstDueDate,
      targetDate: targetDate ?? this.targetDate,
      amountMinor: amountMinor ?? this.amountMinor,
      baselineMinor: baselineMinor ?? this.baselineMinor,
      effectiveAt: effectiveAt ?? this.effectiveAt,
      createdAt: createdAt ?? this.createdAt,
      reason: reason ?? this.reason,
      rhythm: rhythm ?? this.rhythm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (strategy.present) {
      map['strategy'] = Variable<String>(strategy.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (anchorDay.present) {
      map['anchor_day'] = Variable<int>(anchorDay.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (firstDueDate.present) {
      map['first_due_date'] = Variable<String>(firstDueDate.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<String>(targetDate.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (baselineMinor.present) {
      map['baseline_minor'] = Variable<int>(baselineMinor.value);
    }
    if (effectiveAt.present) {
      map['effective_at'] = Variable<String>(effectiveAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (rhythm.present) {
      map['rhythm'] = Variable<String>(rhythm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanVersionsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('version: $version, ')
          ..write('mode: $mode, ')
          ..write('strategy: $strategy, ')
          ..write('frequency: $frequency, ')
          ..write('anchorDay: $anchorDay, ')
          ..write('startDate: $startDate, ')
          ..write('firstDueDate: $firstDueDate, ')
          ..write('targetDate: $targetDate, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('baselineMinor: $baselineMinor, ')
          ..write('effectiveAt: $effectiveAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('reason: $reason, ')
          ..write('rhythm: $rhythm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InstallmentsTable extends Installments with TableInfo<$InstallmentsTable, InstallmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InstallmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES plan_versions (id) ON DELETE RESTRICT'),
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta('dueDate');
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
    'due_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plannedMinorMeta = const VerificationMeta('plannedMinor');
  @override
  late final GeneratedColumn<int> plannedMinor = GeneratedColumn<int>(
    'planned_minor',
    aliasedName,
    false,
    check: () => ComparableExpr(plannedMinor).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sequenceMeta = const VerificationMeta('sequence');
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cancelledAtMeta = const VerificationMeta('cancelledAt');
  @override
  late final GeneratedColumn<int> cancelledAt = GeneratedColumn<int>(
    'cancelled_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, planId, dueDate, plannedMinor, sequence, cancelledAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'installments';
  @override
  VerificationContext validateIntegrity(Insertable<InstallmentRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('plan_id')) {
      context.handle(_planIdMeta, planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta));
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(_dueDateMeta, dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta));
    } else if (isInserting) {
      context.missing(_dueDateMeta);
    }
    if (data.containsKey('planned_minor')) {
      context.handle(_plannedMinorMeta, plannedMinor.isAcceptableOrUnknown(data['planned_minor']!, _plannedMinorMeta));
    } else if (isInserting) {
      context.missing(_plannedMinorMeta);
    }
    if (data.containsKey('sequence')) {
      context.handle(_sequenceMeta, sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta));
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('cancelled_at')) {
      context.handle(_cancelledAtMeta, cancelledAt.isAcceptableOrUnknown(data['cancelled_at']!, _cancelledAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InstallmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InstallmentRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      planId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}plan_id'])!,
      dueDate: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}due_date'])!,
      plannedMinor: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}planned_minor'])!,
      sequence: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}sequence'])!,
      cancelledAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}cancelled_at']),
    );
  }

  @override
  $InstallmentsTable createAlias(String alias) {
    return $InstallmentsTable(attachedDatabase, alias);
  }
}

class InstallmentRow extends DataClass implements Insertable<InstallmentRow> {
  final String id;
  final String planId;
  final String dueDate;
  final int plannedMinor;
  final int sequence;
  final int? cancelledAt;
  const InstallmentRow({
    required this.id,
    required this.planId,
    required this.dueDate,
    required this.plannedMinor,
    required this.sequence,
    this.cancelledAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['plan_id'] = Variable<String>(planId);
    map['due_date'] = Variable<String>(dueDate);
    map['planned_minor'] = Variable<int>(plannedMinor);
    map['sequence'] = Variable<int>(sequence);
    if (!nullToAbsent || cancelledAt != null) {
      map['cancelled_at'] = Variable<int>(cancelledAt);
    }
    return map;
  }

  InstallmentsCompanion toCompanion(bool nullToAbsent) {
    return InstallmentsCompanion(
      id: Value(id),
      planId: Value(planId),
      dueDate: Value(dueDate),
      plannedMinor: Value(plannedMinor),
      sequence: Value(sequence),
      cancelledAt: cancelledAt == null && nullToAbsent ? const Value.absent() : Value(cancelledAt),
    );
  }

  factory InstallmentRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InstallmentRow(
      id: serializer.fromJson<String>(json['id']),
      planId: serializer.fromJson<String>(json['planId']),
      dueDate: serializer.fromJson<String>(json['dueDate']),
      plannedMinor: serializer.fromJson<int>(json['plannedMinor']),
      sequence: serializer.fromJson<int>(json['sequence']),
      cancelledAt: serializer.fromJson<int?>(json['cancelledAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'planId': serializer.toJson<String>(planId),
      'dueDate': serializer.toJson<String>(dueDate),
      'plannedMinor': serializer.toJson<int>(plannedMinor),
      'sequence': serializer.toJson<int>(sequence),
      'cancelledAt': serializer.toJson<int?>(cancelledAt),
    };
  }

  InstallmentRow copyWith({
    String? id,
    String? planId,
    String? dueDate,
    int? plannedMinor,
    int? sequence,
    Value<int?> cancelledAt = const Value.absent(),
  }) => InstallmentRow(
    id: id ?? this.id,
    planId: planId ?? this.planId,
    dueDate: dueDate ?? this.dueDate,
    plannedMinor: plannedMinor ?? this.plannedMinor,
    sequence: sequence ?? this.sequence,
    cancelledAt: cancelledAt.present ? cancelledAt.value : this.cancelledAt,
  );
  InstallmentRow copyWithCompanion(InstallmentsCompanion data) {
    return InstallmentRow(
      id: data.id.present ? data.id.value : this.id,
      planId: data.planId.present ? data.planId.value : this.planId,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      plannedMinor: data.plannedMinor.present ? data.plannedMinor.value : this.plannedMinor,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      cancelledAt: data.cancelledAt.present ? data.cancelledAt.value : this.cancelledAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InstallmentRow(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('dueDate: $dueDate, ')
          ..write('plannedMinor: $plannedMinor, ')
          ..write('sequence: $sequence, ')
          ..write('cancelledAt: $cancelledAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, planId, dueDate, plannedMinor, sequence, cancelledAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InstallmentRow &&
          other.id == this.id &&
          other.planId == this.planId &&
          other.dueDate == this.dueDate &&
          other.plannedMinor == this.plannedMinor &&
          other.sequence == this.sequence &&
          other.cancelledAt == this.cancelledAt);
}

class InstallmentsCompanion extends UpdateCompanion<InstallmentRow> {
  final Value<String> id;
  final Value<String> planId;
  final Value<String> dueDate;
  final Value<int> plannedMinor;
  final Value<int> sequence;
  final Value<int?> cancelledAt;
  final Value<int> rowid;
  const InstallmentsCompanion({
    this.id = const Value.absent(),
    this.planId = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.plannedMinor = const Value.absent(),
    this.sequence = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InstallmentsCompanion.insert({
    required String id,
    required String planId,
    required String dueDate,
    required int plannedMinor,
    required int sequence,
    this.cancelledAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       planId = Value(planId),
       dueDate = Value(dueDate),
       plannedMinor = Value(plannedMinor),
       sequence = Value(sequence);
  static Insertable<InstallmentRow> custom({
    Expression<String>? id,
    Expression<String>? planId,
    Expression<String>? dueDate,
    Expression<int>? plannedMinor,
    Expression<int>? sequence,
    Expression<int>? cancelledAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (planId != null) 'plan_id': planId,
      if (dueDate != null) 'due_date': dueDate,
      if (plannedMinor != null) 'planned_minor': plannedMinor,
      if (sequence != null) 'sequence': sequence,
      if (cancelledAt != null) 'cancelled_at': cancelledAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InstallmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? planId,
    Value<String>? dueDate,
    Value<int>? plannedMinor,
    Value<int>? sequence,
    Value<int?>? cancelledAt,
    Value<int>? rowid,
  }) {
    return InstallmentsCompanion(
      id: id ?? this.id,
      planId: planId ?? this.planId,
      dueDate: dueDate ?? this.dueDate,
      plannedMinor: plannedMinor ?? this.plannedMinor,
      sequence: sequence ?? this.sequence,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (plannedMinor.present) {
      map['planned_minor'] = Variable<int>(plannedMinor.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (cancelledAt.present) {
      map['cancelled_at'] = Variable<int>(cancelledAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InstallmentsCompanion(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('dueDate: $dueDate, ')
          ..write('plannedMinor: $plannedMinor, ')
          ..write('sequence: $sequence, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LedgerEntriesTable extends LedgerEntries with TableInfo<$LedgerEntriesTable, LedgerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgerEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES projects (id) ON DELETE RESTRICT'),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta('amountMinor');
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    check: () => ComparableExpr(amountMinor).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _effectiveDateMeta = const VerificationMeta('effectiveDate');
  @override
  late final GeneratedColumn<String> effectiveDate = GeneratedColumn<String>(
    'effective_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _effectiveTimeMeta = const VerificationMeta('effectiveTime');
  @override
  late final GeneratedColumn<String> effectiveTime = GeneratedColumn<String>(
    'effective_time',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 5, maxTextLength: 5),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('00:00'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 500),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reversesIdMeta = const VerificationMeta('reversesId');
  @override
  late final GeneratedColumn<String> reversesId = GeneratedColumn<String>(
    'reverses_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE REFERENCES ledger_entries (id) ON DELETE RESTRICT'),
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta('idempotencyKey');
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    type,
    amountMinor,
    effectiveDate,
    effectiveTime,
    createdAt,
    note,
    reversesId,
    idempotencyKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledger_entries';
  @override
  VerificationContext validateIntegrity(Insertable<LedgerRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta, projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(_typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(_amountMinorMeta, amountMinor.isAcceptableOrUnknown(data['amount_minor']!, _amountMinorMeta));
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('effective_date')) {
      context.handle(
        _effectiveDateMeta,
        effectiveDate.isAcceptableOrUnknown(data['effective_date']!, _effectiveDateMeta),
      );
    } else if (isInserting) {
      context.missing(_effectiveDateMeta);
    }
    if (data.containsKey('effective_time')) {
      context.handle(
        _effectiveTimeMeta,
        effectiveTime.isAcceptableOrUnknown(data['effective_time']!, _effectiveTimeMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('note')) {
      context.handle(_noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('reverses_id')) {
      context.handle(_reversesIdMeta, reversesId.isAcceptableOrUnknown(data['reverses_id']!, _reversesIdMeta));
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(data['idempotency_key']!, _idempotencyKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LedgerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      type: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      amountMinor: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}amount_minor'])!,
      effectiveDate: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}effective_date'])!,
      effectiveTime: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}effective_time'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      note: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}note']),
      reversesId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}reverses_id']),
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
    );
  }

  @override
  $LedgerEntriesTable createAlias(String alias) {
    return $LedgerEntriesTable(attachedDatabase, alias);
  }
}

class LedgerRow extends DataClass implements Insertable<LedgerRow> {
  final String id;
  final String projectId;
  final String type;
  final int amountMinor;
  final String effectiveDate;

  /// Heure locale de l'opération « HH:MM » (schéma v2).
  final String effectiveTime;
  final int createdAt;
  final String? note;
  final String? reversesId;
  final String idempotencyKey;
  const LedgerRow({
    required this.id,
    required this.projectId,
    required this.type,
    required this.amountMinor,
    required this.effectiveDate,
    required this.effectiveTime,
    required this.createdAt,
    this.note,
    this.reversesId,
    required this.idempotencyKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['type'] = Variable<String>(type);
    map['amount_minor'] = Variable<int>(amountMinor);
    map['effective_date'] = Variable<String>(effectiveDate);
    map['effective_time'] = Variable<String>(effectiveTime);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || reversesId != null) {
      map['reverses_id'] = Variable<String>(reversesId);
    }
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    return map;
  }

  LedgerEntriesCompanion toCompanion(bool nullToAbsent) {
    return LedgerEntriesCompanion(
      id: Value(id),
      projectId: Value(projectId),
      type: Value(type),
      amountMinor: Value(amountMinor),
      effectiveDate: Value(effectiveDate),
      effectiveTime: Value(effectiveTime),
      createdAt: Value(createdAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      reversesId: reversesId == null && nullToAbsent ? const Value.absent() : Value(reversesId),
      idempotencyKey: Value(idempotencyKey),
    );
  }

  factory LedgerRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      type: serializer.fromJson<String>(json['type']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      effectiveDate: serializer.fromJson<String>(json['effectiveDate']),
      effectiveTime: serializer.fromJson<String>(json['effectiveTime']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      note: serializer.fromJson<String?>(json['note']),
      reversesId: serializer.fromJson<String?>(json['reversesId']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'type': serializer.toJson<String>(type),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'effectiveDate': serializer.toJson<String>(effectiveDate),
      'effectiveTime': serializer.toJson<String>(effectiveTime),
      'createdAt': serializer.toJson<int>(createdAt),
      'note': serializer.toJson<String?>(note),
      'reversesId': serializer.toJson<String?>(reversesId),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
    };
  }

  LedgerRow copyWith({
    String? id,
    String? projectId,
    String? type,
    int? amountMinor,
    String? effectiveDate,
    String? effectiveTime,
    int? createdAt,
    Value<String?> note = const Value.absent(),
    Value<String?> reversesId = const Value.absent(),
    String? idempotencyKey,
  }) => LedgerRow(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    type: type ?? this.type,
    amountMinor: amountMinor ?? this.amountMinor,
    effectiveDate: effectiveDate ?? this.effectiveDate,
    effectiveTime: effectiveTime ?? this.effectiveTime,
    createdAt: createdAt ?? this.createdAt,
    note: note.present ? note.value : this.note,
    reversesId: reversesId.present ? reversesId.value : this.reversesId,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
  );
  LedgerRow copyWithCompanion(LedgerEntriesCompanion data) {
    return LedgerRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      type: data.type.present ? data.type.value : this.type,
      amountMinor: data.amountMinor.present ? data.amountMinor.value : this.amountMinor,
      effectiveDate: data.effectiveDate.present ? data.effectiveDate.value : this.effectiveDate,
      effectiveTime: data.effectiveTime.present ? data.effectiveTime.value : this.effectiveTime,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      note: data.note.present ? data.note.value : this.note,
      reversesId: data.reversesId.present ? data.reversesId.value : this.reversesId,
      idempotencyKey: data.idempotencyKey.present ? data.idempotencyKey.value : this.idempotencyKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('type: $type, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('effectiveDate: $effectiveDate, ')
          ..write('effectiveTime: $effectiveTime, ')
          ..write('createdAt: $createdAt, ')
          ..write('note: $note, ')
          ..write('reversesId: $reversesId, ')
          ..write('idempotencyKey: $idempotencyKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    type,
    amountMinor,
    effectiveDate,
    effectiveTime,
    createdAt,
    note,
    reversesId,
    idempotencyKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.type == this.type &&
          other.amountMinor == this.amountMinor &&
          other.effectiveDate == this.effectiveDate &&
          other.effectiveTime == this.effectiveTime &&
          other.createdAt == this.createdAt &&
          other.note == this.note &&
          other.reversesId == this.reversesId &&
          other.idempotencyKey == this.idempotencyKey);
}

class LedgerEntriesCompanion extends UpdateCompanion<LedgerRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> type;
  final Value<int> amountMinor;
  final Value<String> effectiveDate;
  final Value<String> effectiveTime;
  final Value<int> createdAt;
  final Value<String?> note;
  final Value<String?> reversesId;
  final Value<String> idempotencyKey;
  final Value<int> rowid;
  const LedgerEntriesCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.type = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.effectiveDate = const Value.absent(),
    this.effectiveTime = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.note = const Value.absent(),
    this.reversesId = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LedgerEntriesCompanion.insert({
    required String id,
    required String projectId,
    required String type,
    required int amountMinor,
    required String effectiveDate,
    this.effectiveTime = const Value.absent(),
    required int createdAt,
    this.note = const Value.absent(),
    this.reversesId = const Value.absent(),
    required String idempotencyKey,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       type = Value(type),
       amountMinor = Value(amountMinor),
       effectiveDate = Value(effectiveDate),
       createdAt = Value(createdAt),
       idempotencyKey = Value(idempotencyKey);
  static Insertable<LedgerRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? type,
    Expression<int>? amountMinor,
    Expression<String>? effectiveDate,
    Expression<String>? effectiveTime,
    Expression<int>? createdAt,
    Expression<String>? note,
    Expression<String>? reversesId,
    Expression<String>? idempotencyKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (type != null) 'type': type,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (effectiveDate != null) 'effective_date': effectiveDate,
      if (effectiveTime != null) 'effective_time': effectiveTime,
      if (createdAt != null) 'created_at': createdAt,
      if (note != null) 'note': note,
      if (reversesId != null) 'reverses_id': reversesId,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LedgerEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? type,
    Value<int>? amountMinor,
    Value<String>? effectiveDate,
    Value<String>? effectiveTime,
    Value<int>? createdAt,
    Value<String?>? note,
    Value<String?>? reversesId,
    Value<String>? idempotencyKey,
    Value<int>? rowid,
  }) {
    return LedgerEntriesCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      type: type ?? this.type,
      amountMinor: amountMinor ?? this.amountMinor,
      effectiveDate: effectiveDate ?? this.effectiveDate,
      effectiveTime: effectiveTime ?? this.effectiveTime,
      createdAt: createdAt ?? this.createdAt,
      note: note ?? this.note,
      reversesId: reversesId ?? this.reversesId,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (effectiveDate.present) {
      map['effective_date'] = Variable<String>(effectiveDate.value);
    }
    if (effectiveTime.present) {
      map['effective_time'] = Variable<String>(effectiveTime.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (reversesId.present) {
      map['reverses_id'] = Variable<String>(reversesId.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgerEntriesCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('type: $type, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('effectiveDate: $effectiveDate, ')
          ..write('effectiveTime: $effectiveTime, ')
          ..write('createdAt: $createdAt, ')
          ..write('note: $note, ')
          ..write('reversesId: $reversesId, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReminderRulesTable extends ReminderRules with TableInfo<$ReminderRulesTable, ReminderRuleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReminderRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE REFERENCES projects (id) ON DELETE RESTRICT'),
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta('enabled');
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("enabled" IN (0, 1))'),
  );
  static const VerificationMeta _localTimeMeta = const VerificationMeta('localTime');
  @override
  late final GeneratedColumn<String> localTime = GeneratedColumn<String>(
    'local_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta('timezone');
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _leadDaysMeta = const VerificationMeta('leadDays');
  @override
  late final GeneratedColumn<int> leadDays = GeneratedColumn<int>(
    'lead_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _notificationIdMeta = const VerificationMeta('notificationId');
  @override
  late final GeneratedColumn<int> notificationId = GeneratedColumn<int>(
    'notification_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, projectId, enabled, localTime, timezone, leadDays, notificationId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminder_rules';
  @override
  VerificationContext validateIntegrity(Insertable<ReminderRuleRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta, projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(_enabledMeta, enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta));
    } else if (isInserting) {
      context.missing(_enabledMeta);
    }
    if (data.containsKey('local_time')) {
      context.handle(_localTimeMeta, localTime.isAcceptableOrUnknown(data['local_time']!, _localTimeMeta));
    } else if (isInserting) {
      context.missing(_localTimeMeta);
    }
    if (data.containsKey('timezone')) {
      context.handle(_timezoneMeta, timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta));
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('lead_days')) {
      context.handle(_leadDaysMeta, leadDays.isAcceptableOrUnknown(data['lead_days']!, _leadDaysMeta));
    }
    if (data.containsKey('notification_id')) {
      context.handle(
        _notificationIdMeta,
        notificationId.isAcceptableOrUnknown(data['notification_id']!, _notificationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_notificationIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReminderRuleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderRuleRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      enabled: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}enabled'])!,
      localTime: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}local_time'])!,
      timezone: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}timezone'])!,
      leadDays: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}lead_days'])!,
      notificationId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}notification_id'])!,
    );
  }

  @override
  $ReminderRulesTable createAlias(String alias) {
    return $ReminderRulesTable(attachedDatabase, alias);
  }
}

class ReminderRuleRow extends DataClass implements Insertable<ReminderRuleRow> {
  final String id;
  final String projectId;
  final bool enabled;
  final String localTime;
  final String timezone;
  final int leadDays;
  final int notificationId;
  const ReminderRuleRow({
    required this.id,
    required this.projectId,
    required this.enabled,
    required this.localTime,
    required this.timezone,
    required this.leadDays,
    required this.notificationId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['enabled'] = Variable<bool>(enabled);
    map['local_time'] = Variable<String>(localTime);
    map['timezone'] = Variable<String>(timezone);
    map['lead_days'] = Variable<int>(leadDays);
    map['notification_id'] = Variable<int>(notificationId);
    return map;
  }

  ReminderRulesCompanion toCompanion(bool nullToAbsent) {
    return ReminderRulesCompanion(
      id: Value(id),
      projectId: Value(projectId),
      enabled: Value(enabled),
      localTime: Value(localTime),
      timezone: Value(timezone),
      leadDays: Value(leadDays),
      notificationId: Value(notificationId),
    );
  }

  factory ReminderRuleRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderRuleRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      localTime: serializer.fromJson<String>(json['localTime']),
      timezone: serializer.fromJson<String>(json['timezone']),
      leadDays: serializer.fromJson<int>(json['leadDays']),
      notificationId: serializer.fromJson<int>(json['notificationId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'enabled': serializer.toJson<bool>(enabled),
      'localTime': serializer.toJson<String>(localTime),
      'timezone': serializer.toJson<String>(timezone),
      'leadDays': serializer.toJson<int>(leadDays),
      'notificationId': serializer.toJson<int>(notificationId),
    };
  }

  ReminderRuleRow copyWith({
    String? id,
    String? projectId,
    bool? enabled,
    String? localTime,
    String? timezone,
    int? leadDays,
    int? notificationId,
  }) => ReminderRuleRow(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    enabled: enabled ?? this.enabled,
    localTime: localTime ?? this.localTime,
    timezone: timezone ?? this.timezone,
    leadDays: leadDays ?? this.leadDays,
    notificationId: notificationId ?? this.notificationId,
  );
  ReminderRuleRow copyWithCompanion(ReminderRulesCompanion data) {
    return ReminderRuleRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      localTime: data.localTime.present ? data.localTime.value : this.localTime,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      leadDays: data.leadDays.present ? data.leadDays.value : this.leadDays,
      notificationId: data.notificationId.present ? data.notificationId.value : this.notificationId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderRuleRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('enabled: $enabled, ')
          ..write('localTime: $localTime, ')
          ..write('timezone: $timezone, ')
          ..write('leadDays: $leadDays, ')
          ..write('notificationId: $notificationId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, enabled, localTime, timezone, leadDays, notificationId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderRuleRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.enabled == this.enabled &&
          other.localTime == this.localTime &&
          other.timezone == this.timezone &&
          other.leadDays == this.leadDays &&
          other.notificationId == this.notificationId);
}

class ReminderRulesCompanion extends UpdateCompanion<ReminderRuleRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<bool> enabled;
  final Value<String> localTime;
  final Value<String> timezone;
  final Value<int> leadDays;
  final Value<int> notificationId;
  final Value<int> rowid;
  const ReminderRulesCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.enabled = const Value.absent(),
    this.localTime = const Value.absent(),
    this.timezone = const Value.absent(),
    this.leadDays = const Value.absent(),
    this.notificationId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReminderRulesCompanion.insert({
    required String id,
    required String projectId,
    required bool enabled,
    required String localTime,
    required String timezone,
    this.leadDays = const Value.absent(),
    required int notificationId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       enabled = Value(enabled),
       localTime = Value(localTime),
       timezone = Value(timezone),
       notificationId = Value(notificationId);
  static Insertable<ReminderRuleRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<bool>? enabled,
    Expression<String>? localTime,
    Expression<String>? timezone,
    Expression<int>? leadDays,
    Expression<int>? notificationId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (enabled != null) 'enabled': enabled,
      if (localTime != null) 'local_time': localTime,
      if (timezone != null) 'timezone': timezone,
      if (leadDays != null) 'lead_days': leadDays,
      if (notificationId != null) 'notification_id': notificationId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReminderRulesCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<bool>? enabled,
    Value<String>? localTime,
    Value<String>? timezone,
    Value<int>? leadDays,
    Value<int>? notificationId,
    Value<int>? rowid,
  }) {
    return ReminderRulesCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      enabled: enabled ?? this.enabled,
      localTime: localTime ?? this.localTime,
      timezone: timezone ?? this.timezone,
      leadDays: leadDays ?? this.leadDays,
      notificationId: notificationId ?? this.notificationId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (localTime.present) {
      map['local_time'] = Variable<String>(localTime.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (leadDays.present) {
      map['lead_days'] = Variable<int>(leadDays.value);
    }
    if (notificationId.present) {
      map['notification_id'] = Variable<int>(notificationId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReminderRulesCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('enabled: $enabled, ')
          ..write('localTime: $localTime, ')
          ..write('timezone: $timezone, ')
          ..write('leadDays: $leadDays, ')
          ..write('notificationId: $notificationId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MilestoneEventsTable extends MilestoneEvents with TableInfo<$MilestoneEventsTable, MilestoneRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MilestoneEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _projectIdMeta = const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES projects (id) ON DELETE RESTRICT'),
  );
  static const VerificationMeta _thresholdMeta = const VerificationMeta('threshold');
  @override
  late final GeneratedColumn<int> threshold = GeneratedColumn<int>(
    'threshold',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _awardedAtMeta = const VerificationMeta('awardedAt');
  @override
  late final GeneratedColumn<int> awardedAt = GeneratedColumn<int>(
    'awarded_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _celebratedMeta = const VerificationMeta('celebrated');
  @override
  late final GeneratedColumn<bool> celebrated = GeneratedColumn<bool>(
    'celebrated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("celebrated" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [projectId, threshold, awardedAt, celebrated];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'milestone_events';
  @override
  VerificationContext validateIntegrity(Insertable<MilestoneRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta, projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('threshold')) {
      context.handle(_thresholdMeta, threshold.isAcceptableOrUnknown(data['threshold']!, _thresholdMeta));
    } else if (isInserting) {
      context.missing(_thresholdMeta);
    }
    if (data.containsKey('awarded_at')) {
      context.handle(_awardedAtMeta, awardedAt.isAcceptableOrUnknown(data['awarded_at']!, _awardedAtMeta));
    } else if (isInserting) {
      context.missing(_awardedAtMeta);
    }
    if (data.containsKey('celebrated')) {
      context.handle(_celebratedMeta, celebrated.isAcceptableOrUnknown(data['celebrated']!, _celebratedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {projectId, threshold};
  @override
  MilestoneRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MilestoneRow(
      projectId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      threshold: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}threshold'])!,
      awardedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}awarded_at'])!,
      celebrated: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}celebrated'])!,
    );
  }

  @override
  $MilestoneEventsTable createAlias(String alias) {
    return $MilestoneEventsTable(attachedDatabase, alias);
  }
}

class MilestoneRow extends DataClass implements Insertable<MilestoneRow> {
  final String projectId;
  final int threshold;
  final int awardedAt;

  /// 0 = palier marqué sans célébration (ex. déjà franchi à la création).
  final bool celebrated;
  const MilestoneRow({
    required this.projectId,
    required this.threshold,
    required this.awardedAt,
    required this.celebrated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['project_id'] = Variable<String>(projectId);
    map['threshold'] = Variable<int>(threshold);
    map['awarded_at'] = Variable<int>(awardedAt);
    map['celebrated'] = Variable<bool>(celebrated);
    return map;
  }

  MilestoneEventsCompanion toCompanion(bool nullToAbsent) {
    return MilestoneEventsCompanion(
      projectId: Value(projectId),
      threshold: Value(threshold),
      awardedAt: Value(awardedAt),
      celebrated: Value(celebrated),
    );
  }

  factory MilestoneRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MilestoneRow(
      projectId: serializer.fromJson<String>(json['projectId']),
      threshold: serializer.fromJson<int>(json['threshold']),
      awardedAt: serializer.fromJson<int>(json['awardedAt']),
      celebrated: serializer.fromJson<bool>(json['celebrated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'projectId': serializer.toJson<String>(projectId),
      'threshold': serializer.toJson<int>(threshold),
      'awardedAt': serializer.toJson<int>(awardedAt),
      'celebrated': serializer.toJson<bool>(celebrated),
    };
  }

  MilestoneRow copyWith({String? projectId, int? threshold, int? awardedAt, bool? celebrated}) => MilestoneRow(
    projectId: projectId ?? this.projectId,
    threshold: threshold ?? this.threshold,
    awardedAt: awardedAt ?? this.awardedAt,
    celebrated: celebrated ?? this.celebrated,
  );
  MilestoneRow copyWithCompanion(MilestoneEventsCompanion data) {
    return MilestoneRow(
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      threshold: data.threshold.present ? data.threshold.value : this.threshold,
      awardedAt: data.awardedAt.present ? data.awardedAt.value : this.awardedAt,
      celebrated: data.celebrated.present ? data.celebrated.value : this.celebrated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MilestoneRow(')
          ..write('projectId: $projectId, ')
          ..write('threshold: $threshold, ')
          ..write('awardedAt: $awardedAt, ')
          ..write('celebrated: $celebrated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(projectId, threshold, awardedAt, celebrated);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MilestoneRow &&
          other.projectId == this.projectId &&
          other.threshold == this.threshold &&
          other.awardedAt == this.awardedAt &&
          other.celebrated == this.celebrated);
}

class MilestoneEventsCompanion extends UpdateCompanion<MilestoneRow> {
  final Value<String> projectId;
  final Value<int> threshold;
  final Value<int> awardedAt;
  final Value<bool> celebrated;
  final Value<int> rowid;
  const MilestoneEventsCompanion({
    this.projectId = const Value.absent(),
    this.threshold = const Value.absent(),
    this.awardedAt = const Value.absent(),
    this.celebrated = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MilestoneEventsCompanion.insert({
    required String projectId,
    required int threshold,
    required int awardedAt,
    this.celebrated = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : projectId = Value(projectId),
       threshold = Value(threshold),
       awardedAt = Value(awardedAt);
  static Insertable<MilestoneRow> custom({
    Expression<String>? projectId,
    Expression<int>? threshold,
    Expression<int>? awardedAt,
    Expression<bool>? celebrated,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (projectId != null) 'project_id': projectId,
      if (threshold != null) 'threshold': threshold,
      if (awardedAt != null) 'awarded_at': awardedAt,
      if (celebrated != null) 'celebrated': celebrated,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MilestoneEventsCompanion copyWith({
    Value<String>? projectId,
    Value<int>? threshold,
    Value<int>? awardedAt,
    Value<bool>? celebrated,
    Value<int>? rowid,
  }) {
    return MilestoneEventsCompanion(
      projectId: projectId ?? this.projectId,
      threshold: threshold ?? this.threshold,
      awardedAt: awardedAt ?? this.awardedAt,
      celebrated: celebrated ?? this.celebrated,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (threshold.present) {
      map['threshold'] = Variable<int>(threshold.value);
    }
    if (awardedAt.present) {
      map['awarded_at'] = Variable<int>(awardedAt.value);
    }
    if (celebrated.present) {
      map['celebrated'] = Variable<bool>(celebrated.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MilestoneEventsCompanion(')
          ..write('projectId: $projectId, ')
          ..write('threshold: $threshold, ')
          ..write('awardedAt: $awardedAt, ')
          ..write('celebrated: $celebrated, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InboxItemsTable extends InboxItems with TableInfo<$InboxItemsTable, InboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InboxItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES projects (id) ON DELETE RESTRICT'),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta('dueDate');
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
    'due_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  @override
  late final GeneratedColumn<int> readAt = GeneratedColumn<int>(
    'read_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, projectId, kind, dueDate, createdAt, readAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inbox_items';
  @override
  VerificationContext validateIntegrity(Insertable<InboxRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta, projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(_dueDateMeta, dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta));
    } else if (isInserting) {
      context.missing(_dueDateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('read_at')) {
      context.handle(_readAtMeta, readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InboxRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      projectId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      dueDate: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}due_date'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      readAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}read_at']),
    );
  }

  @override
  $InboxItemsTable createAlias(String alias) {
    return $InboxItemsTable(attachedDatabase, alias);
  }
}

class InboxRow extends DataClass implements Insertable<InboxRow> {
  final String id;
  final String projectId;
  final String kind;
  final String dueDate;
  final int createdAt;
  final int? readAt;
  const InboxRow({
    required this.id,
    required this.projectId,
    required this.kind,
    required this.dueDate,
    required this.createdAt,
    this.readAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['kind'] = Variable<String>(kind);
    map['due_date'] = Variable<String>(dueDate);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || readAt != null) {
      map['read_at'] = Variable<int>(readAt);
    }
    return map;
  }

  InboxItemsCompanion toCompanion(bool nullToAbsent) {
    return InboxItemsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      kind: Value(kind),
      dueDate: Value(dueDate),
      createdAt: Value(createdAt),
      readAt: readAt == null && nullToAbsent ? const Value.absent() : Value(readAt),
    );
  }

  factory InboxRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InboxRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      kind: serializer.fromJson<String>(json['kind']),
      dueDate: serializer.fromJson<String>(json['dueDate']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      readAt: serializer.fromJson<int?>(json['readAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'kind': serializer.toJson<String>(kind),
      'dueDate': serializer.toJson<String>(dueDate),
      'createdAt': serializer.toJson<int>(createdAt),
      'readAt': serializer.toJson<int?>(readAt),
    };
  }

  InboxRow copyWith({
    String? id,
    String? projectId,
    String? kind,
    String? dueDate,
    int? createdAt,
    Value<int?> readAt = const Value.absent(),
  }) => InboxRow(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    kind: kind ?? this.kind,
    dueDate: dueDate ?? this.dueDate,
    createdAt: createdAt ?? this.createdAt,
    readAt: readAt.present ? readAt.value : this.readAt,
  );
  InboxRow copyWithCompanion(InboxItemsCompanion data) {
    return InboxRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      kind: data.kind.present ? data.kind.value : this.kind,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InboxRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('kind: $kind, ')
          ..write('dueDate: $dueDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('readAt: $readAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, kind, dueDate, createdAt, readAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InboxRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.kind == this.kind &&
          other.dueDate == this.dueDate &&
          other.createdAt == this.createdAt &&
          other.readAt == this.readAt);
}

class InboxItemsCompanion extends UpdateCompanion<InboxRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> kind;
  final Value<String> dueDate;
  final Value<int> createdAt;
  final Value<int?> readAt;
  final Value<int> rowid;
  const InboxItemsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.kind = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.readAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InboxItemsCompanion.insert({
    required String id,
    required String projectId,
    required String kind,
    required String dueDate,
    required int createdAt,
    this.readAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       kind = Value(kind),
       dueDate = Value(dueDate),
       createdAt = Value(createdAt);
  static Insertable<InboxRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? kind,
    Expression<String>? dueDate,
    Expression<int>? createdAt,
    Expression<int>? readAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (kind != null) 'kind': kind,
      if (dueDate != null) 'due_date': dueDate,
      if (createdAt != null) 'created_at': createdAt,
      if (readAt != null) 'read_at': readAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InboxItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? kind,
    Value<String>? dueDate,
    Value<int>? createdAt,
    Value<int?>? readAt,
    Value<int>? rowid,
  }) {
    return InboxItemsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      kind: kind ?? this.kind,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<int>(readAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InboxItemsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('kind: $kind, ')
          ..write('dueDate: $dueDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('readAt: $readAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings with TableInfo<$AppSettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(Insertable<SettingRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(key: serializer.fromJson<String>(json['key']), value: serializer.fromJson<String>(json['value']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'key': serializer.toJson<String>(key), 'value': serializer.toJson<String>(value)};
  }

  SettingRow copyWith({String? key, String? value}) => SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(AppSettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is SettingRow && other.key == this.key && other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({required String key, required String value, this.rowid = const Value.absent()})
    : key = Value(key),
      value = Value(value);
  static Insertable<SettingRow> custom({Expression<String>? key, Expression<String>? value, Expression<int>? rowid}) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return AppSettingsCompanion(key: key ?? this.key, value: value ?? this.value, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BudgetsTable extends Budgets with TableInfo<$BudgetsTable, BudgetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<String> month = GeneratedColumn<String>(
    'month',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 7, maxTextLength: 7),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 3, maxTextLength: 3),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _availableMinorMeta = const VerificationMeta('availableMinor');
  @override
  late final GeneratedColumn<int> availableMinor = GeneratedColumn<int>(
    'available_minor',
    aliasedName,
    false,
    check: () => ComparableExpr(availableMinor).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _incomeMinorMeta = const VerificationMeta('incomeMinor');
  @override
  late final GeneratedColumn<int> incomeMinor = GeneratedColumn<int>(
    'income_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _essentialsMinorMeta = const VerificationMeta('essentialsMinor');
  @override
  late final GeneratedColumn<int> essentialsMinor = GeneratedColumn<int>(
    'essentials_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [month, currency, availableMinor, incomeMinor, essentialsMinor, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budgets';
  @override
  VerificationContext validateIntegrity(Insertable<BudgetRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('month')) {
      context.handle(_monthMeta, month.isAcceptableOrUnknown(data['month']!, _monthMeta));
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta, currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('available_minor')) {
      context.handle(
        _availableMinorMeta,
        availableMinor.isAcceptableOrUnknown(data['available_minor']!, _availableMinorMeta),
      );
    } else if (isInserting) {
      context.missing(_availableMinorMeta);
    }
    if (data.containsKey('income_minor')) {
      context.handle(_incomeMinorMeta, incomeMinor.isAcceptableOrUnknown(data['income_minor']!, _incomeMinorMeta));
    }
    if (data.containsKey('essentials_minor')) {
      context.handle(
        _essentialsMinorMeta,
        essentialsMinor.isAcceptableOrUnknown(data['essentials_minor']!, _essentialsMinorMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {month};
  @override
  BudgetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetRow(
      month: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}month'])!,
      currency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      availableMinor: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}available_minor'])!,
      incomeMinor: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}income_minor']),
      essentialsMinor: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}essentials_minor']),
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $BudgetsTable createAlias(String alias) {
    return $BudgetsTable(attachedDatabase, alias);
  }
}

class BudgetRow extends DataClass implements Insertable<BudgetRow> {
  final String month;
  final String currency;

  /// Disponible pour épargner après les dépenses essentielles (déclaré ou calculé).
  final int availableMinor;

  /// Facultatifs : revenus et dépenses essentielles saisis pour calculer le disponible.
  final int? incomeMinor;
  final int? essentialsMinor;
  final int updatedAt;
  const BudgetRow({
    required this.month,
    required this.currency,
    required this.availableMinor,
    this.incomeMinor,
    this.essentialsMinor,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['month'] = Variable<String>(month);
    map['currency'] = Variable<String>(currency);
    map['available_minor'] = Variable<int>(availableMinor);
    if (!nullToAbsent || incomeMinor != null) {
      map['income_minor'] = Variable<int>(incomeMinor);
    }
    if (!nullToAbsent || essentialsMinor != null) {
      map['essentials_minor'] = Variable<int>(essentialsMinor);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  BudgetsCompanion toCompanion(bool nullToAbsent) {
    return BudgetsCompanion(
      month: Value(month),
      currency: Value(currency),
      availableMinor: Value(availableMinor),
      incomeMinor: incomeMinor == null && nullToAbsent ? const Value.absent() : Value(incomeMinor),
      essentialsMinor: essentialsMinor == null && nullToAbsent ? const Value.absent() : Value(essentialsMinor),
      updatedAt: Value(updatedAt),
    );
  }

  factory BudgetRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetRow(
      month: serializer.fromJson<String>(json['month']),
      currency: serializer.fromJson<String>(json['currency']),
      availableMinor: serializer.fromJson<int>(json['availableMinor']),
      incomeMinor: serializer.fromJson<int?>(json['incomeMinor']),
      essentialsMinor: serializer.fromJson<int?>(json['essentialsMinor']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'month': serializer.toJson<String>(month),
      'currency': serializer.toJson<String>(currency),
      'availableMinor': serializer.toJson<int>(availableMinor),
      'incomeMinor': serializer.toJson<int?>(incomeMinor),
      'essentialsMinor': serializer.toJson<int?>(essentialsMinor),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  BudgetRow copyWith({
    String? month,
    String? currency,
    int? availableMinor,
    Value<int?> incomeMinor = const Value.absent(),
    Value<int?> essentialsMinor = const Value.absent(),
    int? updatedAt,
  }) => BudgetRow(
    month: month ?? this.month,
    currency: currency ?? this.currency,
    availableMinor: availableMinor ?? this.availableMinor,
    incomeMinor: incomeMinor.present ? incomeMinor.value : this.incomeMinor,
    essentialsMinor: essentialsMinor.present ? essentialsMinor.value : this.essentialsMinor,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BudgetRow copyWithCompanion(BudgetsCompanion data) {
    return BudgetRow(
      month: data.month.present ? data.month.value : this.month,
      currency: data.currency.present ? data.currency.value : this.currency,
      availableMinor: data.availableMinor.present ? data.availableMinor.value : this.availableMinor,
      incomeMinor: data.incomeMinor.present ? data.incomeMinor.value : this.incomeMinor,
      essentialsMinor: data.essentialsMinor.present ? data.essentialsMinor.value : this.essentialsMinor,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetRow(')
          ..write('month: $month, ')
          ..write('currency: $currency, ')
          ..write('availableMinor: $availableMinor, ')
          ..write('incomeMinor: $incomeMinor, ')
          ..write('essentialsMinor: $essentialsMinor, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(month, currency, availableMinor, incomeMinor, essentialsMinor, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetRow &&
          other.month == this.month &&
          other.currency == this.currency &&
          other.availableMinor == this.availableMinor &&
          other.incomeMinor == this.incomeMinor &&
          other.essentialsMinor == this.essentialsMinor &&
          other.updatedAt == this.updatedAt);
}

class BudgetsCompanion extends UpdateCompanion<BudgetRow> {
  final Value<String> month;
  final Value<String> currency;
  final Value<int> availableMinor;
  final Value<int?> incomeMinor;
  final Value<int?> essentialsMinor;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const BudgetsCompanion({
    this.month = const Value.absent(),
    this.currency = const Value.absent(),
    this.availableMinor = const Value.absent(),
    this.incomeMinor = const Value.absent(),
    this.essentialsMinor = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BudgetsCompanion.insert({
    required String month,
    required String currency,
    required int availableMinor,
    this.incomeMinor = const Value.absent(),
    this.essentialsMinor = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : month = Value(month),
       currency = Value(currency),
       availableMinor = Value(availableMinor),
       updatedAt = Value(updatedAt);
  static Insertable<BudgetRow> custom({
    Expression<String>? month,
    Expression<String>? currency,
    Expression<int>? availableMinor,
    Expression<int>? incomeMinor,
    Expression<int>? essentialsMinor,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (month != null) 'month': month,
      if (currency != null) 'currency': currency,
      if (availableMinor != null) 'available_minor': availableMinor,
      if (incomeMinor != null) 'income_minor': incomeMinor,
      if (essentialsMinor != null) 'essentials_minor': essentialsMinor,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BudgetsCompanion copyWith({
    Value<String>? month,
    Value<String>? currency,
    Value<int>? availableMinor,
    Value<int?>? incomeMinor,
    Value<int?>? essentialsMinor,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return BudgetsCompanion(
      month: month ?? this.month,
      currency: currency ?? this.currency,
      availableMinor: availableMinor ?? this.availableMinor,
      incomeMinor: incomeMinor ?? this.incomeMinor,
      essentialsMinor: essentialsMinor ?? this.essentialsMinor,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (month.present) {
      map['month'] = Variable<String>(month.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (availableMinor.present) {
      map['available_minor'] = Variable<int>(availableMinor.value);
    }
    if (incomeMinor.present) {
      map['income_minor'] = Variable<int>(incomeMinor.value);
    }
    if (essentialsMinor.present) {
      map['essentials_minor'] = Variable<int>(essentialsMinor.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetsCompanion(')
          ..write('month: $month, ')
          ..write('currency: $currency, ')
          ..write('availableMinor: $availableMinor, ')
          ..write('incomeMinor: $incomeMinor, ')
          ..write('essentialsMinor: $essentialsMinor, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BudgetAllocationsTable extends BudgetAllocations with TableInfo<$BudgetAllocationsTable, BudgetAllocationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetAllocationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<String> month = GeneratedColumn<String>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES budgets (month) ON DELETE CASCADE'),
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta('projectId');
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES projects (id) ON DELETE CASCADE'),
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta('amountMinor');
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    check: () => ComparableExpr(amountMinor).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [month, projectId, amountMinor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budget_allocations';
  @override
  VerificationContext validateIntegrity(Insertable<BudgetAllocationRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('month')) {
      context.handle(_monthMeta, month.isAcceptableOrUnknown(data['month']!, _monthMeta));
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(_projectIdMeta, projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta));
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(_amountMinorMeta, amountMinor.isAcceptableOrUnknown(data['amount_minor']!, _amountMinorMeta));
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {month, projectId};
  @override
  BudgetAllocationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetAllocationRow(
      month: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}month'])!,
      projectId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project_id'])!,
      amountMinor: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}amount_minor'])!,
    );
  }

  @override
  $BudgetAllocationsTable createAlias(String alias) {
    return $BudgetAllocationsTable(attachedDatabase, alias);
  }
}

class BudgetAllocationRow extends DataClass implements Insertable<BudgetAllocationRow> {
  final String month;
  final String projectId;
  final int amountMinor;
  const BudgetAllocationRow({required this.month, required this.projectId, required this.amountMinor});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['month'] = Variable<String>(month);
    map['project_id'] = Variable<String>(projectId);
    map['amount_minor'] = Variable<int>(amountMinor);
    return map;
  }

  BudgetAllocationsCompanion toCompanion(bool nullToAbsent) {
    return BudgetAllocationsCompanion(
      month: Value(month),
      projectId: Value(projectId),
      amountMinor: Value(amountMinor),
    );
  }

  factory BudgetAllocationRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetAllocationRow(
      month: serializer.fromJson<String>(json['month']),
      projectId: serializer.fromJson<String>(json['projectId']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'month': serializer.toJson<String>(month),
      'projectId': serializer.toJson<String>(projectId),
      'amountMinor': serializer.toJson<int>(amountMinor),
    };
  }

  BudgetAllocationRow copyWith({String? month, String? projectId, int? amountMinor}) => BudgetAllocationRow(
    month: month ?? this.month,
    projectId: projectId ?? this.projectId,
    amountMinor: amountMinor ?? this.amountMinor,
  );
  BudgetAllocationRow copyWithCompanion(BudgetAllocationsCompanion data) {
    return BudgetAllocationRow(
      month: data.month.present ? data.month.value : this.month,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      amountMinor: data.amountMinor.present ? data.amountMinor.value : this.amountMinor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetAllocationRow(')
          ..write('month: $month, ')
          ..write('projectId: $projectId, ')
          ..write('amountMinor: $amountMinor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(month, projectId, amountMinor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetAllocationRow &&
          other.month == this.month &&
          other.projectId == this.projectId &&
          other.amountMinor == this.amountMinor);
}

class BudgetAllocationsCompanion extends UpdateCompanion<BudgetAllocationRow> {
  final Value<String> month;
  final Value<String> projectId;
  final Value<int> amountMinor;
  final Value<int> rowid;
  const BudgetAllocationsCompanion({
    this.month = const Value.absent(),
    this.projectId = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BudgetAllocationsCompanion.insert({
    required String month,
    required String projectId,
    required int amountMinor,
    this.rowid = const Value.absent(),
  }) : month = Value(month),
       projectId = Value(projectId),
       amountMinor = Value(amountMinor);
  static Insertable<BudgetAllocationRow> custom({
    Expression<String>? month,
    Expression<String>? projectId,
    Expression<int>? amountMinor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (month != null) 'month': month,
      if (projectId != null) 'project_id': projectId,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BudgetAllocationsCompanion copyWith({
    Value<String>? month,
    Value<String>? projectId,
    Value<int>? amountMinor,
    Value<int>? rowid,
  }) {
    return BudgetAllocationsCompanion(
      month: month ?? this.month,
      projectId: projectId ?? this.projectId,
      amountMinor: amountMinor ?? this.amountMinor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (month.present) {
      map['month'] = Variable<String>(month.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetAllocationsCompanion(')
          ..write('month: $month, ')
          ..write('projectId: $projectId, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProjectsTable projects = $ProjectsTable(this);
  late final $PlanVersionsTable planVersions = $PlanVersionsTable(this);
  late final $InstallmentsTable installments = $InstallmentsTable(this);
  late final $LedgerEntriesTable ledgerEntries = $LedgerEntriesTable(this);
  late final $ReminderRulesTable reminderRules = $ReminderRulesTable(this);
  late final $MilestoneEventsTable milestoneEvents = $MilestoneEventsTable(this);
  late final $InboxItemsTable inboxItems = $InboxItemsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $BudgetsTable budgets = $BudgetsTable(this);
  late final $BudgetAllocationsTable budgetAllocations = $BudgetAllocationsTable(this);
  late final Index idxPlanProject = Index(
    'idx_plan_project',
    'CREATE UNIQUE INDEX idx_plan_project ON plan_versions (project_id, version)',
  );
  late final Index idxInstallmentsPlanDate = Index(
    'idx_installments_plan_date',
    'CREATE INDEX idx_installments_plan_date ON installments (plan_id, due_date)',
  );
  late final Index idxLedgerProjectDate = Index(
    'idx_ledger_project_date',
    'CREATE INDEX idx_ledger_project_date ON ledger_entries (project_id, effective_date)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    projects,
    planVersions,
    installments,
    ledgerEntries,
    reminderRules,
    milestoneEvents,
    inboxItems,
    appSettings,
    budgets,
    budgetAllocations,
    idxPlanProject,
    idxInstallmentsPlanDate,
    idxLedgerProjectDate,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName('budgets', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('budget_allocations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName('projects', limitUpdateKind: UpdateKind.delete),
      result: [TableUpdate('budget_allocations', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ProjectsTableCreateCompanionBuilder = ProjectsCompanion Function({
  required String id,
  required String name,
  required String category,
  required String illustration,
  Value<String?> note,
  required String currency,
  required int targetMinor,
  required int initialMinor,
  required String initialDate,
  required String priority,
  required String status,
  required int createdAt,
  required int updatedAt,
  Value<int?> pausedAt,
  Value<int?> archivedAt,
  Value<int> rowid,
});
typedef $$ProjectsTableUpdateCompanionBuilder = ProjectsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> category,
  Value<String> illustration,
  Value<String?> note,
  Value<String> currency,
  Value<int> targetMinor,
  Value<int> initialMinor,
  Value<String> initialDate,
  Value<String> priority,
  Value<String> status,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> pausedAt,
  Value<int?> archivedAt,
  Value<int> rowid,
});

final class $$ProjectsTableReferences extends BaseReferences<_$AppDatabase, $ProjectsTable, ProjectRow> {
  $$ProjectsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PlanVersionsTable, List<PlanVersionRow>> _planVersionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.planVersions, aliasName: 'projects__id__plan_versions__project_id');

  $$PlanVersionsTableProcessedTableManager get planVersionsRefs {
    final manager = $$PlanVersionsTableTableManager(
      $_db,
      $_db.planVersions,
    ).filter((f) => f.projectId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_planVersionsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$LedgerEntriesTable, List<LedgerRow>> _ledgerEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.ledgerEntries, aliasName: 'projects__id__ledger_entries__project_id');

  $$LedgerEntriesTableProcessedTableManager get ledgerEntriesRefs {
    final manager = $$LedgerEntriesTableTableManager(
      $_db,
      $_db.ledgerEntries,
    ).filter((f) => f.projectId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_ledgerEntriesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ReminderRulesTable, List<ReminderRuleRow>> _reminderRulesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.reminderRules, aliasName: 'projects__id__reminder_rules__project_id');

  $$ReminderRulesTableProcessedTableManager get reminderRulesRefs {
    final manager = $$ReminderRulesTableTableManager(
      $_db,
      $_db.reminderRules,
    ).filter((f) => f.projectId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_reminderRulesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$MilestoneEventsTable, List<MilestoneRow>> _milestoneEventsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.milestoneEvents, aliasName: 'projects__id__milestone_events__project_id');

  $$MilestoneEventsTableProcessedTableManager get milestoneEventsRefs {
    final manager = $$MilestoneEventsTableTableManager(
      $_db,
      $_db.milestoneEvents,
    ).filter((f) => f.projectId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_milestoneEventsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$InboxItemsTable, List<InboxRow>> _inboxItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.inboxItems, aliasName: 'projects__id__inbox_items__project_id');

  $$InboxItemsTableProcessedTableManager get inboxItemsRefs {
    final manager = $$InboxItemsTableTableManager(
      $_db,
      $_db.inboxItems,
    ).filter((f) => f.projectId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_inboxItemsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$BudgetAllocationsTable, List<BudgetAllocationRow>> _budgetAllocationsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(db.budgetAllocations, aliasName: 'projects__id__budget_allocations__project_id');

  $$BudgetAllocationsTableProcessedTableManager get budgetAllocationsRefs {
    final manager = $$BudgetAllocationsTableTableManager(
      $_db,
      $_db.budgetAllocations,
    ).filter((f) => f.projectId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_budgetAllocationsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ProjectsTableFilterComposer extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get illustration =>
      $composableBuilder(column: $table.illustration, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get targetMinor =>
      $composableBuilder(column: $table.targetMinor, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get initialMinor =>
      $composableBuilder(column: $table.initialMinor, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get initialDate =>
      $composableBuilder(column: $table.initialDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pausedAt =>
      $composableBuilder(column: $table.pausedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get archivedAt =>
      $composableBuilder(column: $table.archivedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> planVersionsRefs(Expression<bool> Function($$PlanVersionsTableFilterComposer f) f) {
    final $$PlanVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planVersions,
      getReferencedColumn: (t) => t.projectId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PlanVersionsTableFilterComposer(
            $db: $db,
            $table: $db.planVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ledgerEntriesRefs(Expression<bool> Function($$LedgerEntriesTableFilterComposer f) f) {
    final $$LedgerEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ledgerEntries,
      getReferencedColumn: (t) => t.projectId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LedgerEntriesTableFilterComposer(
            $db: $db,
            $table: $db.ledgerEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reminderRulesRefs(Expression<bool> Function($$ReminderRulesTableFilterComposer f) f) {
    final $$ReminderRulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminderRules,
      getReferencedColumn: (t) => t.projectId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ReminderRulesTableFilterComposer(
            $db: $db,
            $table: $db.reminderRules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> milestoneEventsRefs(Expression<bool> Function($$MilestoneEventsTableFilterComposer f) f) {
    final $$MilestoneEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.milestoneEvents,
      getReferencedColumn: (t) => t.projectId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MilestoneEventsTableFilterComposer(
            $db: $db,
            $table: $db.milestoneEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> inboxItemsRefs(Expression<bool> Function($$InboxItemsTableFilterComposer f) f) {
    final $$InboxItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inboxItems,
      getReferencedColumn: (t) => t.projectId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$InboxItemsTableFilterComposer(
            $db: $db,
            $table: $db.inboxItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> budgetAllocationsRefs(Expression<bool> Function($$BudgetAllocationsTableFilterComposer f) f) {
    final $$BudgetAllocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.budgetAllocations,
      getReferencedColumn: (t) => t.projectId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$BudgetAllocationsTableFilterComposer(
            $db: $db,
            $table: $db.budgetAllocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProjectsTableOrderingComposer extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get illustration =>
      $composableBuilder(column: $table.illustration, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get targetMinor =>
      $composableBuilder(column: $table.targetMinor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get initialMinor =>
      $composableBuilder(column: $table.initialMinor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get initialDate =>
      $composableBuilder(column: $table.initialDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pausedAt =>
      $composableBuilder(column: $table.pausedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get archivedAt =>
      $composableBuilder(column: $table.archivedAt, builder: (column) => ColumnOrderings(column));
}

class $$ProjectsTableAnnotationComposer extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category => $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get illustration =>
      $composableBuilder(column: $table.illustration, builder: (column) => column);

  GeneratedColumn<String> get note => $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get currency => $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get targetMinor => $composableBuilder(column: $table.targetMinor, builder: (column) => column);

  GeneratedColumn<int> get initialMinor => $composableBuilder(column: $table.initialMinor, builder: (column) => column);

  GeneratedColumn<String> get initialDate =>
      $composableBuilder(column: $table.initialDate, builder: (column) => column);

  GeneratedColumn<String> get priority => $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get status => $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get pausedAt => $composableBuilder(column: $table.pausedAt, builder: (column) => column);

  GeneratedColumn<int> get archivedAt => $composableBuilder(column: $table.archivedAt, builder: (column) => column);

  Expression<T> planVersionsRefs<T extends Object>(Expression<T> Function($$PlanVersionsTableAnnotationComposer a) f) {
    final $$PlanVersionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planVersions,
      getReferencedColumn: (t) => t.projectId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PlanVersionsTableAnnotationComposer(
            $db: $db,
            $table: $db.planVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ledgerEntriesRefs<T extends Object>(
    Expression<T> Function($$LedgerEntriesTableAnnotationComposer a) f,
  ) {
    final $$LedgerEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ledgerEntries,
      getReferencedColumn: (t) => t.projectId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LedgerEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.ledgerEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> reminderRulesRefs<T extends Object>(
    Expression<T> Function($$ReminderRulesTableAnnotationComposer a) f,
  ) {
    final $$ReminderRulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminderRules,
      getReferencedColumn: (t) => t.projectId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ReminderRulesTableAnnotationComposer(
            $db: $db,
            $table: $db.reminderRules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> milestoneEventsRefs<T extends Object>(
    Expression<T> Function($$MilestoneEventsTableAnnotationComposer a) f,
  ) {
    final $$MilestoneEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.milestoneEvents,
      getReferencedColumn: (t) => t.projectId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MilestoneEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.milestoneEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> inboxItemsRefs<T extends Object>(Expression<T> Function($$InboxItemsTableAnnotationComposer a) f) {
    final $$InboxItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inboxItems,
      getReferencedColumn: (t) => t.projectId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$InboxItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.inboxItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> budgetAllocationsRefs<T extends Object>(
    Expression<T> Function($$BudgetAllocationsTableAnnotationComposer a) f,
  ) {
    final $$BudgetAllocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.budgetAllocations,
      getReferencedColumn: (t) => t.projectId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$BudgetAllocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.budgetAllocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProjectsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProjectsTable,
          ProjectRow,
          $$ProjectsTableFilterComposer,
          $$ProjectsTableOrderingComposer,
          $$ProjectsTableAnnotationComposer,
          $$ProjectsTableCreateCompanionBuilder,
          $$ProjectsTableUpdateCompanionBuilder,
          (ProjectRow, $$ProjectsTableReferences),
          ProjectRow,
          PrefetchHooks Function({
            bool planVersionsRefs,
            bool ledgerEntriesRefs,
            bool reminderRulesRefs,
            bool milestoneEventsRefs,
            bool inboxItemsRefs,
            bool budgetAllocationsRefs,
          })
        > {
  $$ProjectsTableTableManager(_$AppDatabase db, $ProjectsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ProjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ProjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ProjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> illustration = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> targetMinor = const Value.absent(),
                Value<int> initialMinor = const Value.absent(),
                Value<String> initialDate = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> pausedAt = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectsCompanion(
                id: id,
                name: name,
                category: category,
                illustration: illustration,
                note: note,
                currency: currency,
                targetMinor: targetMinor,
                initialMinor: initialMinor,
                initialDate: initialDate,
                priority: priority,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
                pausedAt: pausedAt,
                archivedAt: archivedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String category,
                required String illustration,
                Value<String?> note = const Value.absent(),
                required String currency,
                required int targetMinor,
                required int initialMinor,
                required String initialDate,
                required String priority,
                required String status,
                required int createdAt,
                required int updatedAt,
                Value<int?> pausedAt = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectsCompanion.insert(
                id: id,
                name: name,
                category: category,
                illustration: illustration,
                note: note,
                currency: currency,
                targetMinor: targetMinor,
                initialMinor: initialMinor,
                initialDate: initialDate,
                priority: priority,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
                pausedAt: pausedAt,
                archivedAt: archivedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$ProjectsTable, ProjectRow>(table), $$ProjectsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback:
              ({
                planVersionsRefs = false,
                ledgerEntriesRefs = false,
                reminderRulesRefs = false,
                milestoneEventsRefs = false,
                inboxItemsRefs = false,
                budgetAllocationsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (planVersionsRefs) db.planVersions,
                    if (ledgerEntriesRefs) db.ledgerEntries,
                    if (reminderRulesRefs) db.reminderRules,
                    if (milestoneEventsRefs) db.milestoneEvents,
                    if (inboxItemsRefs) db.inboxItems,
                    if (budgetAllocationsRefs) db.budgetAllocations,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (planVersionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProjectRow,
                          $ProjectsTable,
                          PlanVersionRow,
                          $PlanVersionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences._planVersionsRefsTable(db),
                          managerFromTypedResult: (p0) => $$ProjectsTableReferences(db, table, p0).planVersionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'project_id',
                          typedResults: items,
                        ),
                      if (ledgerEntriesRefs)
                        await $_getPrefetchedDataByColumns<ProjectRow, $ProjectsTable, LedgerRow, $LedgerEntriesTable>(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences._ledgerEntriesRefsTable(db),
                          managerFromTypedResult: (p0) => $$ProjectsTableReferences(db, table, p0).ledgerEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'project_id',
                          typedResults: items,
                        ),
                      if (reminderRulesRefs)
                        await $_getPrefetchedDataByColumns<
                          ProjectRow,
                          $ProjectsTable,
                          ReminderRuleRow,
                          $ReminderRulesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences._reminderRulesRefsTable(db),
                          managerFromTypedResult: (p0) => $$ProjectsTableReferences(db, table, p0).reminderRulesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'project_id',
                          typedResults: items,
                        ),
                      if (milestoneEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProjectRow,
                          $ProjectsTable,
                          MilestoneRow,
                          $MilestoneEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences._milestoneEventsRefsTable(db),
                          managerFromTypedResult: (p0) => $$ProjectsTableReferences(db, table, p0).milestoneEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'project_id',
                          typedResults: items,
                        ),
                      if (inboxItemsRefs)
                        await $_getPrefetchedDataByColumns<ProjectRow, $ProjectsTable, InboxRow, $InboxItemsTable>(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences._inboxItemsRefsTable(db),
                          managerFromTypedResult: (p0) => $$ProjectsTableReferences(db, table, p0).inboxItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'project_id',
                          typedResults: items,
                        ),
                      if (budgetAllocationsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProjectRow,
                          $ProjectsTable,
                          BudgetAllocationRow,
                          $BudgetAllocationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProjectsTableReferences._budgetAllocationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProjectsTableReferences(db, table, p0).budgetAllocationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'project_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProjectsTable,
      ProjectRow,
      $$ProjectsTableFilterComposer,
      $$ProjectsTableOrderingComposer,
      $$ProjectsTableAnnotationComposer,
      $$ProjectsTableCreateCompanionBuilder,
      $$ProjectsTableUpdateCompanionBuilder,
      (ProjectRow, $$ProjectsTableReferences),
      ProjectRow,
      PrefetchHooks Function({
        bool planVersionsRefs,
        bool ledgerEntriesRefs,
        bool reminderRulesRefs,
        bool milestoneEventsRefs,
        bool inboxItemsRefs,
        bool budgetAllocationsRefs,
      })
    >;
typedef $$PlanVersionsTableCreateCompanionBuilder = PlanVersionsCompanion Function({
  required String id,
  required String projectId,
  required int version,
  required String mode,
  required String strategy,
  required String frequency,
  required int anchorDay,
  required String startDate,
  Value<String?> firstDueDate,
  Value<String?> targetDate,
  required int amountMinor,
  required int baselineMinor,
  required String effectiveAt,
  required int createdAt,
  required String reason,
  Value<String?> rhythm,
  Value<int> rowid,
});
typedef $$PlanVersionsTableUpdateCompanionBuilder = PlanVersionsCompanion Function({
  Value<String> id,
  Value<String> projectId,
  Value<int> version,
  Value<String> mode,
  Value<String> strategy,
  Value<String> frequency,
  Value<int> anchorDay,
  Value<String> startDate,
  Value<String?> firstDueDate,
  Value<String?> targetDate,
  Value<int> amountMinor,
  Value<int> baselineMinor,
  Value<String> effectiveAt,
  Value<int> createdAt,
  Value<String> reason,
  Value<String?> rhythm,
  Value<int> rowid,
});

final class $$PlanVersionsTableReferences extends BaseReferences<_$AppDatabase, $PlanVersionsTable, PlanVersionRow> {
  $$PlanVersionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _projectIdTable(_$AppDatabase db) =>
      db.projects.createAlias('plan_versions__project_id__projects__id');

  $$ProjectsTableProcessedTableManager get projectId {
    final $_column = $_itemColumn<String>('project_id')!;

    final manager = $$ProjectsTableTableManager($_db, $_db.projects).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_projectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$InstallmentsTable, List<InstallmentRow>> _installmentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.installments, aliasName: 'plan_versions__id__installments__plan_id');

  $$InstallmentsTableProcessedTableManager get installmentsRefs {
    final manager = $$InstallmentsTableTableManager(
      $_db,
      $_db.installments,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_installmentsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$PlanVersionsTableFilterComposer extends Composer<_$AppDatabase, $PlanVersionsTable> {
  $$PlanVersionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mode => $composableBuilder(column: $table.mode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get strategy =>
      $composableBuilder(column: $table.strategy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get anchorDay =>
      $composableBuilder(column: $table.anchorDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get firstDueDate =>
      $composableBuilder(column: $table.firstDueDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get targetDate =>
      $composableBuilder(column: $table.targetDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountMinor =>
      $composableBuilder(column: $table.amountMinor, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get baselineMinor =>
      $composableBuilder(column: $table.baselineMinor, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get effectiveAt =>
      $composableBuilder(column: $table.effectiveAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rhythm =>
      $composableBuilder(column: $table.rhythm, builder: (column) => ColumnFilters(column));

  $$ProjectsTableFilterComposer get projectId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> installmentsRefs(Expression<bool> Function($$InstallmentsTableFilterComposer f) f) {
    final $$InstallmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.installments,
      getReferencedColumn: (t) => t.planId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$InstallmentsTableFilterComposer(
            $db: $db,
            $table: $db.installments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlanVersionsTableOrderingComposer extends Composer<_$AppDatabase, $PlanVersionsTable> {
  $$PlanVersionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get strategy =>
      $composableBuilder(column: $table.strategy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get anchorDay =>
      $composableBuilder(column: $table.anchorDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get firstDueDate =>
      $composableBuilder(column: $table.firstDueDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get targetDate =>
      $composableBuilder(column: $table.targetDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountMinor =>
      $composableBuilder(column: $table.amountMinor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get baselineMinor =>
      $composableBuilder(column: $table.baselineMinor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get effectiveAt =>
      $composableBuilder(column: $table.effectiveAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rhythm =>
      $composableBuilder(column: $table.rhythm, builder: (column) => ColumnOrderings(column));

  $$ProjectsTableOrderingComposer get projectId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanVersionsTableAnnotationComposer extends Composer<_$AppDatabase, $PlanVersionsTable> {
  $$PlanVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get version => $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get mode => $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get strategy => $composableBuilder(column: $table.strategy, builder: (column) => column);

  GeneratedColumn<String> get frequency => $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<int> get anchorDay => $composableBuilder(column: $table.anchorDay, builder: (column) => column);

  GeneratedColumn<String> get startDate => $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get firstDueDate =>
      $composableBuilder(column: $table.firstDueDate, builder: (column) => column);

  GeneratedColumn<String> get targetDate => $composableBuilder(column: $table.targetDate, builder: (column) => column);

  GeneratedColumn<int> get amountMinor => $composableBuilder(column: $table.amountMinor, builder: (column) => column);

  GeneratedColumn<int> get baselineMinor =>
      $composableBuilder(column: $table.baselineMinor, builder: (column) => column);

  GeneratedColumn<String> get effectiveAt =>
      $composableBuilder(column: $table.effectiveAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get reason => $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get rhythm => $composableBuilder(column: $table.rhythm, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get projectId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> installmentsRefs<T extends Object>(Expression<T> Function($$InstallmentsTableAnnotationComposer a) f) {
    final $$InstallmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.installments,
      getReferencedColumn: (t) => t.planId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$InstallmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.installments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlanVersionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanVersionsTable,
          PlanVersionRow,
          $$PlanVersionsTableFilterComposer,
          $$PlanVersionsTableOrderingComposer,
          $$PlanVersionsTableAnnotationComposer,
          $$PlanVersionsTableCreateCompanionBuilder,
          $$PlanVersionsTableUpdateCompanionBuilder,
          (PlanVersionRow, $$PlanVersionsTableReferences),
          PlanVersionRow,
          PrefetchHooks Function({bool projectId, bool installmentsRefs})
        > {
  $$PlanVersionsTableTableManager(_$AppDatabase db, $PlanVersionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$PlanVersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$PlanVersionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$PlanVersionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String> strategy = const Value.absent(),
                Value<String> frequency = const Value.absent(),
                Value<int> anchorDay = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String?> firstDueDate = const Value.absent(),
                Value<String?> targetDate = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<int> baselineMinor = const Value.absent(),
                Value<String> effectiveAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String?> rhythm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanVersionsCompanion(
                id: id,
                projectId: projectId,
                version: version,
                mode: mode,
                strategy: strategy,
                frequency: frequency,
                anchorDay: anchorDay,
                startDate: startDate,
                firstDueDate: firstDueDate,
                targetDate: targetDate,
                amountMinor: amountMinor,
                baselineMinor: baselineMinor,
                effectiveAt: effectiveAt,
                createdAt: createdAt,
                reason: reason,
                rhythm: rhythm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required int version,
                required String mode,
                required String strategy,
                required String frequency,
                required int anchorDay,
                required String startDate,
                Value<String?> firstDueDate = const Value.absent(),
                Value<String?> targetDate = const Value.absent(),
                required int amountMinor,
                required int baselineMinor,
                required String effectiveAt,
                required int createdAt,
                required String reason,
                Value<String?> rhythm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanVersionsCompanion.insert(
                id: id,
                projectId: projectId,
                version: version,
                mode: mode,
                strategy: strategy,
                frequency: frequency,
                anchorDay: anchorDay,
                startDate: startDate,
                firstDueDate: firstDueDate,
                targetDate: targetDate,
                amountMinor: amountMinor,
                baselineMinor: baselineMinor,
                effectiveAt: effectiveAt,
                createdAt: createdAt,
                reason: reason,
                rhythm: rhythm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanVersionsTable, PlanVersionRow>(table),
                  $$PlanVersionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({projectId = false, installmentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (installmentsRefs) db.installments],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (projectId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.projectId,
                        referencedTable: $$PlanVersionsTableReferences._projectIdTable(db),
                        referencedColumn: $$PlanVersionsTableReferences._projectIdTable(db).id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (installmentsRefs)
                    await $_getPrefetchedDataByColumns<
                      PlanVersionRow,
                      $PlanVersionsTable,
                      InstallmentRow,
                      $InstallmentsTable
                    >(
                      currentTable: table,
                      referencedTable: $$PlanVersionsTableReferences._installmentsRefsTable(db),
                      managerFromTypedResult: (p0) => $$PlanVersionsTableReferences(db, table, p0).installmentsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'plan_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PlanVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanVersionsTable,
      PlanVersionRow,
      $$PlanVersionsTableFilterComposer,
      $$PlanVersionsTableOrderingComposer,
      $$PlanVersionsTableAnnotationComposer,
      $$PlanVersionsTableCreateCompanionBuilder,
      $$PlanVersionsTableUpdateCompanionBuilder,
      (PlanVersionRow, $$PlanVersionsTableReferences),
      PlanVersionRow,
      PrefetchHooks Function({bool projectId, bool installmentsRefs})
    >;
typedef $$InstallmentsTableCreateCompanionBuilder = InstallmentsCompanion Function({
  required String id,
  required String planId,
  required String dueDate,
  required int plannedMinor,
  required int sequence,
  Value<int?> cancelledAt,
  Value<int> rowid,
});
typedef $$InstallmentsTableUpdateCompanionBuilder = InstallmentsCompanion Function({
  Value<String> id,
  Value<String> planId,
  Value<String> dueDate,
  Value<int> plannedMinor,
  Value<int> sequence,
  Value<int?> cancelledAt,
  Value<int> rowid,
});

final class $$InstallmentsTableReferences extends BaseReferences<_$AppDatabase, $InstallmentsTable, InstallmentRow> {
  $$InstallmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PlanVersionsTable _planIdTable(_$AppDatabase db) =>
      db.planVersions.createAlias('installments__plan_id__plan_versions__id');

  $$PlanVersionsTableProcessedTableManager get planId {
    final $_column = $_itemColumn<String>('plan_id')!;

    final manager = $$PlanVersionsTableTableManager($_db, $_db.planVersions).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$InstallmentsTableFilterComposer extends Composer<_$AppDatabase, $InstallmentsTable> {
  $$InstallmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get plannedMinor =>
      $composableBuilder(column: $table.plannedMinor, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cancelledAt =>
      $composableBuilder(column: $table.cancelledAt, builder: (column) => ColumnFilters(column));

  $$PlanVersionsTableFilterComposer get planId {
    final $$PlanVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.planVersions,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PlanVersionsTableFilterComposer(
            $db: $db,
            $table: $db.planVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InstallmentsTableOrderingComposer extends Composer<_$AppDatabase, $InstallmentsTable> {
  $$InstallmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get plannedMinor =>
      $composableBuilder(column: $table.plannedMinor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cancelledAt =>
      $composableBuilder(column: $table.cancelledAt, builder: (column) => ColumnOrderings(column));

  $$PlanVersionsTableOrderingComposer get planId {
    final $$PlanVersionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.planVersions,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PlanVersionsTableOrderingComposer(
            $db: $db,
            $table: $db.planVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InstallmentsTableAnnotationComposer extends Composer<_$AppDatabase, $InstallmentsTable> {
  $$InstallmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dueDate => $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<int> get plannedMinor => $composableBuilder(column: $table.plannedMinor, builder: (column) => column);

  GeneratedColumn<int> get sequence => $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<int> get cancelledAt => $composableBuilder(column: $table.cancelledAt, builder: (column) => column);

  $$PlanVersionsTableAnnotationComposer get planId {
    final $$PlanVersionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.planVersions,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PlanVersionsTableAnnotationComposer(
            $db: $db,
            $table: $db.planVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InstallmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InstallmentsTable,
          InstallmentRow,
          $$InstallmentsTableFilterComposer,
          $$InstallmentsTableOrderingComposer,
          $$InstallmentsTableAnnotationComposer,
          $$InstallmentsTableCreateCompanionBuilder,
          $$InstallmentsTableUpdateCompanionBuilder,
          (InstallmentRow, $$InstallmentsTableReferences),
          InstallmentRow,
          PrefetchHooks Function({bool planId})
        > {
  $$InstallmentsTableTableManager(_$AppDatabase db, $InstallmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$InstallmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$InstallmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$InstallmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> planId = const Value.absent(),
                Value<String> dueDate = const Value.absent(),
                Value<int> plannedMinor = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<int?> cancelledAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InstallmentsCompanion(
                id: id,
                planId: planId,
                dueDate: dueDate,
                plannedMinor: plannedMinor,
                sequence: sequence,
                cancelledAt: cancelledAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String planId,
                required String dueDate,
                required int plannedMinor,
                required int sequence,
                Value<int?> cancelledAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InstallmentsCompanion.insert(
                id: id,
                planId: planId,
                dueDate: dueDate,
                plannedMinor: plannedMinor,
                sequence: sequence,
                cancelledAt: cancelledAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InstallmentsTable, InstallmentRow>(table),
                  $$InstallmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({planId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (planId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.planId,
                        referencedTable: $$InstallmentsTableReferences._planIdTable(db),
                        referencedColumn: $$InstallmentsTableReferences._planIdTable(db).id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$InstallmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InstallmentsTable,
      InstallmentRow,
      $$InstallmentsTableFilterComposer,
      $$InstallmentsTableOrderingComposer,
      $$InstallmentsTableAnnotationComposer,
      $$InstallmentsTableCreateCompanionBuilder,
      $$InstallmentsTableUpdateCompanionBuilder,
      (InstallmentRow, $$InstallmentsTableReferences),
      InstallmentRow,
      PrefetchHooks Function({bool planId})
    >;
typedef $$LedgerEntriesTableCreateCompanionBuilder = LedgerEntriesCompanion Function({
  required String id,
  required String projectId,
  required String type,
  required int amountMinor,
  required String effectiveDate,
  Value<String> effectiveTime,
  required int createdAt,
  Value<String?> note,
  Value<String?> reversesId,
  required String idempotencyKey,
  Value<int> rowid,
});
typedef $$LedgerEntriesTableUpdateCompanionBuilder = LedgerEntriesCompanion Function({
  Value<String> id,
  Value<String> projectId,
  Value<String> type,
  Value<int> amountMinor,
  Value<String> effectiveDate,
  Value<String> effectiveTime,
  Value<int> createdAt,
  Value<String?> note,
  Value<String?> reversesId,
  Value<String> idempotencyKey,
  Value<int> rowid,
});

final class $$LedgerEntriesTableReferences extends BaseReferences<_$AppDatabase, $LedgerEntriesTable, LedgerRow> {
  $$LedgerEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _projectIdTable(_$AppDatabase db) =>
      db.projects.createAlias('ledger_entries__project_id__projects__id');

  $$ProjectsTableProcessedTableManager get projectId {
    final $_column = $_itemColumn<String>('project_id')!;

    final manager = $$ProjectsTableTableManager($_db, $_db.projects).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_projectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $LedgerEntriesTable _reversesIdTable(_$AppDatabase db) =>
      db.ledgerEntries.createAlias('ledger_entries__reverses_id__ledger_entries__id');

  $$LedgerEntriesTableProcessedTableManager? get reversesId {
    final $_column = $_itemColumn<String>('reverses_id');
    if ($_column == null) return null;
    final manager = $$LedgerEntriesTableTableManager($_db, $_db.ledgerEntries).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reversesIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$LedgerEntriesTableFilterComposer extends Composer<_$AppDatabase, $LedgerEntriesTable> {
  $$LedgerEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountMinor =>
      $composableBuilder(column: $table.amountMinor, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get effectiveDate =>
      $composableBuilder(column: $table.effectiveDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get effectiveTime =>
      $composableBuilder(column: $table.effectiveTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get idempotencyKey =>
      $composableBuilder(column: $table.idempotencyKey, builder: (column) => ColumnFilters(column));

  $$ProjectsTableFilterComposer get projectId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LedgerEntriesTableFilterComposer get reversesId {
    final $$LedgerEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reversesId,
      referencedTable: $db.ledgerEntries,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LedgerEntriesTableFilterComposer(
            $db: $db,
            $table: $db.ledgerEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LedgerEntriesTableOrderingComposer extends Composer<_$AppDatabase, $LedgerEntriesTable> {
  $$LedgerEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountMinor =>
      $composableBuilder(column: $table.amountMinor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get effectiveDate =>
      $composableBuilder(column: $table.effectiveDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get effectiveTime =>
      $composableBuilder(column: $table.effectiveTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get idempotencyKey =>
      $composableBuilder(column: $table.idempotencyKey, builder: (column) => ColumnOrderings(column));

  $$ProjectsTableOrderingComposer get projectId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LedgerEntriesTableOrderingComposer get reversesId {
    final $$LedgerEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reversesId,
      referencedTable: $db.ledgerEntries,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LedgerEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.ledgerEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LedgerEntriesTableAnnotationComposer extends Composer<_$AppDatabase, $LedgerEntriesTable> {
  $$LedgerEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type => $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get amountMinor => $composableBuilder(column: $table.amountMinor, builder: (column) => column);

  GeneratedColumn<String> get effectiveDate =>
      $composableBuilder(column: $table.effectiveDate, builder: (column) => column);

  GeneratedColumn<String> get effectiveTime =>
      $composableBuilder(column: $table.effectiveTime, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get note => $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey =>
      $composableBuilder(column: $table.idempotencyKey, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get projectId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LedgerEntriesTableAnnotationComposer get reversesId {
    final $$LedgerEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reversesId,
      referencedTable: $db.ledgerEntries,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LedgerEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.ledgerEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LedgerEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LedgerEntriesTable,
          LedgerRow,
          $$LedgerEntriesTableFilterComposer,
          $$LedgerEntriesTableOrderingComposer,
          $$LedgerEntriesTableAnnotationComposer,
          $$LedgerEntriesTableCreateCompanionBuilder,
          $$LedgerEntriesTableUpdateCompanionBuilder,
          (LedgerRow, $$LedgerEntriesTableReferences),
          LedgerRow,
          PrefetchHooks Function({bool projectId, bool reversesId})
        > {
  $$LedgerEntriesTableTableManager(_$AppDatabase db, $LedgerEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$LedgerEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$LedgerEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$LedgerEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<String> effectiveDate = const Value.absent(),
                Value<String> effectiveTime = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> reversesId = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LedgerEntriesCompanion(
                id: id,
                projectId: projectId,
                type: type,
                amountMinor: amountMinor,
                effectiveDate: effectiveDate,
                effectiveTime: effectiveTime,
                createdAt: createdAt,
                note: note,
                reversesId: reversesId,
                idempotencyKey: idempotencyKey,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String type,
                required int amountMinor,
                required String effectiveDate,
                Value<String> effectiveTime = const Value.absent(),
                required int createdAt,
                Value<String?> note = const Value.absent(),
                Value<String?> reversesId = const Value.absent(),
                required String idempotencyKey,
                Value<int> rowid = const Value.absent(),
              }) => LedgerEntriesCompanion.insert(
                id: id,
                projectId: projectId,
                type: type,
                amountMinor: amountMinor,
                effectiveDate: effectiveDate,
                effectiveTime: effectiveTime,
                createdAt: createdAt,
                note: note,
                reversesId: reversesId,
                idempotencyKey: idempotencyKey,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable<$LedgerEntriesTable, LedgerRow>(table), $$LedgerEntriesTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({projectId = false, reversesId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (projectId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.projectId,
                        referencedTable: $$LedgerEntriesTableReferences._projectIdTable(db),
                        referencedColumn: $$LedgerEntriesTableReferences._projectIdTable(db).id,
                      ) as T;
                    }
                    if (reversesId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.reversesId,
                        referencedTable: $$LedgerEntriesTableReferences._reversesIdTable(db),
                        referencedColumn: $$LedgerEntriesTableReferences._reversesIdTable(db).id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LedgerEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LedgerEntriesTable,
      LedgerRow,
      $$LedgerEntriesTableFilterComposer,
      $$LedgerEntriesTableOrderingComposer,
      $$LedgerEntriesTableAnnotationComposer,
      $$LedgerEntriesTableCreateCompanionBuilder,
      $$LedgerEntriesTableUpdateCompanionBuilder,
      (LedgerRow, $$LedgerEntriesTableReferences),
      LedgerRow,
      PrefetchHooks Function({bool projectId, bool reversesId})
    >;
typedef $$ReminderRulesTableCreateCompanionBuilder = ReminderRulesCompanion Function({
  required String id,
  required String projectId,
  required bool enabled,
  required String localTime,
  required String timezone,
  Value<int> leadDays,
  required int notificationId,
  Value<int> rowid,
});
typedef $$ReminderRulesTableUpdateCompanionBuilder = ReminderRulesCompanion Function({
  Value<String> id,
  Value<String> projectId,
  Value<bool> enabled,
  Value<String> localTime,
  Value<String> timezone,
  Value<int> leadDays,
  Value<int> notificationId,
  Value<int> rowid,
});

final class $$ReminderRulesTableReferences extends BaseReferences<_$AppDatabase, $ReminderRulesTable, ReminderRuleRow> {
  $$ReminderRulesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _projectIdTable(_$AppDatabase db) =>
      db.projects.createAlias('reminder_rules__project_id__projects__id');

  $$ProjectsTableProcessedTableManager get projectId {
    final $_column = $_itemColumn<String>('project_id')!;

    final manager = $$ProjectsTableTableManager($_db, $_db.projects).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_projectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ReminderRulesTableFilterComposer extends Composer<_$AppDatabase, $ReminderRulesTable> {
  $$ReminderRulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get localTime =>
      $composableBuilder(column: $table.localTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get leadDays =>
      $composableBuilder(column: $table.leadDays, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get notificationId =>
      $composableBuilder(column: $table.notificationId, builder: (column) => ColumnFilters(column));

  $$ProjectsTableFilterComposer get projectId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderRulesTableOrderingComposer extends Composer<_$AppDatabase, $ReminderRulesTable> {
  $$ReminderRulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get localTime =>
      $composableBuilder(column: $table.localTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get leadDays =>
      $composableBuilder(column: $table.leadDays, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get notificationId =>
      $composableBuilder(column: $table.notificationId, builder: (column) => ColumnOrderings(column));

  $$ProjectsTableOrderingComposer get projectId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderRulesTableAnnotationComposer extends Composer<_$AppDatabase, $ReminderRulesTable> {
  $$ReminderRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get enabled => $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get localTime => $composableBuilder(column: $table.localTime, builder: (column) => column);

  GeneratedColumn<String> get timezone => $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<int> get leadDays => $composableBuilder(column: $table.leadDays, builder: (column) => column);

  GeneratedColumn<int> get notificationId =>
      $composableBuilder(column: $table.notificationId, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get projectId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReminderRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReminderRulesTable,
          ReminderRuleRow,
          $$ReminderRulesTableFilterComposer,
          $$ReminderRulesTableOrderingComposer,
          $$ReminderRulesTableAnnotationComposer,
          $$ReminderRulesTableCreateCompanionBuilder,
          $$ReminderRulesTableUpdateCompanionBuilder,
          (ReminderRuleRow, $$ReminderRulesTableReferences),
          ReminderRuleRow,
          PrefetchHooks Function({bool projectId})
        > {
  $$ReminderRulesTableTableManager(_$AppDatabase db, $ReminderRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ReminderRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ReminderRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ReminderRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> localTime = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<int> leadDays = const Value.absent(),
                Value<int> notificationId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReminderRulesCompanion(
                id: id,
                projectId: projectId,
                enabled: enabled,
                localTime: localTime,
                timezone: timezone,
                leadDays: leadDays,
                notificationId: notificationId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required bool enabled,
                required String localTime,
                required String timezone,
                Value<int> leadDays = const Value.absent(),
                required int notificationId,
                Value<int> rowid = const Value.absent(),
              }) => ReminderRulesCompanion.insert(
                id: id,
                projectId: projectId,
                enabled: enabled,
                localTime: localTime,
                timezone: timezone,
                leadDays: leadDays,
                notificationId: notificationId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReminderRulesTable, ReminderRuleRow>(table),
                  $$ReminderRulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({projectId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (projectId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.projectId,
                        referencedTable: $$ReminderRulesTableReferences._projectIdTable(db),
                        referencedColumn: $$ReminderRulesTableReferences._projectIdTable(db).id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ReminderRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReminderRulesTable,
      ReminderRuleRow,
      $$ReminderRulesTableFilterComposer,
      $$ReminderRulesTableOrderingComposer,
      $$ReminderRulesTableAnnotationComposer,
      $$ReminderRulesTableCreateCompanionBuilder,
      $$ReminderRulesTableUpdateCompanionBuilder,
      (ReminderRuleRow, $$ReminderRulesTableReferences),
      ReminderRuleRow,
      PrefetchHooks Function({bool projectId})
    >;
typedef $$MilestoneEventsTableCreateCompanionBuilder = MilestoneEventsCompanion Function({
  required String projectId,
  required int threshold,
  required int awardedAt,
  Value<bool> celebrated,
  Value<int> rowid,
});
typedef $$MilestoneEventsTableUpdateCompanionBuilder = MilestoneEventsCompanion Function({
  Value<String> projectId,
  Value<int> threshold,
  Value<int> awardedAt,
  Value<bool> celebrated,
  Value<int> rowid,
});

final class $$MilestoneEventsTableReferences
    extends BaseReferences<_$AppDatabase, $MilestoneEventsTable, MilestoneRow> {
  $$MilestoneEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _projectIdTable(_$AppDatabase db) =>
      db.projects.createAlias('milestone_events__project_id__projects__id');

  $$ProjectsTableProcessedTableManager get projectId {
    final $_column = $_itemColumn<String>('project_id')!;

    final manager = $$ProjectsTableTableManager($_db, $_db.projects).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_projectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$MilestoneEventsTableFilterComposer extends Composer<_$AppDatabase, $MilestoneEventsTable> {
  $$MilestoneEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get threshold =>
      $composableBuilder(column: $table.threshold, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get awardedAt =>
      $composableBuilder(column: $table.awardedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get celebrated =>
      $composableBuilder(column: $table.celebrated, builder: (column) => ColumnFilters(column));

  $$ProjectsTableFilterComposer get projectId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MilestoneEventsTableOrderingComposer extends Composer<_$AppDatabase, $MilestoneEventsTable> {
  $$MilestoneEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get threshold =>
      $composableBuilder(column: $table.threshold, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get awardedAt =>
      $composableBuilder(column: $table.awardedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get celebrated =>
      $composableBuilder(column: $table.celebrated, builder: (column) => ColumnOrderings(column));

  $$ProjectsTableOrderingComposer get projectId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MilestoneEventsTableAnnotationComposer extends Composer<_$AppDatabase, $MilestoneEventsTable> {
  $$MilestoneEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get threshold => $composableBuilder(column: $table.threshold, builder: (column) => column);

  GeneratedColumn<int> get awardedAt => $composableBuilder(column: $table.awardedAt, builder: (column) => column);

  GeneratedColumn<bool> get celebrated => $composableBuilder(column: $table.celebrated, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get projectId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MilestoneEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MilestoneEventsTable,
          MilestoneRow,
          $$MilestoneEventsTableFilterComposer,
          $$MilestoneEventsTableOrderingComposer,
          $$MilestoneEventsTableAnnotationComposer,
          $$MilestoneEventsTableCreateCompanionBuilder,
          $$MilestoneEventsTableUpdateCompanionBuilder,
          (MilestoneRow, $$MilestoneEventsTableReferences),
          MilestoneRow,
          PrefetchHooks Function({bool projectId})
        > {
  $$MilestoneEventsTableTableManager(_$AppDatabase db, $MilestoneEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$MilestoneEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$MilestoneEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$MilestoneEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> projectId = const Value.absent(),
                Value<int> threshold = const Value.absent(),
                Value<int> awardedAt = const Value.absent(),
                Value<bool> celebrated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MilestoneEventsCompanion(
                projectId: projectId,
                threshold: threshold,
                awardedAt: awardedAt,
                celebrated: celebrated,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String projectId,
                required int threshold,
                required int awardedAt,
                Value<bool> celebrated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MilestoneEventsCompanion.insert(
                projectId: projectId,
                threshold: threshold,
                awardedAt: awardedAt,
                celebrated: celebrated,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MilestoneEventsTable, MilestoneRow>(table),
                  $$MilestoneEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({projectId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (projectId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.projectId,
                        referencedTable: $$MilestoneEventsTableReferences._projectIdTable(db),
                        referencedColumn: $$MilestoneEventsTableReferences._projectIdTable(db).id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MilestoneEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MilestoneEventsTable,
      MilestoneRow,
      $$MilestoneEventsTableFilterComposer,
      $$MilestoneEventsTableOrderingComposer,
      $$MilestoneEventsTableAnnotationComposer,
      $$MilestoneEventsTableCreateCompanionBuilder,
      $$MilestoneEventsTableUpdateCompanionBuilder,
      (MilestoneRow, $$MilestoneEventsTableReferences),
      MilestoneRow,
      PrefetchHooks Function({bool projectId})
    >;
typedef $$InboxItemsTableCreateCompanionBuilder = InboxItemsCompanion Function({
  required String id,
  required String projectId,
  required String kind,
  required String dueDate,
  required int createdAt,
  Value<int?> readAt,
  Value<int> rowid,
});
typedef $$InboxItemsTableUpdateCompanionBuilder = InboxItemsCompanion Function({
  Value<String> id,
  Value<String> projectId,
  Value<String> kind,
  Value<String> dueDate,
  Value<int> createdAt,
  Value<int?> readAt,
  Value<int> rowid,
});

final class $$InboxItemsTableReferences extends BaseReferences<_$AppDatabase, $InboxItemsTable, InboxRow> {
  $$InboxItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProjectsTable _projectIdTable(_$AppDatabase db) =>
      db.projects.createAlias('inbox_items__project_id__projects__id');

  $$ProjectsTableProcessedTableManager get projectId {
    final $_column = $_itemColumn<String>('project_id')!;

    final manager = $$ProjectsTableTableManager($_db, $_db.projects).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_projectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$InboxItemsTableFilterComposer extends Composer<_$AppDatabase, $InboxItemsTable> {
  $$InboxItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => ColumnFilters(column));

  $$ProjectsTableFilterComposer get projectId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InboxItemsTableOrderingComposer extends Composer<_$AppDatabase, $InboxItemsTable> {
  $$InboxItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => ColumnOrderings(column));

  $$ProjectsTableOrderingComposer get projectId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InboxItemsTableAnnotationComposer extends Composer<_$AppDatabase, $InboxItemsTable> {
  $$InboxItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get dueDate => $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get readAt => $composableBuilder(column: $table.readAt, builder: (column) => column);

  $$ProjectsTableAnnotationComposer get projectId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InboxItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InboxItemsTable,
          InboxRow,
          $$InboxItemsTableFilterComposer,
          $$InboxItemsTableOrderingComposer,
          $$InboxItemsTableAnnotationComposer,
          $$InboxItemsTableCreateCompanionBuilder,
          $$InboxItemsTableUpdateCompanionBuilder,
          (InboxRow, $$InboxItemsTableReferences),
          InboxRow,
          PrefetchHooks Function({bool projectId})
        > {
  $$InboxItemsTableTableManager(_$AppDatabase db, $InboxItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$InboxItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$InboxItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$InboxItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> dueDate = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> readAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InboxItemsCompanion(
                id: id,
                projectId: projectId,
                kind: kind,
                dueDate: dueDate,
                createdAt: createdAt,
                readAt: readAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String kind,
                required String dueDate,
                required int createdAt,
                Value<int?> readAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InboxItemsCompanion.insert(
                id: id,
                projectId: projectId,
                kind: kind,
                dueDate: dueDate,
                createdAt: createdAt,
                readAt: readAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$InboxItemsTable, InboxRow>(table), $$InboxItemsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({projectId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (projectId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.projectId,
                        referencedTable: $$InboxItemsTableReferences._projectIdTable(db),
                        referencedColumn: $$InboxItemsTableReferences._projectIdTable(db).id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$InboxItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InboxItemsTable,
      InboxRow,
      $$InboxItemsTableFilterComposer,
      $$InboxItemsTableOrderingComposer,
      $$InboxItemsTableAnnotationComposer,
      $$InboxItemsTableCreateCompanionBuilder,
      $$InboxItemsTableUpdateCompanionBuilder,
      (InboxRow, $$InboxItemsTableReferences),
      InboxRow,
      PrefetchHooks Function({bool projectId})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder = AppSettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$AppSettingsTableUpdateCompanionBuilder = AppSettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$AppSettingsTableFilterComposer extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$AppSettingsTableOrderingComposer extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$AppSettingsTableAnnotationComposer extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key => $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value => $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          SettingRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (SettingRow, BaseReferences<_$AppDatabase, $AppSettingsTable, SettingRow>),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, SettingRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      SettingRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$AppDatabase, $AppSettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$BudgetsTableCreateCompanionBuilder = BudgetsCompanion Function({
  required String month,
  required String currency,
  required int availableMinor,
  Value<int?> incomeMinor,
  Value<int?> essentialsMinor,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$BudgetsTableUpdateCompanionBuilder = BudgetsCompanion Function({
  Value<String> month,
  Value<String> currency,
  Value<int> availableMinor,
  Value<int?> incomeMinor,
  Value<int?> essentialsMinor,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$BudgetsTableReferences extends BaseReferences<_$AppDatabase, $BudgetsTable, BudgetRow> {
  $$BudgetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BudgetAllocationsTable, List<BudgetAllocationRow>> _budgetAllocationsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(db.budgetAllocations, aliasName: 'budgets__month__budget_allocations__month');

  $$BudgetAllocationsTableProcessedTableManager get budgetAllocationsRefs {
    final manager = $$BudgetAllocationsTableTableManager(
      $_db,
      $_db.budgetAllocations,
    ).filter((f) => f.month.month.sqlEquals($_itemColumn<String>('month')!));

    final cache = $_typedResult.readTableOrNull(_budgetAllocationsRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$BudgetsTableFilterComposer extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get month =>
      $composableBuilder(column: $table.month, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get availableMinor =>
      $composableBuilder(column: $table.availableMinor, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get incomeMinor =>
      $composableBuilder(column: $table.incomeMinor, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get essentialsMinor =>
      $composableBuilder(column: $table.essentialsMinor, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> budgetAllocationsRefs(Expression<bool> Function($$BudgetAllocationsTableFilterComposer f) f) {
    final $$BudgetAllocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.month,
      referencedTable: $db.budgetAllocations,
      getReferencedColumn: (t) => t.month,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$BudgetAllocationsTableFilterComposer(
            $db: $db,
            $table: $db.budgetAllocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BudgetsTableOrderingComposer extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get month =>
      $composableBuilder(column: $table.month, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get availableMinor =>
      $composableBuilder(column: $table.availableMinor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get incomeMinor =>
      $composableBuilder(column: $table.incomeMinor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get essentialsMinor =>
      $composableBuilder(column: $table.essentialsMinor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$BudgetsTableAnnotationComposer extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get month => $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<String> get currency => $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get availableMinor =>
      $composableBuilder(column: $table.availableMinor, builder: (column) => column);

  GeneratedColumn<int> get incomeMinor => $composableBuilder(column: $table.incomeMinor, builder: (column) => column);

  GeneratedColumn<int> get essentialsMinor =>
      $composableBuilder(column: $table.essentialsMinor, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> budgetAllocationsRefs<T extends Object>(
    Expression<T> Function($$BudgetAllocationsTableAnnotationComposer a) f,
  ) {
    final $$BudgetAllocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.month,
      referencedTable: $db.budgetAllocations,
      getReferencedColumn: (t) => t.month,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$BudgetAllocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.budgetAllocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BudgetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BudgetsTable,
          BudgetRow,
          $$BudgetsTableFilterComposer,
          $$BudgetsTableOrderingComposer,
          $$BudgetsTableAnnotationComposer,
          $$BudgetsTableCreateCompanionBuilder,
          $$BudgetsTableUpdateCompanionBuilder,
          (BudgetRow, $$BudgetsTableReferences),
          BudgetRow,
          PrefetchHooks Function({bool budgetAllocationsRefs})
        > {
  $$BudgetsTableTableManager(_$AppDatabase db, $BudgetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$BudgetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$BudgetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$BudgetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> month = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> availableMinor = const Value.absent(),
                Value<int?> incomeMinor = const Value.absent(),
                Value<int?> essentialsMinor = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BudgetsCompanion(
                month: month,
                currency: currency,
                availableMinor: availableMinor,
                incomeMinor: incomeMinor,
                essentialsMinor: essentialsMinor,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String month,
                required String currency,
                required int availableMinor,
                Value<int?> incomeMinor = const Value.absent(),
                Value<int?> essentialsMinor = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => BudgetsCompanion.insert(
                month: month,
                currency: currency,
                availableMinor: availableMinor,
                incomeMinor: incomeMinor,
                essentialsMinor: essentialsMinor,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable<$BudgetsTable, BudgetRow>(table), $$BudgetsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({budgetAllocationsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (budgetAllocationsRefs) db.budgetAllocations],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (budgetAllocationsRefs)
                    await $_getPrefetchedDataByColumns<
                      BudgetRow,
                      $BudgetsTable,
                      BudgetAllocationRow,
                      $BudgetAllocationsTable
                    >(
                      currentTable: table,
                      referencedTable: $$BudgetsTableReferences._budgetAllocationsRefsTable(db),
                      managerFromTypedResult: (p0) => $$BudgetsTableReferences(db, table, p0).budgetAllocationsRefs,
                      currentColumn: 'month',
                      referencedColumn: 'month',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$BudgetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BudgetsTable,
      BudgetRow,
      $$BudgetsTableFilterComposer,
      $$BudgetsTableOrderingComposer,
      $$BudgetsTableAnnotationComposer,
      $$BudgetsTableCreateCompanionBuilder,
      $$BudgetsTableUpdateCompanionBuilder,
      (BudgetRow, $$BudgetsTableReferences),
      BudgetRow,
      PrefetchHooks Function({bool budgetAllocationsRefs})
    >;
typedef $$BudgetAllocationsTableCreateCompanionBuilder = BudgetAllocationsCompanion Function({
  required String month,
  required String projectId,
  required int amountMinor,
  Value<int> rowid,
});
typedef $$BudgetAllocationsTableUpdateCompanionBuilder = BudgetAllocationsCompanion Function({
  Value<String> month,
  Value<String> projectId,
  Value<int> amountMinor,
  Value<int> rowid,
});

final class $$BudgetAllocationsTableReferences
    extends BaseReferences<_$AppDatabase, $BudgetAllocationsTable, BudgetAllocationRow> {
  $$BudgetAllocationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BudgetsTable _monthTable(_$AppDatabase db) =>
      db.budgets.createAlias('budget_allocations__month__budgets__month');

  $$BudgetsTableProcessedTableManager get month {
    final $_column = $_itemColumn<String>('month')!;

    final manager = $$BudgetsTableTableManager($_db, $_db.budgets).filter((f) => f.month.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_monthTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ProjectsTable _projectIdTable(_$AppDatabase db) =>
      db.projects.createAlias('budget_allocations__project_id__projects__id');

  $$ProjectsTableProcessedTableManager get projectId {
    final $_column = $_itemColumn<String>('project_id')!;

    final manager = $$ProjectsTableTableManager($_db, $_db.projects).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_projectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$BudgetAllocationsTableFilterComposer extends Composer<_$AppDatabase, $BudgetAllocationsTable> {
  $$BudgetAllocationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get amountMinor =>
      $composableBuilder(column: $table.amountMinor, builder: (column) => ColumnFilters(column));

  $$BudgetsTableFilterComposer get month {
    final $$BudgetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.month,
      referencedTable: $db.budgets,
      getReferencedColumn: (t) => t.month,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$BudgetsTableFilterComposer(
            $db: $db,
            $table: $db.budgets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProjectsTableFilterComposer get projectId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BudgetAllocationsTableOrderingComposer extends Composer<_$AppDatabase, $BudgetAllocationsTable> {
  $$BudgetAllocationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get amountMinor =>
      $composableBuilder(column: $table.amountMinor, builder: (column) => ColumnOrderings(column));

  $$BudgetsTableOrderingComposer get month {
    final $$BudgetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.month,
      referencedTable: $db.budgets,
      getReferencedColumn: (t) => t.month,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$BudgetsTableOrderingComposer(
            $db: $db,
            $table: $db.budgets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProjectsTableOrderingComposer get projectId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BudgetAllocationsTableAnnotationComposer extends Composer<_$AppDatabase, $BudgetAllocationsTable> {
  $$BudgetAllocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get amountMinor => $composableBuilder(column: $table.amountMinor, builder: (column) => column);

  $$BudgetsTableAnnotationComposer get month {
    final $$BudgetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.month,
      referencedTable: $db.budgets,
      getReferencedColumn: (t) => t.month,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$BudgetsTableAnnotationComposer(
            $db: $db,
            $table: $db.budgets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProjectsTableAnnotationComposer get projectId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BudgetAllocationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BudgetAllocationsTable,
          BudgetAllocationRow,
          $$BudgetAllocationsTableFilterComposer,
          $$BudgetAllocationsTableOrderingComposer,
          $$BudgetAllocationsTableAnnotationComposer,
          $$BudgetAllocationsTableCreateCompanionBuilder,
          $$BudgetAllocationsTableUpdateCompanionBuilder,
          (BudgetAllocationRow, $$BudgetAllocationsTableReferences),
          BudgetAllocationRow,
          PrefetchHooks Function({bool month, bool projectId})
        > {
  $$BudgetAllocationsTableTableManager(_$AppDatabase db, $BudgetAllocationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$BudgetAllocationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$BudgetAllocationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$BudgetAllocationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> month = const Value.absent(),
            Value<String> projectId = const Value.absent(),
            Value<int> amountMinor = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => BudgetAllocationsCompanion(month: month, projectId: projectId, amountMinor: amountMinor, rowid: rowid),
          createCompanionCallback:
              ({
                required String month,
                required String projectId,
                required int amountMinor,
                Value<int> rowid = const Value.absent(),
              }) => BudgetAllocationsCompanion.insert(
                month: month,
                projectId: projectId,
                amountMinor: amountMinor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BudgetAllocationsTable, BudgetAllocationRow>(table),
                  $$BudgetAllocationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({month = false, projectId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (month) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.month,
                        referencedTable: $$BudgetAllocationsTableReferences._monthTable(db),
                        referencedColumn: $$BudgetAllocationsTableReferences._monthTable(db).month,
                      ) as T;
                    }
                    if (projectId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.projectId,
                        referencedTable: $$BudgetAllocationsTableReferences._projectIdTable(db),
                        referencedColumn: $$BudgetAllocationsTableReferences._projectIdTable(db).id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BudgetAllocationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BudgetAllocationsTable,
      BudgetAllocationRow,
      $$BudgetAllocationsTableFilterComposer,
      $$BudgetAllocationsTableOrderingComposer,
      $$BudgetAllocationsTableAnnotationComposer,
      $$BudgetAllocationsTableCreateCompanionBuilder,
      $$BudgetAllocationsTableUpdateCompanionBuilder,
      (BudgetAllocationRow, $$BudgetAllocationsTableReferences),
      BudgetAllocationRow,
      PrefetchHooks Function({bool month, bool projectId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProjectsTableTableManager get projects => $$ProjectsTableTableManager(_db, _db.projects);
  $$PlanVersionsTableTableManager get planVersions => $$PlanVersionsTableTableManager(_db, _db.planVersions);
  $$InstallmentsTableTableManager get installments => $$InstallmentsTableTableManager(_db, _db.installments);
  $$LedgerEntriesTableTableManager get ledgerEntries => $$LedgerEntriesTableTableManager(_db, _db.ledgerEntries);
  $$ReminderRulesTableTableManager get reminderRules => $$ReminderRulesTableTableManager(_db, _db.reminderRules);
  $$MilestoneEventsTableTableManager get milestoneEvents =>
      $$MilestoneEventsTableTableManager(_db, _db.milestoneEvents);
  $$InboxItemsTableTableManager get inboxItems => $$InboxItemsTableTableManager(_db, _db.inboxItems);
  $$AppSettingsTableTableManager get appSettings => $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$BudgetsTableTableManager get budgets => $$BudgetsTableTableManager(_db, _db.budgets);
  $$BudgetAllocationsTableTableManager get budgetAllocations =>
      $$BudgetAllocationsTableTableManager(_db, _db.budgetAllocations);
}
