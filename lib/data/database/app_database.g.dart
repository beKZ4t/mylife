// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bankMeta = const VerificationMeta('bank');
  @override
  late final GeneratedColumn<String> bank = GeneratedColumn<String>(
    'bank',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('KZT'),
  );
  static const VerificationMeta _initialBalanceMeta = const VerificationMeta(
    'initialBalance',
  );
  @override
  late final GeneratedColumn<int> initialBalance = GeneratedColumn<int>(
    'initial_balance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    bank,
    type,
    currency,
    initialBalance,
    createdAt,
    archived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('bank')) {
      context.handle(
        _bankMeta,
        bank.isAcceptableOrUnknown(data['bank']!, _bankMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('initial_balance')) {
      context.handle(
        _initialBalanceMeta,
        initialBalance.isAcceptableOrUnknown(
          data['initial_balance']!,
          _initialBalanceMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      bank: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      initialBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}initial_balance'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class Account extends DataClass implements Insertable<Account> {
  final int id;
  final String name;
  final String? bank;

  /// cash | card | bank | savings | other
  final String type;
  final String currency;

  /// Начальный баланс учитывается отдельно от доходов/расходов.
  final int initialBalance;
  final DateTime createdAt;
  final bool archived;
  const Account({
    required this.id,
    required this.name,
    this.bank,
    required this.type,
    required this.currency,
    required this.initialBalance,
    required this.createdAt,
    required this.archived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || bank != null) {
      map['bank'] = Variable<String>(bank);
    }
    map['type'] = Variable<String>(type);
    map['currency'] = Variable<String>(currency);
    map['initial_balance'] = Variable<int>(initialBalance);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['archived'] = Variable<bool>(archived);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      name: Value(name),
      bank: bank == null && nullToAbsent ? const Value.absent() : Value(bank),
      type: Value(type),
      currency: Value(currency),
      initialBalance: Value(initialBalance),
      createdAt: Value(createdAt),
      archived: Value(archived),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      bank: serializer.fromJson<String?>(json['bank']),
      type: serializer.fromJson<String>(json['type']),
      currency: serializer.fromJson<String>(json['currency']),
      initialBalance: serializer.fromJson<int>(json['initialBalance']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      archived: serializer.fromJson<bool>(json['archived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'bank': serializer.toJson<String?>(bank),
      'type': serializer.toJson<String>(type),
      'currency': serializer.toJson<String>(currency),
      'initialBalance': serializer.toJson<int>(initialBalance),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'archived': serializer.toJson<bool>(archived),
    };
  }

  Account copyWith({
    int? id,
    String? name,
    Value<String?> bank = const Value.absent(),
    String? type,
    String? currency,
    int? initialBalance,
    DateTime? createdAt,
    bool? archived,
  }) => Account(
    id: id ?? this.id,
    name: name ?? this.name,
    bank: bank.present ? bank.value : this.bank,
    type: type ?? this.type,
    currency: currency ?? this.currency,
    initialBalance: initialBalance ?? this.initialBalance,
    createdAt: createdAt ?? this.createdAt,
    archived: archived ?? this.archived,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      bank: data.bank.present ? data.bank.value : this.bank,
      type: data.type.present ? data.type.value : this.type,
      currency: data.currency.present ? data.currency.value : this.currency,
      initialBalance: data.initialBalance.present
          ? data.initialBalance.value
          : this.initialBalance,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      archived: data.archived.present ? data.archived.value : this.archived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('bank: $bank, ')
          ..write('type: $type, ')
          ..write('currency: $currency, ')
          ..write('initialBalance: $initialBalance, ')
          ..write('createdAt: $createdAt, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    bank,
    type,
    currency,
    initialBalance,
    createdAt,
    archived,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.name == this.name &&
          other.bank == this.bank &&
          other.type == this.type &&
          other.currency == this.currency &&
          other.initialBalance == this.initialBalance &&
          other.createdAt == this.createdAt &&
          other.archived == this.archived);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> bank;
  final Value<String> type;
  final Value<String> currency;
  final Value<int> initialBalance;
  final Value<DateTime> createdAt;
  final Value<bool> archived;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.bank = const Value.absent(),
    this.type = const Value.absent(),
    this.currency = const Value.absent(),
    this.initialBalance = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.archived = const Value.absent(),
  });
  AccountsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.bank = const Value.absent(),
    required String type,
    this.currency = const Value.absent(),
    this.initialBalance = const Value.absent(),
    required DateTime createdAt,
    this.archived = const Value.absent(),
  }) : name = Value(name),
       type = Value(type),
       createdAt = Value(createdAt);
  static Insertable<Account> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? bank,
    Expression<String>? type,
    Expression<String>? currency,
    Expression<int>? initialBalance,
    Expression<DateTime>? createdAt,
    Expression<bool>? archived,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (bank != null) 'bank': bank,
      if (type != null) 'type': type,
      if (currency != null) 'currency': currency,
      if (initialBalance != null) 'initial_balance': initialBalance,
      if (createdAt != null) 'created_at': createdAt,
      if (archived != null) 'archived': archived,
    });
  }

  AccountsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? bank,
    Value<String>? type,
    Value<String>? currency,
    Value<int>? initialBalance,
    Value<DateTime>? createdAt,
    Value<bool>? archived,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      bank: bank ?? this.bank,
      type: type ?? this.type,
      currency: currency ?? this.currency,
      initialBalance: initialBalance ?? this.initialBalance,
      createdAt: createdAt ?? this.createdAt,
      archived: archived ?? this.archived,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (bank.present) {
      map['bank'] = Variable<String>(bank.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (initialBalance.present) {
      map['initial_balance'] = Variable<int>(initialBalance.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('bank: $bank, ')
          ..write('type: $type, ')
          ..write('currency: $currency, ')
          ..write('initialBalance: $initialBalance, ')
          ..write('createdAt: $createdAt, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }
}

class $AccountTransfersTable extends AccountTransfers
    with TableInfo<$AccountTransfersTable, AccountTransfer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountTransfersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _fromAccountIdMeta = const VerificationMeta(
    'fromAccountId',
  );
  @override
  late final GeneratedColumn<int> fromAccountId = GeneratedColumn<int>(
    'from_account_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _toAccountIdMeta = const VerificationMeta(
    'toAccountId',
  );
  @override
  late final GeneratedColumn<int> toAccountId = GeneratedColumn<int>(
    'to_account_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountToMeta = const VerificationMeta(
    'amountTo',
  );
  @override
  late final GeneratedColumn<int> amountTo = GeneratedColumn<int>(
    'amount_to',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fromAccountId,
    toAccountId,
    amount,
    amountTo,
    date,
    comment,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'account_transfers';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountTransfer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('from_account_id')) {
      context.handle(
        _fromAccountIdMeta,
        fromAccountId.isAcceptableOrUnknown(
          data['from_account_id']!,
          _fromAccountIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fromAccountIdMeta);
    }
    if (data.containsKey('to_account_id')) {
      context.handle(
        _toAccountIdMeta,
        toAccountId.isAcceptableOrUnknown(
          data['to_account_id']!,
          _toAccountIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_toAccountIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('amount_to')) {
      context.handle(
        _amountToMeta,
        amountTo.isAcceptableOrUnknown(data['amount_to']!, _amountToMeta),
      );
    } else if (isInserting) {
      context.missing(_amountToMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AccountTransfer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountTransfer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      fromAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_account_id'],
      )!,
      toAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_account_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      amountTo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_to'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
    );
  }

  @override
  $AccountTransfersTable createAlias(String alias) {
    return $AccountTransfersTable(attachedDatabase, alias);
  }
}

class AccountTransfer extends DataClass implements Insertable<AccountTransfer> {
  final int id;
  final int fromAccountId;
  final int toAccountId;

  /// Сумма списания (в валюте счёта-источника).
  final int amount;

  /// Сумма зачисления (в валюте счёта-получателя; равна amount для одной валюты).
  final int amountTo;
  final DateTime date;
  final String? comment;
  const AccountTransfer({
    required this.id,
    required this.fromAccountId,
    required this.toAccountId,
    required this.amount,
    required this.amountTo,
    required this.date,
    this.comment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['from_account_id'] = Variable<int>(fromAccountId);
    map['to_account_id'] = Variable<int>(toAccountId);
    map['amount'] = Variable<int>(amount);
    map['amount_to'] = Variable<int>(amountTo);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    return map;
  }

  AccountTransfersCompanion toCompanion(bool nullToAbsent) {
    return AccountTransfersCompanion(
      id: Value(id),
      fromAccountId: Value(fromAccountId),
      toAccountId: Value(toAccountId),
      amount: Value(amount),
      amountTo: Value(amountTo),
      date: Value(date),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
    );
  }

  factory AccountTransfer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountTransfer(
      id: serializer.fromJson<int>(json['id']),
      fromAccountId: serializer.fromJson<int>(json['fromAccountId']),
      toAccountId: serializer.fromJson<int>(json['toAccountId']),
      amount: serializer.fromJson<int>(json['amount']),
      amountTo: serializer.fromJson<int>(json['amountTo']),
      date: serializer.fromJson<DateTime>(json['date']),
      comment: serializer.fromJson<String?>(json['comment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fromAccountId': serializer.toJson<int>(fromAccountId),
      'toAccountId': serializer.toJson<int>(toAccountId),
      'amount': serializer.toJson<int>(amount),
      'amountTo': serializer.toJson<int>(amountTo),
      'date': serializer.toJson<DateTime>(date),
      'comment': serializer.toJson<String?>(comment),
    };
  }

  AccountTransfer copyWith({
    int? id,
    int? fromAccountId,
    int? toAccountId,
    int? amount,
    int? amountTo,
    DateTime? date,
    Value<String?> comment = const Value.absent(),
  }) => AccountTransfer(
    id: id ?? this.id,
    fromAccountId: fromAccountId ?? this.fromAccountId,
    toAccountId: toAccountId ?? this.toAccountId,
    amount: amount ?? this.amount,
    amountTo: amountTo ?? this.amountTo,
    date: date ?? this.date,
    comment: comment.present ? comment.value : this.comment,
  );
  AccountTransfer copyWithCompanion(AccountTransfersCompanion data) {
    return AccountTransfer(
      id: data.id.present ? data.id.value : this.id,
      fromAccountId: data.fromAccountId.present
          ? data.fromAccountId.value
          : this.fromAccountId,
      toAccountId: data.toAccountId.present
          ? data.toAccountId.value
          : this.toAccountId,
      amount: data.amount.present ? data.amount.value : this.amount,
      amountTo: data.amountTo.present ? data.amountTo.value : this.amountTo,
      date: data.date.present ? data.date.value : this.date,
      comment: data.comment.present ? data.comment.value : this.comment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountTransfer(')
          ..write('id: $id, ')
          ..write('fromAccountId: $fromAccountId, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('amount: $amount, ')
          ..write('amountTo: $amountTo, ')
          ..write('date: $date, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    fromAccountId,
    toAccountId,
    amount,
    amountTo,
    date,
    comment,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountTransfer &&
          other.id == this.id &&
          other.fromAccountId == this.fromAccountId &&
          other.toAccountId == this.toAccountId &&
          other.amount == this.amount &&
          other.amountTo == this.amountTo &&
          other.date == this.date &&
          other.comment == this.comment);
}

class AccountTransfersCompanion extends UpdateCompanion<AccountTransfer> {
  final Value<int> id;
  final Value<int> fromAccountId;
  final Value<int> toAccountId;
  final Value<int> amount;
  final Value<int> amountTo;
  final Value<DateTime> date;
  final Value<String?> comment;
  const AccountTransfersCompanion({
    this.id = const Value.absent(),
    this.fromAccountId = const Value.absent(),
    this.toAccountId = const Value.absent(),
    this.amount = const Value.absent(),
    this.amountTo = const Value.absent(),
    this.date = const Value.absent(),
    this.comment = const Value.absent(),
  });
  AccountTransfersCompanion.insert({
    this.id = const Value.absent(),
    required int fromAccountId,
    required int toAccountId,
    required int amount,
    required int amountTo,
    required DateTime date,
    this.comment = const Value.absent(),
  }) : fromAccountId = Value(fromAccountId),
       toAccountId = Value(toAccountId),
       amount = Value(amount),
       amountTo = Value(amountTo),
       date = Value(date);
  static Insertable<AccountTransfer> custom({
    Expression<int>? id,
    Expression<int>? fromAccountId,
    Expression<int>? toAccountId,
    Expression<int>? amount,
    Expression<int>? amountTo,
    Expression<DateTime>? date,
    Expression<String>? comment,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fromAccountId != null) 'from_account_id': fromAccountId,
      if (toAccountId != null) 'to_account_id': toAccountId,
      if (amount != null) 'amount': amount,
      if (amountTo != null) 'amount_to': amountTo,
      if (date != null) 'date': date,
      if (comment != null) 'comment': comment,
    });
  }

  AccountTransfersCompanion copyWith({
    Value<int>? id,
    Value<int>? fromAccountId,
    Value<int>? toAccountId,
    Value<int>? amount,
    Value<int>? amountTo,
    Value<DateTime>? date,
    Value<String?>? comment,
  }) {
    return AccountTransfersCompanion(
      id: id ?? this.id,
      fromAccountId: fromAccountId ?? this.fromAccountId,
      toAccountId: toAccountId ?? this.toAccountId,
      amount: amount ?? this.amount,
      amountTo: amountTo ?? this.amountTo,
      date: date ?? this.date,
      comment: comment ?? this.comment,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fromAccountId.present) {
      map['from_account_id'] = Variable<int>(fromAccountId.value);
    }
    if (toAccountId.present) {
      map['to_account_id'] = Variable<int>(toAccountId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (amountTo.present) {
      map['amount_to'] = Variable<int>(amountTo.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountTransfersCompanion(')
          ..write('id: $id, ')
          ..write('fromAccountId: $fromAccountId, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('amount: $amount, ')
          ..write('amountTo: $amountTo, ')
          ..write('date: $date, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, FinCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('circle'),
  );
  static const VerificationMeta _systemKeyMeta = const VerificationMeta(
    'systemKey',
  );
  @override
  late final GeneratedColumn<String> systemKey = GeneratedColumn<String>(
    'system_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    type,
    icon,
    systemKey,
    archived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<FinCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('system_key')) {
      context.handle(
        _systemKeyMeta,
        systemKey.isAcceptableOrUnknown(data['system_key']!, _systemKeyMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FinCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FinCategory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      systemKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}system_key'],
      ),
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class FinCategory extends DataClass implements Insertable<FinCategory> {
  final int id;
  final String name;

  /// income | expense
  final String type;
  final String icon;

  /// Системный ключ для встроенных категорий (loans, installments, ...).
  final String? systemKey;
  final bool archived;
  const FinCategory({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    this.systemKey,
    required this.archived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['icon'] = Variable<String>(icon);
    if (!nullToAbsent || systemKey != null) {
      map['system_key'] = Variable<String>(systemKey);
    }
    map['archived'] = Variable<bool>(archived);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      icon: Value(icon),
      systemKey: systemKey == null && nullToAbsent
          ? const Value.absent()
          : Value(systemKey),
      archived: Value(archived),
    );
  }

  factory FinCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FinCategory(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      icon: serializer.fromJson<String>(json['icon']),
      systemKey: serializer.fromJson<String?>(json['systemKey']),
      archived: serializer.fromJson<bool>(json['archived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'icon': serializer.toJson<String>(icon),
      'systemKey': serializer.toJson<String?>(systemKey),
      'archived': serializer.toJson<bool>(archived),
    };
  }

  FinCategory copyWith({
    int? id,
    String? name,
    String? type,
    String? icon,
    Value<String?> systemKey = const Value.absent(),
    bool? archived,
  }) => FinCategory(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    icon: icon ?? this.icon,
    systemKey: systemKey.present ? systemKey.value : this.systemKey,
    archived: archived ?? this.archived,
  );
  FinCategory copyWithCompanion(CategoriesCompanion data) {
    return FinCategory(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      icon: data.icon.present ? data.icon.value : this.icon,
      systemKey: data.systemKey.present ? data.systemKey.value : this.systemKey,
      archived: data.archived.present ? data.archived.value : this.archived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FinCategory(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('icon: $icon, ')
          ..write('systemKey: $systemKey, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, type, icon, systemKey, archived);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FinCategory &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.icon == this.icon &&
          other.systemKey == this.systemKey &&
          other.archived == this.archived);
}

class CategoriesCompanion extends UpdateCompanion<FinCategory> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> type;
  final Value<String> icon;
  final Value<String?> systemKey;
  final Value<bool> archived;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.icon = const Value.absent(),
    this.systemKey = const Value.absent(),
    this.archived = const Value.absent(),
  });
  CategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String type,
    this.icon = const Value.absent(),
    this.systemKey = const Value.absent(),
    this.archived = const Value.absent(),
  }) : name = Value(name),
       type = Value(type);
  static Insertable<FinCategory> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? icon,
    Expression<String>? systemKey,
    Expression<bool>? archived,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (icon != null) 'icon': icon,
      if (systemKey != null) 'system_key': systemKey,
      if (archived != null) 'archived': archived,
    });
  }

  CategoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? type,
    Value<String>? icon,
    Value<String?>? systemKey,
    Value<bool>? archived,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      systemKey: systemKey ?? this.systemKey,
      archived: archived ?? this.archived,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (systemKey.present) {
      map['system_key'] = Variable<String>(systemKey.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('icon: $icon, ')
          ..write('systemKey: $systemKey, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, MoneyTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    check: () => ComparableExpr(amount).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkedKindMeta = const VerificationMeta(
    'linkedKind',
  );
  @override
  late final GeneratedColumn<String> linkedKind = GeneratedColumn<String>(
    'linked_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    amount,
    categoryId,
    accountId,
    date,
    comment,
    linkedKind,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<MoneyTransaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    if (data.containsKey('linked_kind')) {
      context.handle(
        _linkedKindMeta,
        linkedKind.isAcceptableOrUnknown(data['linked_kind']!, _linkedKindMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MoneyTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MoneyTransaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}account_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
      linkedKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_kind'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }
}

class MoneyTransaction extends DataClass
    implements Insertable<MoneyTransaction> {
  final int id;

  /// income | expense
  final String type;
  final int amount;
  final int categoryId;
  final int accountId;
  final DateTime date;
  final String? comment;

  /// Если операция создана из другого модуля (платёж по кредиту/рассрочке),
  /// здесь тип источника. Такие операции редактируются только в источнике.
  final String? linkedKind;
  final DateTime createdAt;
  const MoneyTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.accountId,
    required this.date,
    this.comment,
    this.linkedKind,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['type'] = Variable<String>(type);
    map['amount'] = Variable<int>(amount);
    map['category_id'] = Variable<int>(categoryId);
    map['account_id'] = Variable<int>(accountId);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    if (!nullToAbsent || linkedKind != null) {
      map['linked_kind'] = Variable<String>(linkedKind);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      type: Value(type),
      amount: Value(amount),
      categoryId: Value(categoryId),
      accountId: Value(accountId),
      date: Value(date),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
      linkedKind: linkedKind == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedKind),
      createdAt: Value(createdAt),
    );
  }

  factory MoneyTransaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MoneyTransaction(
      id: serializer.fromJson<int>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      amount: serializer.fromJson<int>(json['amount']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      accountId: serializer.fromJson<int>(json['accountId']),
      date: serializer.fromJson<DateTime>(json['date']),
      comment: serializer.fromJson<String?>(json['comment']),
      linkedKind: serializer.fromJson<String?>(json['linkedKind']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(type),
      'amount': serializer.toJson<int>(amount),
      'categoryId': serializer.toJson<int>(categoryId),
      'accountId': serializer.toJson<int>(accountId),
      'date': serializer.toJson<DateTime>(date),
      'comment': serializer.toJson<String?>(comment),
      'linkedKind': serializer.toJson<String?>(linkedKind),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MoneyTransaction copyWith({
    int? id,
    String? type,
    int? amount,
    int? categoryId,
    int? accountId,
    DateTime? date,
    Value<String?> comment = const Value.absent(),
    Value<String?> linkedKind = const Value.absent(),
    DateTime? createdAt,
  }) => MoneyTransaction(
    id: id ?? this.id,
    type: type ?? this.type,
    amount: amount ?? this.amount,
    categoryId: categoryId ?? this.categoryId,
    accountId: accountId ?? this.accountId,
    date: date ?? this.date,
    comment: comment.present ? comment.value : this.comment,
    linkedKind: linkedKind.present ? linkedKind.value : this.linkedKind,
    createdAt: createdAt ?? this.createdAt,
  );
  MoneyTransaction copyWithCompanion(TransactionsCompanion data) {
    return MoneyTransaction(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      date: data.date.present ? data.date.value : this.date,
      comment: data.comment.present ? data.comment.value : this.comment,
      linkedKind: data.linkedKind.present
          ? data.linkedKind.value
          : this.linkedKind,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MoneyTransaction(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('accountId: $accountId, ')
          ..write('date: $date, ')
          ..write('comment: $comment, ')
          ..write('linkedKind: $linkedKind, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    amount,
    categoryId,
    accountId,
    date,
    comment,
    linkedKind,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MoneyTransaction &&
          other.id == this.id &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.categoryId == this.categoryId &&
          other.accountId == this.accountId &&
          other.date == this.date &&
          other.comment == this.comment &&
          other.linkedKind == this.linkedKind &&
          other.createdAt == this.createdAt);
}

class TransactionsCompanion extends UpdateCompanion<MoneyTransaction> {
  final Value<int> id;
  final Value<String> type;
  final Value<int> amount;
  final Value<int> categoryId;
  final Value<int> accountId;
  final Value<DateTime> date;
  final Value<String?> comment;
  final Value<String?> linkedKind;
  final Value<DateTime> createdAt;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.date = const Value.absent(),
    this.comment = const Value.absent(),
    this.linkedKind = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TransactionsCompanion.insert({
    this.id = const Value.absent(),
    required String type,
    required int amount,
    required int categoryId,
    required int accountId,
    required DateTime date,
    this.comment = const Value.absent(),
    this.linkedKind = const Value.absent(),
    required DateTime createdAt,
  }) : type = Value(type),
       amount = Value(amount),
       categoryId = Value(categoryId),
       accountId = Value(accountId),
       date = Value(date),
       createdAt = Value(createdAt);
  static Insertable<MoneyTransaction> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<int>? amount,
    Expression<int>? categoryId,
    Expression<int>? accountId,
    Expression<DateTime>? date,
    Expression<String>? comment,
    Expression<String>? linkedKind,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (categoryId != null) 'category_id': categoryId,
      if (accountId != null) 'account_id': accountId,
      if (date != null) 'date': date,
      if (comment != null) 'comment': comment,
      if (linkedKind != null) 'linked_kind': linkedKind,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TransactionsCompanion copyWith({
    Value<int>? id,
    Value<String>? type,
    Value<int>? amount,
    Value<int>? categoryId,
    Value<int>? accountId,
    Value<DateTime>? date,
    Value<String?>? comment,
    Value<String?>? linkedKind,
    Value<DateTime>? createdAt,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      date: date ?? this.date,
      comment: comment ?? this.comment,
      linkedKind: linkedKind ?? this.linkedKind,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    if (linkedKind.present) {
      map['linked_kind'] = Variable<String>(linkedKind.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('accountId: $accountId, ')
          ..write('date: $date, ')
          ..write('comment: $comment, ')
          ..write('linkedKind: $linkedKind, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $BudgetsTable extends Budgets with TableInfo<$BudgetsTable, Budget> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<int> month = GeneratedColumn<int>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _limitAmountMeta = const VerificationMeta(
    'limitAmount',
  );
  @override
  late final GeneratedColumn<int> limitAmount = GeneratedColumn<int>(
    'limit_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, categoryId, month, limitAmount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budgets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Budget> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('limit_amount')) {
      context.handle(
        _limitAmountMeta,
        limitAmount.isAcceptableOrUnknown(
          data['limit_amount']!,
          _limitAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_limitAmountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {categoryId, month},
  ];
  @override
  Budget map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Budget(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month'],
      )!,
      limitAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}limit_amount'],
      )!,
    );
  }

  @override
  $BudgetsTable createAlias(String alias) {
    return $BudgetsTable(attachedDatabase, alias);
  }
}

class Budget extends DataClass implements Insertable<Budget> {
  final int id;
  final int categoryId;

  /// Месяц в формате yyyymm; 0 — бюджет по умолчанию на каждый месяц.
  final int month;
  final int limitAmount;
  const Budget({
    required this.id,
    required this.categoryId,
    required this.month,
    required this.limitAmount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category_id'] = Variable<int>(categoryId);
    map['month'] = Variable<int>(month);
    map['limit_amount'] = Variable<int>(limitAmount);
    return map;
  }

  BudgetsCompanion toCompanion(bool nullToAbsent) {
    return BudgetsCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      month: Value(month),
      limitAmount: Value(limitAmount),
    );
  }

  factory Budget.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Budget(
      id: serializer.fromJson<int>(json['id']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      month: serializer.fromJson<int>(json['month']),
      limitAmount: serializer.fromJson<int>(json['limitAmount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'categoryId': serializer.toJson<int>(categoryId),
      'month': serializer.toJson<int>(month),
      'limitAmount': serializer.toJson<int>(limitAmount),
    };
  }

  Budget copyWith({int? id, int? categoryId, int? month, int? limitAmount}) =>
      Budget(
        id: id ?? this.id,
        categoryId: categoryId ?? this.categoryId,
        month: month ?? this.month,
        limitAmount: limitAmount ?? this.limitAmount,
      );
  Budget copyWithCompanion(BudgetsCompanion data) {
    return Budget(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      month: data.month.present ? data.month.value : this.month,
      limitAmount: data.limitAmount.present
          ? data.limitAmount.value
          : this.limitAmount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Budget(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('month: $month, ')
          ..write('limitAmount: $limitAmount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, categoryId, month, limitAmount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Budget &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.month == this.month &&
          other.limitAmount == this.limitAmount);
}

class BudgetsCompanion extends UpdateCompanion<Budget> {
  final Value<int> id;
  final Value<int> categoryId;
  final Value<int> month;
  final Value<int> limitAmount;
  const BudgetsCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.month = const Value.absent(),
    this.limitAmount = const Value.absent(),
  });
  BudgetsCompanion.insert({
    this.id = const Value.absent(),
    required int categoryId,
    required int month,
    required int limitAmount,
  }) : categoryId = Value(categoryId),
       month = Value(month),
       limitAmount = Value(limitAmount);
  static Insertable<Budget> custom({
    Expression<int>? id,
    Expression<int>? categoryId,
    Expression<int>? month,
    Expression<int>? limitAmount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (month != null) 'month': month,
      if (limitAmount != null) 'limit_amount': limitAmount,
    });
  }

  BudgetsCompanion copyWith({
    Value<int>? id,
    Value<int>? categoryId,
    Value<int>? month,
    Value<int>? limitAmount,
  }) {
    return BudgetsCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      month: month ?? this.month,
      limitAmount: limitAmount ?? this.limitAmount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (month.present) {
      map['month'] = Variable<int>(month.value);
    }
    if (limitAmount.present) {
      map['limit_amount'] = Variable<int>(limitAmount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetsCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('month: $month, ')
          ..write('limitAmount: $limitAmount')
          ..write(')'))
        .toString();
  }
}

class $DepositsTable extends Deposits with TableInfo<$DepositsTable, Deposit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DepositsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bankMeta = const VerificationMeta('bank');
  @override
  late final GeneratedColumn<String> bank = GeneratedColumn<String>(
    'bank',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('KZT'),
  );
  static const VerificationMeta _initialAmountMeta = const VerificationMeta(
    'initialAmount',
  );
  @override
  late final GeneratedColumn<int> initialAmount = GeneratedColumn<int>(
    'initial_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _rateBpsMeta = const VerificationMeta(
    'rateBps',
  );
  @override
  late final GeneratedColumn<int> rateBps = GeneratedColumn<int>(
    'rate_bps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _openDateMeta = const VerificationMeta(
    'openDate',
  );
  @override
  late final GeneratedColumn<DateTime> openDate = GeneratedColumn<DateTime>(
    'open_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _capitalizationMeta = const VerificationMeta(
    'capitalization',
  );
  @override
  late final GeneratedColumn<bool> capitalization = GeneratedColumn<bool>(
    'capitalization',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("capitalization" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _monthlyTopUpMeta = const VerificationMeta(
    'monthlyTopUp',
  );
  @override
  late final GeneratedColumn<int> monthlyTopUp = GeneratedColumn<int>(
    'monthly_top_up',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _topUpDayMeta = const VerificationMeta(
    'topUpDay',
  );
  @override
  late final GeneratedColumn<int> topUpDay = GeneratedColumn<int>(
    'top_up_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isOtbasyMeta = const VerificationMeta(
    'isOtbasy',
  );
  @override
  late final GeneratedColumn<bool> isOtbasy = GeneratedColumn<bool>(
    'is_otbasy',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_otbasy" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _goalAmountMeta = const VerificationMeta(
    'goalAmount',
  );
  @override
  late final GeneratedColumn<int> goalAmount = GeneratedColumn<int>(
    'goal_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goalTitleMeta = const VerificationMeta(
    'goalTitle',
  );
  @override
  late final GeneratedColumn<String> goalTitle = GeneratedColumn<String>(
    'goal_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _closedMeta = const VerificationMeta('closed');
  @override
  late final GeneratedColumn<bool> closed = GeneratedColumn<bool>(
    'closed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("closed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    bank,
    currency,
    initialAmount,
    rateBps,
    openDate,
    endDate,
    capitalization,
    monthlyTopUp,
    topUpDay,
    isOtbasy,
    goalAmount,
    goalTitle,
    closed,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deposits';
  @override
  VerificationContext validateIntegrity(
    Insertable<Deposit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('bank')) {
      context.handle(
        _bankMeta,
        bank.isAcceptableOrUnknown(data['bank']!, _bankMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('initial_amount')) {
      context.handle(
        _initialAmountMeta,
        initialAmount.isAcceptableOrUnknown(
          data['initial_amount']!,
          _initialAmountMeta,
        ),
      );
    }
    if (data.containsKey('rate_bps')) {
      context.handle(
        _rateBpsMeta,
        rateBps.isAcceptableOrUnknown(data['rate_bps']!, _rateBpsMeta),
      );
    }
    if (data.containsKey('open_date')) {
      context.handle(
        _openDateMeta,
        openDate.isAcceptableOrUnknown(data['open_date']!, _openDateMeta),
      );
    } else if (isInserting) {
      context.missing(_openDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('capitalization')) {
      context.handle(
        _capitalizationMeta,
        capitalization.isAcceptableOrUnknown(
          data['capitalization']!,
          _capitalizationMeta,
        ),
      );
    }
    if (data.containsKey('monthly_top_up')) {
      context.handle(
        _monthlyTopUpMeta,
        monthlyTopUp.isAcceptableOrUnknown(
          data['monthly_top_up']!,
          _monthlyTopUpMeta,
        ),
      );
    }
    if (data.containsKey('top_up_day')) {
      context.handle(
        _topUpDayMeta,
        topUpDay.isAcceptableOrUnknown(data['top_up_day']!, _topUpDayMeta),
      );
    }
    if (data.containsKey('is_otbasy')) {
      context.handle(
        _isOtbasyMeta,
        isOtbasy.isAcceptableOrUnknown(data['is_otbasy']!, _isOtbasyMeta),
      );
    }
    if (data.containsKey('goal_amount')) {
      context.handle(
        _goalAmountMeta,
        goalAmount.isAcceptableOrUnknown(data['goal_amount']!, _goalAmountMeta),
      );
    }
    if (data.containsKey('goal_title')) {
      context.handle(
        _goalTitleMeta,
        goalTitle.isAcceptableOrUnknown(data['goal_title']!, _goalTitleMeta),
      );
    }
    if (data.containsKey('closed')) {
      context.handle(
        _closedMeta,
        closed.isAcceptableOrUnknown(data['closed']!, _closedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Deposit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Deposit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      bank: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      initialAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}initial_amount'],
      )!,
      rateBps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate_bps'],
      )!,
      openDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}open_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      ),
      capitalization: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}capitalization'],
      )!,
      monthlyTopUp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_top_up'],
      )!,
      topUpDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}top_up_day'],
      ),
      isOtbasy: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_otbasy'],
      )!,
      goalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_amount'],
      ),
      goalTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal_title'],
      ),
      closed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}closed'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DepositsTable createAlias(String alias) {
    return $DepositsTable(attachedDatabase, alias);
  }
}

class Deposit extends DataClass implements Insertable<Deposit> {
  final int id;
  final String name;
  final String? bank;
  final String currency;

  /// Сумма при открытии.
  final int initialAmount;
  final int rateBps;
  final DateTime openDate;
  final DateTime? endDate;
  final bool capitalization;

  /// Плановое ежемесячное пополнение (для прогноза и календаря).
  final int monthlyTopUp;
  final int? topUpDay;

  /// Отбасы банк: расширенная карточка.
  final bool isOtbasy;
  final int? goalAmount;
  final String? goalTitle;
  final bool closed;
  final DateTime createdAt;
  const Deposit({
    required this.id,
    required this.name,
    this.bank,
    required this.currency,
    required this.initialAmount,
    required this.rateBps,
    required this.openDate,
    this.endDate,
    required this.capitalization,
    required this.monthlyTopUp,
    this.topUpDay,
    required this.isOtbasy,
    this.goalAmount,
    this.goalTitle,
    required this.closed,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || bank != null) {
      map['bank'] = Variable<String>(bank);
    }
    map['currency'] = Variable<String>(currency);
    map['initial_amount'] = Variable<int>(initialAmount);
    map['rate_bps'] = Variable<int>(rateBps);
    map['open_date'] = Variable<DateTime>(openDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    map['capitalization'] = Variable<bool>(capitalization);
    map['monthly_top_up'] = Variable<int>(monthlyTopUp);
    if (!nullToAbsent || topUpDay != null) {
      map['top_up_day'] = Variable<int>(topUpDay);
    }
    map['is_otbasy'] = Variable<bool>(isOtbasy);
    if (!nullToAbsent || goalAmount != null) {
      map['goal_amount'] = Variable<int>(goalAmount);
    }
    if (!nullToAbsent || goalTitle != null) {
      map['goal_title'] = Variable<String>(goalTitle);
    }
    map['closed'] = Variable<bool>(closed);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DepositsCompanion toCompanion(bool nullToAbsent) {
    return DepositsCompanion(
      id: Value(id),
      name: Value(name),
      bank: bank == null && nullToAbsent ? const Value.absent() : Value(bank),
      currency: Value(currency),
      initialAmount: Value(initialAmount),
      rateBps: Value(rateBps),
      openDate: Value(openDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      capitalization: Value(capitalization),
      monthlyTopUp: Value(monthlyTopUp),
      topUpDay: topUpDay == null && nullToAbsent
          ? const Value.absent()
          : Value(topUpDay),
      isOtbasy: Value(isOtbasy),
      goalAmount: goalAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(goalAmount),
      goalTitle: goalTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(goalTitle),
      closed: Value(closed),
      createdAt: Value(createdAt),
    );
  }

  factory Deposit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Deposit(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      bank: serializer.fromJson<String?>(json['bank']),
      currency: serializer.fromJson<String>(json['currency']),
      initialAmount: serializer.fromJson<int>(json['initialAmount']),
      rateBps: serializer.fromJson<int>(json['rateBps']),
      openDate: serializer.fromJson<DateTime>(json['openDate']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      capitalization: serializer.fromJson<bool>(json['capitalization']),
      monthlyTopUp: serializer.fromJson<int>(json['monthlyTopUp']),
      topUpDay: serializer.fromJson<int?>(json['topUpDay']),
      isOtbasy: serializer.fromJson<bool>(json['isOtbasy']),
      goalAmount: serializer.fromJson<int?>(json['goalAmount']),
      goalTitle: serializer.fromJson<String?>(json['goalTitle']),
      closed: serializer.fromJson<bool>(json['closed']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'bank': serializer.toJson<String?>(bank),
      'currency': serializer.toJson<String>(currency),
      'initialAmount': serializer.toJson<int>(initialAmount),
      'rateBps': serializer.toJson<int>(rateBps),
      'openDate': serializer.toJson<DateTime>(openDate),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'capitalization': serializer.toJson<bool>(capitalization),
      'monthlyTopUp': serializer.toJson<int>(monthlyTopUp),
      'topUpDay': serializer.toJson<int?>(topUpDay),
      'isOtbasy': serializer.toJson<bool>(isOtbasy),
      'goalAmount': serializer.toJson<int?>(goalAmount),
      'goalTitle': serializer.toJson<String?>(goalTitle),
      'closed': serializer.toJson<bool>(closed),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Deposit copyWith({
    int? id,
    String? name,
    Value<String?> bank = const Value.absent(),
    String? currency,
    int? initialAmount,
    int? rateBps,
    DateTime? openDate,
    Value<DateTime?> endDate = const Value.absent(),
    bool? capitalization,
    int? monthlyTopUp,
    Value<int?> topUpDay = const Value.absent(),
    bool? isOtbasy,
    Value<int?> goalAmount = const Value.absent(),
    Value<String?> goalTitle = const Value.absent(),
    bool? closed,
    DateTime? createdAt,
  }) => Deposit(
    id: id ?? this.id,
    name: name ?? this.name,
    bank: bank.present ? bank.value : this.bank,
    currency: currency ?? this.currency,
    initialAmount: initialAmount ?? this.initialAmount,
    rateBps: rateBps ?? this.rateBps,
    openDate: openDate ?? this.openDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    capitalization: capitalization ?? this.capitalization,
    monthlyTopUp: monthlyTopUp ?? this.monthlyTopUp,
    topUpDay: topUpDay.present ? topUpDay.value : this.topUpDay,
    isOtbasy: isOtbasy ?? this.isOtbasy,
    goalAmount: goalAmount.present ? goalAmount.value : this.goalAmount,
    goalTitle: goalTitle.present ? goalTitle.value : this.goalTitle,
    closed: closed ?? this.closed,
    createdAt: createdAt ?? this.createdAt,
  );
  Deposit copyWithCompanion(DepositsCompanion data) {
    return Deposit(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      bank: data.bank.present ? data.bank.value : this.bank,
      currency: data.currency.present ? data.currency.value : this.currency,
      initialAmount: data.initialAmount.present
          ? data.initialAmount.value
          : this.initialAmount,
      rateBps: data.rateBps.present ? data.rateBps.value : this.rateBps,
      openDate: data.openDate.present ? data.openDate.value : this.openDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      capitalization: data.capitalization.present
          ? data.capitalization.value
          : this.capitalization,
      monthlyTopUp: data.monthlyTopUp.present
          ? data.monthlyTopUp.value
          : this.monthlyTopUp,
      topUpDay: data.topUpDay.present ? data.topUpDay.value : this.topUpDay,
      isOtbasy: data.isOtbasy.present ? data.isOtbasy.value : this.isOtbasy,
      goalAmount: data.goalAmount.present
          ? data.goalAmount.value
          : this.goalAmount,
      goalTitle: data.goalTitle.present ? data.goalTitle.value : this.goalTitle,
      closed: data.closed.present ? data.closed.value : this.closed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Deposit(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('bank: $bank, ')
          ..write('currency: $currency, ')
          ..write('initialAmount: $initialAmount, ')
          ..write('rateBps: $rateBps, ')
          ..write('openDate: $openDate, ')
          ..write('endDate: $endDate, ')
          ..write('capitalization: $capitalization, ')
          ..write('monthlyTopUp: $monthlyTopUp, ')
          ..write('topUpDay: $topUpDay, ')
          ..write('isOtbasy: $isOtbasy, ')
          ..write('goalAmount: $goalAmount, ')
          ..write('goalTitle: $goalTitle, ')
          ..write('closed: $closed, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    bank,
    currency,
    initialAmount,
    rateBps,
    openDate,
    endDate,
    capitalization,
    monthlyTopUp,
    topUpDay,
    isOtbasy,
    goalAmount,
    goalTitle,
    closed,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Deposit &&
          other.id == this.id &&
          other.name == this.name &&
          other.bank == this.bank &&
          other.currency == this.currency &&
          other.initialAmount == this.initialAmount &&
          other.rateBps == this.rateBps &&
          other.openDate == this.openDate &&
          other.endDate == this.endDate &&
          other.capitalization == this.capitalization &&
          other.monthlyTopUp == this.monthlyTopUp &&
          other.topUpDay == this.topUpDay &&
          other.isOtbasy == this.isOtbasy &&
          other.goalAmount == this.goalAmount &&
          other.goalTitle == this.goalTitle &&
          other.closed == this.closed &&
          other.createdAt == this.createdAt);
}

class DepositsCompanion extends UpdateCompanion<Deposit> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> bank;
  final Value<String> currency;
  final Value<int> initialAmount;
  final Value<int> rateBps;
  final Value<DateTime> openDate;
  final Value<DateTime?> endDate;
  final Value<bool> capitalization;
  final Value<int> monthlyTopUp;
  final Value<int?> topUpDay;
  final Value<bool> isOtbasy;
  final Value<int?> goalAmount;
  final Value<String?> goalTitle;
  final Value<bool> closed;
  final Value<DateTime> createdAt;
  const DepositsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.bank = const Value.absent(),
    this.currency = const Value.absent(),
    this.initialAmount = const Value.absent(),
    this.rateBps = const Value.absent(),
    this.openDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.capitalization = const Value.absent(),
    this.monthlyTopUp = const Value.absent(),
    this.topUpDay = const Value.absent(),
    this.isOtbasy = const Value.absent(),
    this.goalAmount = const Value.absent(),
    this.goalTitle = const Value.absent(),
    this.closed = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  DepositsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.bank = const Value.absent(),
    this.currency = const Value.absent(),
    this.initialAmount = const Value.absent(),
    this.rateBps = const Value.absent(),
    required DateTime openDate,
    this.endDate = const Value.absent(),
    this.capitalization = const Value.absent(),
    this.monthlyTopUp = const Value.absent(),
    this.topUpDay = const Value.absent(),
    this.isOtbasy = const Value.absent(),
    this.goalAmount = const Value.absent(),
    this.goalTitle = const Value.absent(),
    this.closed = const Value.absent(),
    required DateTime createdAt,
  }) : name = Value(name),
       openDate = Value(openDate),
       createdAt = Value(createdAt);
  static Insertable<Deposit> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? bank,
    Expression<String>? currency,
    Expression<int>? initialAmount,
    Expression<int>? rateBps,
    Expression<DateTime>? openDate,
    Expression<DateTime>? endDate,
    Expression<bool>? capitalization,
    Expression<int>? monthlyTopUp,
    Expression<int>? topUpDay,
    Expression<bool>? isOtbasy,
    Expression<int>? goalAmount,
    Expression<String>? goalTitle,
    Expression<bool>? closed,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (bank != null) 'bank': bank,
      if (currency != null) 'currency': currency,
      if (initialAmount != null) 'initial_amount': initialAmount,
      if (rateBps != null) 'rate_bps': rateBps,
      if (openDate != null) 'open_date': openDate,
      if (endDate != null) 'end_date': endDate,
      if (capitalization != null) 'capitalization': capitalization,
      if (monthlyTopUp != null) 'monthly_top_up': monthlyTopUp,
      if (topUpDay != null) 'top_up_day': topUpDay,
      if (isOtbasy != null) 'is_otbasy': isOtbasy,
      if (goalAmount != null) 'goal_amount': goalAmount,
      if (goalTitle != null) 'goal_title': goalTitle,
      if (closed != null) 'closed': closed,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  DepositsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? bank,
    Value<String>? currency,
    Value<int>? initialAmount,
    Value<int>? rateBps,
    Value<DateTime>? openDate,
    Value<DateTime?>? endDate,
    Value<bool>? capitalization,
    Value<int>? monthlyTopUp,
    Value<int?>? topUpDay,
    Value<bool>? isOtbasy,
    Value<int?>? goalAmount,
    Value<String?>? goalTitle,
    Value<bool>? closed,
    Value<DateTime>? createdAt,
  }) {
    return DepositsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      bank: bank ?? this.bank,
      currency: currency ?? this.currency,
      initialAmount: initialAmount ?? this.initialAmount,
      rateBps: rateBps ?? this.rateBps,
      openDate: openDate ?? this.openDate,
      endDate: endDate ?? this.endDate,
      capitalization: capitalization ?? this.capitalization,
      monthlyTopUp: monthlyTopUp ?? this.monthlyTopUp,
      topUpDay: topUpDay ?? this.topUpDay,
      isOtbasy: isOtbasy ?? this.isOtbasy,
      goalAmount: goalAmount ?? this.goalAmount,
      goalTitle: goalTitle ?? this.goalTitle,
      closed: closed ?? this.closed,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (bank.present) {
      map['bank'] = Variable<String>(bank.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (initialAmount.present) {
      map['initial_amount'] = Variable<int>(initialAmount.value);
    }
    if (rateBps.present) {
      map['rate_bps'] = Variable<int>(rateBps.value);
    }
    if (openDate.present) {
      map['open_date'] = Variable<DateTime>(openDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (capitalization.present) {
      map['capitalization'] = Variable<bool>(capitalization.value);
    }
    if (monthlyTopUp.present) {
      map['monthly_top_up'] = Variable<int>(monthlyTopUp.value);
    }
    if (topUpDay.present) {
      map['top_up_day'] = Variable<int>(topUpDay.value);
    }
    if (isOtbasy.present) {
      map['is_otbasy'] = Variable<bool>(isOtbasy.value);
    }
    if (goalAmount.present) {
      map['goal_amount'] = Variable<int>(goalAmount.value);
    }
    if (goalTitle.present) {
      map['goal_title'] = Variable<String>(goalTitle.value);
    }
    if (closed.present) {
      map['closed'] = Variable<bool>(closed.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DepositsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('bank: $bank, ')
          ..write('currency: $currency, ')
          ..write('initialAmount: $initialAmount, ')
          ..write('rateBps: $rateBps, ')
          ..write('openDate: $openDate, ')
          ..write('endDate: $endDate, ')
          ..write('capitalization: $capitalization, ')
          ..write('monthlyTopUp: $monthlyTopUp, ')
          ..write('topUpDay: $topUpDay, ')
          ..write('isOtbasy: $isOtbasy, ')
          ..write('goalAmount: $goalAmount, ')
          ..write('goalTitle: $goalTitle, ')
          ..write('closed: $closed, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $DepositOperationsTable extends DepositOperations
    with TableInfo<$DepositOperationsTable, DepositOperation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DepositOperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _depositIdMeta = const VerificationMeta(
    'depositId',
  );
  @override
  late final GeneratedColumn<int> depositId = GeneratedColumn<int>(
    'deposit_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES deposits (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    check: () => ComparableExpr(amount).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
    'account_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    depositId,
    type,
    amount,
    date,
    accountId,
    comment,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deposit_operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<DepositOperation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('deposit_id')) {
      context.handle(
        _depositIdMeta,
        depositId.isAcceptableOrUnknown(data['deposit_id']!, _depositIdMeta),
      );
    } else if (isInserting) {
      context.missing(_depositIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DepositOperation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DepositOperation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      depositId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deposit_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}account_id'],
      ),
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
    );
  }

  @override
  $DepositOperationsTable createAlias(String alias) {
    return $DepositOperationsTable(attachedDatabase, alias);
  }
}

class DepositOperation extends DataClass
    implements Insertable<DepositOperation> {
  final int id;
  final int depositId;

  /// topup | withdrawal
  final String type;
  final int amount;
  final DateTime date;

  /// Счёт-источник/получатель. Перевод между своими средствами — не расход.
  final int? accountId;
  final String? comment;
  const DepositOperation({
    required this.id,
    required this.depositId,
    required this.type,
    required this.amount,
    required this.date,
    this.accountId,
    this.comment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['deposit_id'] = Variable<int>(depositId);
    map['type'] = Variable<String>(type);
    map['amount'] = Variable<int>(amount);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<int>(accountId);
    }
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    return map;
  }

  DepositOperationsCompanion toCompanion(bool nullToAbsent) {
    return DepositOperationsCompanion(
      id: Value(id),
      depositId: Value(depositId),
      type: Value(type),
      amount: Value(amount),
      date: Value(date),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
    );
  }

  factory DepositOperation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DepositOperation(
      id: serializer.fromJson<int>(json['id']),
      depositId: serializer.fromJson<int>(json['depositId']),
      type: serializer.fromJson<String>(json['type']),
      amount: serializer.fromJson<int>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
      accountId: serializer.fromJson<int?>(json['accountId']),
      comment: serializer.fromJson<String?>(json['comment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'depositId': serializer.toJson<int>(depositId),
      'type': serializer.toJson<String>(type),
      'amount': serializer.toJson<int>(amount),
      'date': serializer.toJson<DateTime>(date),
      'accountId': serializer.toJson<int?>(accountId),
      'comment': serializer.toJson<String?>(comment),
    };
  }

  DepositOperation copyWith({
    int? id,
    int? depositId,
    String? type,
    int? amount,
    DateTime? date,
    Value<int?> accountId = const Value.absent(),
    Value<String?> comment = const Value.absent(),
  }) => DepositOperation(
    id: id ?? this.id,
    depositId: depositId ?? this.depositId,
    type: type ?? this.type,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    accountId: accountId.present ? accountId.value : this.accountId,
    comment: comment.present ? comment.value : this.comment,
  );
  DepositOperation copyWithCompanion(DepositOperationsCompanion data) {
    return DepositOperation(
      id: data.id.present ? data.id.value : this.id,
      depositId: data.depositId.present ? data.depositId.value : this.depositId,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      comment: data.comment.present ? data.comment.value : this.comment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DepositOperation(')
          ..write('id: $id, ')
          ..write('depositId: $depositId, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('accountId: $accountId, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, depositId, type, amount, date, accountId, comment);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DepositOperation &&
          other.id == this.id &&
          other.depositId == this.depositId &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.accountId == this.accountId &&
          other.comment == this.comment);
}

class DepositOperationsCompanion extends UpdateCompanion<DepositOperation> {
  final Value<int> id;
  final Value<int> depositId;
  final Value<String> type;
  final Value<int> amount;
  final Value<DateTime> date;
  final Value<int?> accountId;
  final Value<String?> comment;
  const DepositOperationsCompanion({
    this.id = const Value.absent(),
    this.depositId = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.accountId = const Value.absent(),
    this.comment = const Value.absent(),
  });
  DepositOperationsCompanion.insert({
    this.id = const Value.absent(),
    required int depositId,
    required String type,
    required int amount,
    required DateTime date,
    this.accountId = const Value.absent(),
    this.comment = const Value.absent(),
  }) : depositId = Value(depositId),
       type = Value(type),
       amount = Value(amount),
       date = Value(date);
  static Insertable<DepositOperation> custom({
    Expression<int>? id,
    Expression<int>? depositId,
    Expression<String>? type,
    Expression<int>? amount,
    Expression<DateTime>? date,
    Expression<int>? accountId,
    Expression<String>? comment,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (depositId != null) 'deposit_id': depositId,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (accountId != null) 'account_id': accountId,
      if (comment != null) 'comment': comment,
    });
  }

  DepositOperationsCompanion copyWith({
    Value<int>? id,
    Value<int>? depositId,
    Value<String>? type,
    Value<int>? amount,
    Value<DateTime>? date,
    Value<int?>? accountId,
    Value<String?>? comment,
  }) {
    return DepositOperationsCompanion(
      id: id ?? this.id,
      depositId: depositId ?? this.depositId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      accountId: accountId ?? this.accountId,
      comment: comment ?? this.comment,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (depositId.present) {
      map['deposit_id'] = Variable<int>(depositId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DepositOperationsCompanion(')
          ..write('id: $id, ')
          ..write('depositId: $depositId, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('accountId: $accountId, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }
}

class $DepositInterestHistoryTable extends DepositInterestHistory
    with TableInfo<$DepositInterestHistoryTable, DepositInterest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DepositInterestHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _depositIdMeta = const VerificationMeta(
    'depositId',
  );
  @override
  late final GeneratedColumn<int> depositId = GeneratedColumn<int>(
    'deposit_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES deposits (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _capitalizedMeta = const VerificationMeta(
    'capitalized',
  );
  @override
  late final GeneratedColumn<bool> capitalized = GeneratedColumn<bool>(
    'capitalized',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("capitalized" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _payoutAccountIdMeta = const VerificationMeta(
    'payoutAccountId',
  );
  @override
  late final GeneratedColumn<int> payoutAccountId = GeneratedColumn<int>(
    'payout_account_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    depositId,
    amount,
    date,
    capitalized,
    payoutAccountId,
    comment,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deposit_interest_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<DepositInterest> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('deposit_id')) {
      context.handle(
        _depositIdMeta,
        depositId.isAcceptableOrUnknown(data['deposit_id']!, _depositIdMeta),
      );
    } else if (isInserting) {
      context.missing(_depositIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('capitalized')) {
      context.handle(
        _capitalizedMeta,
        capitalized.isAcceptableOrUnknown(
          data['capitalized']!,
          _capitalizedMeta,
        ),
      );
    }
    if (data.containsKey('payout_account_id')) {
      context.handle(
        _payoutAccountIdMeta,
        payoutAccountId.isAcceptableOrUnknown(
          data['payout_account_id']!,
          _payoutAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DepositInterest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DepositInterest(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      depositId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deposit_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      capitalized: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}capitalized'],
      )!,
      payoutAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}payout_account_id'],
      ),
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
    );
  }

  @override
  $DepositInterestHistoryTable createAlias(String alias) {
    return $DepositInterestHistoryTable(attachedDatabase, alias);
  }
}

class DepositInterest extends DataClass implements Insertable<DepositInterest> {
  final int id;
  final int depositId;
  final int amount;
  final DateTime date;

  /// true — капитализировано (увеличивает депозит), false — выплачено.
  final bool capitalized;
  final int? payoutAccountId;
  final String? comment;
  const DepositInterest({
    required this.id,
    required this.depositId,
    required this.amount,
    required this.date,
    required this.capitalized,
    this.payoutAccountId,
    this.comment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['deposit_id'] = Variable<int>(depositId);
    map['amount'] = Variable<int>(amount);
    map['date'] = Variable<DateTime>(date);
    map['capitalized'] = Variable<bool>(capitalized);
    if (!nullToAbsent || payoutAccountId != null) {
      map['payout_account_id'] = Variable<int>(payoutAccountId);
    }
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    return map;
  }

  DepositInterestHistoryCompanion toCompanion(bool nullToAbsent) {
    return DepositInterestHistoryCompanion(
      id: Value(id),
      depositId: Value(depositId),
      amount: Value(amount),
      date: Value(date),
      capitalized: Value(capitalized),
      payoutAccountId: payoutAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(payoutAccountId),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
    );
  }

  factory DepositInterest.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DepositInterest(
      id: serializer.fromJson<int>(json['id']),
      depositId: serializer.fromJson<int>(json['depositId']),
      amount: serializer.fromJson<int>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
      capitalized: serializer.fromJson<bool>(json['capitalized']),
      payoutAccountId: serializer.fromJson<int?>(json['payoutAccountId']),
      comment: serializer.fromJson<String?>(json['comment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'depositId': serializer.toJson<int>(depositId),
      'amount': serializer.toJson<int>(amount),
      'date': serializer.toJson<DateTime>(date),
      'capitalized': serializer.toJson<bool>(capitalized),
      'payoutAccountId': serializer.toJson<int?>(payoutAccountId),
      'comment': serializer.toJson<String?>(comment),
    };
  }

  DepositInterest copyWith({
    int? id,
    int? depositId,
    int? amount,
    DateTime? date,
    bool? capitalized,
    Value<int?> payoutAccountId = const Value.absent(),
    Value<String?> comment = const Value.absent(),
  }) => DepositInterest(
    id: id ?? this.id,
    depositId: depositId ?? this.depositId,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    capitalized: capitalized ?? this.capitalized,
    payoutAccountId: payoutAccountId.present
        ? payoutAccountId.value
        : this.payoutAccountId,
    comment: comment.present ? comment.value : this.comment,
  );
  DepositInterest copyWithCompanion(DepositInterestHistoryCompanion data) {
    return DepositInterest(
      id: data.id.present ? data.id.value : this.id,
      depositId: data.depositId.present ? data.depositId.value : this.depositId,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      capitalized: data.capitalized.present
          ? data.capitalized.value
          : this.capitalized,
      payoutAccountId: data.payoutAccountId.present
          ? data.payoutAccountId.value
          : this.payoutAccountId,
      comment: data.comment.present ? data.comment.value : this.comment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DepositInterest(')
          ..write('id: $id, ')
          ..write('depositId: $depositId, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('capitalized: $capitalized, ')
          ..write('payoutAccountId: $payoutAccountId, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    depositId,
    amount,
    date,
    capitalized,
    payoutAccountId,
    comment,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DepositInterest &&
          other.id == this.id &&
          other.depositId == this.depositId &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.capitalized == this.capitalized &&
          other.payoutAccountId == this.payoutAccountId &&
          other.comment == this.comment);
}

class DepositInterestHistoryCompanion extends UpdateCompanion<DepositInterest> {
  final Value<int> id;
  final Value<int> depositId;
  final Value<int> amount;
  final Value<DateTime> date;
  final Value<bool> capitalized;
  final Value<int?> payoutAccountId;
  final Value<String?> comment;
  const DepositInterestHistoryCompanion({
    this.id = const Value.absent(),
    this.depositId = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.capitalized = const Value.absent(),
    this.payoutAccountId = const Value.absent(),
    this.comment = const Value.absent(),
  });
  DepositInterestHistoryCompanion.insert({
    this.id = const Value.absent(),
    required int depositId,
    required int amount,
    required DateTime date,
    this.capitalized = const Value.absent(),
    this.payoutAccountId = const Value.absent(),
    this.comment = const Value.absent(),
  }) : depositId = Value(depositId),
       amount = Value(amount),
       date = Value(date);
  static Insertable<DepositInterest> custom({
    Expression<int>? id,
    Expression<int>? depositId,
    Expression<int>? amount,
    Expression<DateTime>? date,
    Expression<bool>? capitalized,
    Expression<int>? payoutAccountId,
    Expression<String>? comment,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (depositId != null) 'deposit_id': depositId,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (capitalized != null) 'capitalized': capitalized,
      if (payoutAccountId != null) 'payout_account_id': payoutAccountId,
      if (comment != null) 'comment': comment,
    });
  }

  DepositInterestHistoryCompanion copyWith({
    Value<int>? id,
    Value<int>? depositId,
    Value<int>? amount,
    Value<DateTime>? date,
    Value<bool>? capitalized,
    Value<int?>? payoutAccountId,
    Value<String?>? comment,
  }) {
    return DepositInterestHistoryCompanion(
      id: id ?? this.id,
      depositId: depositId ?? this.depositId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      capitalized: capitalized ?? this.capitalized,
      payoutAccountId: payoutAccountId ?? this.payoutAccountId,
      comment: comment ?? this.comment,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (depositId.present) {
      map['deposit_id'] = Variable<int>(depositId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (capitalized.present) {
      map['capitalized'] = Variable<bool>(capitalized.value);
    }
    if (payoutAccountId.present) {
      map['payout_account_id'] = Variable<int>(payoutAccountId.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DepositInterestHistoryCompanion(')
          ..write('id: $id, ')
          ..write('depositId: $depositId, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('capitalized: $capitalized, ')
          ..write('payoutAccountId: $payoutAccountId, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }
}

class $GovernmentBonusHistoryTable extends GovernmentBonusHistory
    with TableInfo<$GovernmentBonusHistoryTable, GovernmentBonus> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GovernmentBonusHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _depositIdMeta = const VerificationMeta(
    'depositId',
  );
  @override
  late final GeneratedColumn<int> depositId = GeneratedColumn<int>(
    'deposit_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES deposits (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _percentBpsMeta = const VerificationMeta(
    'percentBps',
  );
  @override
  late final GeneratedColumn<int> percentBps = GeneratedColumn<int>(
    'percent_bps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _annualLimitMeta = const VerificationMeta(
    'annualLimit',
  );
  @override
  late final GeneratedColumn<int> annualLimit = GeneratedColumn<int>(
    'annual_limit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _calculatedAmountMeta = const VerificationMeta(
    'calculatedAmount',
  );
  @override
  late final GeneratedColumn<int> calculatedAmount = GeneratedColumn<int>(
    'calculated_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _actualAmountMeta = const VerificationMeta(
    'actualAmount',
  );
  @override
  late final GeneratedColumn<int> actualAmount = GeneratedColumn<int>(
    'actual_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accruedDateMeta = const VerificationMeta(
    'accruedDate',
  );
  @override
  late final GeneratedColumn<DateTime> accruedDate = GeneratedColumn<DateTime>(
    'accrued_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    depositId,
    year,
    percentBps,
    annualLimit,
    calculatedAmount,
    actualAmount,
    accruedDate,
    comment,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'government_bonus_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<GovernmentBonus> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('deposit_id')) {
      context.handle(
        _depositIdMeta,
        depositId.isAcceptableOrUnknown(data['deposit_id']!, _depositIdMeta),
      );
    } else if (isInserting) {
      context.missing(_depositIdMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('percent_bps')) {
      context.handle(
        _percentBpsMeta,
        percentBps.isAcceptableOrUnknown(data['percent_bps']!, _percentBpsMeta),
      );
    } else if (isInserting) {
      context.missing(_percentBpsMeta);
    }
    if (data.containsKey('annual_limit')) {
      context.handle(
        _annualLimitMeta,
        annualLimit.isAcceptableOrUnknown(
          data['annual_limit']!,
          _annualLimitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_annualLimitMeta);
    }
    if (data.containsKey('calculated_amount')) {
      context.handle(
        _calculatedAmountMeta,
        calculatedAmount.isAcceptableOrUnknown(
          data['calculated_amount']!,
          _calculatedAmountMeta,
        ),
      );
    }
    if (data.containsKey('actual_amount')) {
      context.handle(
        _actualAmountMeta,
        actualAmount.isAcceptableOrUnknown(
          data['actual_amount']!,
          _actualAmountMeta,
        ),
      );
    }
    if (data.containsKey('accrued_date')) {
      context.handle(
        _accruedDateMeta,
        accruedDate.isAcceptableOrUnknown(
          data['accrued_date']!,
          _accruedDateMeta,
        ),
      );
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {depositId, year},
  ];
  @override
  GovernmentBonus map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GovernmentBonus(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      depositId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deposit_id'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      percentBps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}percent_bps'],
      )!,
      annualLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}annual_limit'],
      )!,
      calculatedAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}calculated_amount'],
      )!,
      actualAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_amount'],
      ),
      accruedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}accrued_date'],
      ),
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
    );
  }

  @override
  $GovernmentBonusHistoryTable createAlias(String alias) {
    return $GovernmentBonusHistoryTable(attachedDatabase, alias);
  }
}

class GovernmentBonus extends DataClass implements Insertable<GovernmentBonus> {
  final int id;
  final int depositId;
  final int year;
  final int percentBps;

  /// Годовой лимит взносов, на которые начисляется премия.
  final int annualLimit;

  /// Предварительный расчёт (не является полученными деньгами).
  final int calculatedAmount;

  /// Фактически начисленная сумма. NULL — ещё не начислено.
  final int? actualAmount;
  final DateTime? accruedDate;
  final String? comment;
  const GovernmentBonus({
    required this.id,
    required this.depositId,
    required this.year,
    required this.percentBps,
    required this.annualLimit,
    required this.calculatedAmount,
    this.actualAmount,
    this.accruedDate,
    this.comment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['deposit_id'] = Variable<int>(depositId);
    map['year'] = Variable<int>(year);
    map['percent_bps'] = Variable<int>(percentBps);
    map['annual_limit'] = Variable<int>(annualLimit);
    map['calculated_amount'] = Variable<int>(calculatedAmount);
    if (!nullToAbsent || actualAmount != null) {
      map['actual_amount'] = Variable<int>(actualAmount);
    }
    if (!nullToAbsent || accruedDate != null) {
      map['accrued_date'] = Variable<DateTime>(accruedDate);
    }
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    return map;
  }

  GovernmentBonusHistoryCompanion toCompanion(bool nullToAbsent) {
    return GovernmentBonusHistoryCompanion(
      id: Value(id),
      depositId: Value(depositId),
      year: Value(year),
      percentBps: Value(percentBps),
      annualLimit: Value(annualLimit),
      calculatedAmount: Value(calculatedAmount),
      actualAmount: actualAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(actualAmount),
      accruedDate: accruedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(accruedDate),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
    );
  }

  factory GovernmentBonus.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GovernmentBonus(
      id: serializer.fromJson<int>(json['id']),
      depositId: serializer.fromJson<int>(json['depositId']),
      year: serializer.fromJson<int>(json['year']),
      percentBps: serializer.fromJson<int>(json['percentBps']),
      annualLimit: serializer.fromJson<int>(json['annualLimit']),
      calculatedAmount: serializer.fromJson<int>(json['calculatedAmount']),
      actualAmount: serializer.fromJson<int?>(json['actualAmount']),
      accruedDate: serializer.fromJson<DateTime?>(json['accruedDate']),
      comment: serializer.fromJson<String?>(json['comment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'depositId': serializer.toJson<int>(depositId),
      'year': serializer.toJson<int>(year),
      'percentBps': serializer.toJson<int>(percentBps),
      'annualLimit': serializer.toJson<int>(annualLimit),
      'calculatedAmount': serializer.toJson<int>(calculatedAmount),
      'actualAmount': serializer.toJson<int?>(actualAmount),
      'accruedDate': serializer.toJson<DateTime?>(accruedDate),
      'comment': serializer.toJson<String?>(comment),
    };
  }

  GovernmentBonus copyWith({
    int? id,
    int? depositId,
    int? year,
    int? percentBps,
    int? annualLimit,
    int? calculatedAmount,
    Value<int?> actualAmount = const Value.absent(),
    Value<DateTime?> accruedDate = const Value.absent(),
    Value<String?> comment = const Value.absent(),
  }) => GovernmentBonus(
    id: id ?? this.id,
    depositId: depositId ?? this.depositId,
    year: year ?? this.year,
    percentBps: percentBps ?? this.percentBps,
    annualLimit: annualLimit ?? this.annualLimit,
    calculatedAmount: calculatedAmount ?? this.calculatedAmount,
    actualAmount: actualAmount.present ? actualAmount.value : this.actualAmount,
    accruedDate: accruedDate.present ? accruedDate.value : this.accruedDate,
    comment: comment.present ? comment.value : this.comment,
  );
  GovernmentBonus copyWithCompanion(GovernmentBonusHistoryCompanion data) {
    return GovernmentBonus(
      id: data.id.present ? data.id.value : this.id,
      depositId: data.depositId.present ? data.depositId.value : this.depositId,
      year: data.year.present ? data.year.value : this.year,
      percentBps: data.percentBps.present
          ? data.percentBps.value
          : this.percentBps,
      annualLimit: data.annualLimit.present
          ? data.annualLimit.value
          : this.annualLimit,
      calculatedAmount: data.calculatedAmount.present
          ? data.calculatedAmount.value
          : this.calculatedAmount,
      actualAmount: data.actualAmount.present
          ? data.actualAmount.value
          : this.actualAmount,
      accruedDate: data.accruedDate.present
          ? data.accruedDate.value
          : this.accruedDate,
      comment: data.comment.present ? data.comment.value : this.comment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GovernmentBonus(')
          ..write('id: $id, ')
          ..write('depositId: $depositId, ')
          ..write('year: $year, ')
          ..write('percentBps: $percentBps, ')
          ..write('annualLimit: $annualLimit, ')
          ..write('calculatedAmount: $calculatedAmount, ')
          ..write('actualAmount: $actualAmount, ')
          ..write('accruedDate: $accruedDate, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    depositId,
    year,
    percentBps,
    annualLimit,
    calculatedAmount,
    actualAmount,
    accruedDate,
    comment,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GovernmentBonus &&
          other.id == this.id &&
          other.depositId == this.depositId &&
          other.year == this.year &&
          other.percentBps == this.percentBps &&
          other.annualLimit == this.annualLimit &&
          other.calculatedAmount == this.calculatedAmount &&
          other.actualAmount == this.actualAmount &&
          other.accruedDate == this.accruedDate &&
          other.comment == this.comment);
}

class GovernmentBonusHistoryCompanion extends UpdateCompanion<GovernmentBonus> {
  final Value<int> id;
  final Value<int> depositId;
  final Value<int> year;
  final Value<int> percentBps;
  final Value<int> annualLimit;
  final Value<int> calculatedAmount;
  final Value<int?> actualAmount;
  final Value<DateTime?> accruedDate;
  final Value<String?> comment;
  const GovernmentBonusHistoryCompanion({
    this.id = const Value.absent(),
    this.depositId = const Value.absent(),
    this.year = const Value.absent(),
    this.percentBps = const Value.absent(),
    this.annualLimit = const Value.absent(),
    this.calculatedAmount = const Value.absent(),
    this.actualAmount = const Value.absent(),
    this.accruedDate = const Value.absent(),
    this.comment = const Value.absent(),
  });
  GovernmentBonusHistoryCompanion.insert({
    this.id = const Value.absent(),
    required int depositId,
    required int year,
    required int percentBps,
    required int annualLimit,
    this.calculatedAmount = const Value.absent(),
    this.actualAmount = const Value.absent(),
    this.accruedDate = const Value.absent(),
    this.comment = const Value.absent(),
  }) : depositId = Value(depositId),
       year = Value(year),
       percentBps = Value(percentBps),
       annualLimit = Value(annualLimit);
  static Insertable<GovernmentBonus> custom({
    Expression<int>? id,
    Expression<int>? depositId,
    Expression<int>? year,
    Expression<int>? percentBps,
    Expression<int>? annualLimit,
    Expression<int>? calculatedAmount,
    Expression<int>? actualAmount,
    Expression<DateTime>? accruedDate,
    Expression<String>? comment,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (depositId != null) 'deposit_id': depositId,
      if (year != null) 'year': year,
      if (percentBps != null) 'percent_bps': percentBps,
      if (annualLimit != null) 'annual_limit': annualLimit,
      if (calculatedAmount != null) 'calculated_amount': calculatedAmount,
      if (actualAmount != null) 'actual_amount': actualAmount,
      if (accruedDate != null) 'accrued_date': accruedDate,
      if (comment != null) 'comment': comment,
    });
  }

  GovernmentBonusHistoryCompanion copyWith({
    Value<int>? id,
    Value<int>? depositId,
    Value<int>? year,
    Value<int>? percentBps,
    Value<int>? annualLimit,
    Value<int>? calculatedAmount,
    Value<int?>? actualAmount,
    Value<DateTime?>? accruedDate,
    Value<String?>? comment,
  }) {
    return GovernmentBonusHistoryCompanion(
      id: id ?? this.id,
      depositId: depositId ?? this.depositId,
      year: year ?? this.year,
      percentBps: percentBps ?? this.percentBps,
      annualLimit: annualLimit ?? this.annualLimit,
      calculatedAmount: calculatedAmount ?? this.calculatedAmount,
      actualAmount: actualAmount ?? this.actualAmount,
      accruedDate: accruedDate ?? this.accruedDate,
      comment: comment ?? this.comment,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (depositId.present) {
      map['deposit_id'] = Variable<int>(depositId.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (percentBps.present) {
      map['percent_bps'] = Variable<int>(percentBps.value);
    }
    if (annualLimit.present) {
      map['annual_limit'] = Variable<int>(annualLimit.value);
    }
    if (calculatedAmount.present) {
      map['calculated_amount'] = Variable<int>(calculatedAmount.value);
    }
    if (actualAmount.present) {
      map['actual_amount'] = Variable<int>(actualAmount.value);
    }
    if (accruedDate.present) {
      map['accrued_date'] = Variable<DateTime>(accruedDate.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GovernmentBonusHistoryCompanion(')
          ..write('id: $id, ')
          ..write('depositId: $depositId, ')
          ..write('year: $year, ')
          ..write('percentBps: $percentBps, ')
          ..write('annualLimit: $annualLimit, ')
          ..write('calculatedAmount: $calculatedAmount, ')
          ..write('actualAmount: $actualAmount, ')
          ..write('accruedDate: $accruedDate, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }
}

class $InvestmentPositionsTable extends InvestmentPositions
    with TableInfo<$InvestmentPositionsTable, InvestmentPosition> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvestmentPositionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _companyMeta = const VerificationMeta(
    'company',
  );
  @override
  late final GeneratedColumn<String> company = GeneratedColumn<String>(
    'company',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tickerMeta = const VerificationMeta('ticker');
  @override
  late final GeneratedColumn<String> ticker = GeneratedColumn<String>(
    'ticker',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exchangeMeta = const VerificationMeta(
    'exchange',
  );
  @override
  late final GeneratedColumn<String> exchange = GeneratedColumn<String>(
    'exchange',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('KZT'),
  );
  static const VerificationMeta _currentPriceMeta = const VerificationMeta(
    'currentPrice',
  );
  @override
  late final GeneratedColumn<int> currentPrice = GeneratedColumn<int>(
    'current_price',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceUpdatedAtMeta = const VerificationMeta(
    'priceUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> priceUpdatedAt =
      GeneratedColumn<DateTime>(
        'price_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    company,
    ticker,
    exchange,
    currency,
    currentPrice,
    priceUpdatedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'investment_positions';
  @override
  VerificationContext validateIntegrity(
    Insertable<InvestmentPosition> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('company')) {
      context.handle(
        _companyMeta,
        company.isAcceptableOrUnknown(data['company']!, _companyMeta),
      );
    } else if (isInserting) {
      context.missing(_companyMeta);
    }
    if (data.containsKey('ticker')) {
      context.handle(
        _tickerMeta,
        ticker.isAcceptableOrUnknown(data['ticker']!, _tickerMeta),
      );
    } else if (isInserting) {
      context.missing(_tickerMeta);
    }
    if (data.containsKey('exchange')) {
      context.handle(
        _exchangeMeta,
        exchange.isAcceptableOrUnknown(data['exchange']!, _exchangeMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('current_price')) {
      context.handle(
        _currentPriceMeta,
        currentPrice.isAcceptableOrUnknown(
          data['current_price']!,
          _currentPriceMeta,
        ),
      );
    }
    if (data.containsKey('price_updated_at')) {
      context.handle(
        _priceUpdatedAtMeta,
        priceUpdatedAt.isAcceptableOrUnknown(
          data['price_updated_at']!,
          _priceUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InvestmentPosition map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvestmentPosition(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      company: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}company'],
      )!,
      ticker: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ticker'],
      )!,
      exchange: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exchange'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      currentPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_price'],
      ),
      priceUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}price_updated_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $InvestmentPositionsTable createAlias(String alias) {
    return $InvestmentPositionsTable(attachedDatabase, alias);
  }
}

class InvestmentPosition extends DataClass
    implements Insertable<InvestmentPosition> {
  final int id;
  final String company;
  final String ticker;
  final String? exchange;
  final String currency;

  /// Текущая цена вводится вручную. NULL — цена не указана.
  final int? currentPrice;
  final DateTime? priceUpdatedAt;
  final DateTime createdAt;
  const InvestmentPosition({
    required this.id,
    required this.company,
    required this.ticker,
    this.exchange,
    required this.currency,
    this.currentPrice,
    this.priceUpdatedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['company'] = Variable<String>(company);
    map['ticker'] = Variable<String>(ticker);
    if (!nullToAbsent || exchange != null) {
      map['exchange'] = Variable<String>(exchange);
    }
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || currentPrice != null) {
      map['current_price'] = Variable<int>(currentPrice);
    }
    if (!nullToAbsent || priceUpdatedAt != null) {
      map['price_updated_at'] = Variable<DateTime>(priceUpdatedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  InvestmentPositionsCompanion toCompanion(bool nullToAbsent) {
    return InvestmentPositionsCompanion(
      id: Value(id),
      company: Value(company),
      ticker: Value(ticker),
      exchange: exchange == null && nullToAbsent
          ? const Value.absent()
          : Value(exchange),
      currency: Value(currency),
      currentPrice: currentPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(currentPrice),
      priceUpdatedAt: priceUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(priceUpdatedAt),
      createdAt: Value(createdAt),
    );
  }

  factory InvestmentPosition.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvestmentPosition(
      id: serializer.fromJson<int>(json['id']),
      company: serializer.fromJson<String>(json['company']),
      ticker: serializer.fromJson<String>(json['ticker']),
      exchange: serializer.fromJson<String?>(json['exchange']),
      currency: serializer.fromJson<String>(json['currency']),
      currentPrice: serializer.fromJson<int?>(json['currentPrice']),
      priceUpdatedAt: serializer.fromJson<DateTime?>(json['priceUpdatedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'company': serializer.toJson<String>(company),
      'ticker': serializer.toJson<String>(ticker),
      'exchange': serializer.toJson<String?>(exchange),
      'currency': serializer.toJson<String>(currency),
      'currentPrice': serializer.toJson<int?>(currentPrice),
      'priceUpdatedAt': serializer.toJson<DateTime?>(priceUpdatedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  InvestmentPosition copyWith({
    int? id,
    String? company,
    String? ticker,
    Value<String?> exchange = const Value.absent(),
    String? currency,
    Value<int?> currentPrice = const Value.absent(),
    Value<DateTime?> priceUpdatedAt = const Value.absent(),
    DateTime? createdAt,
  }) => InvestmentPosition(
    id: id ?? this.id,
    company: company ?? this.company,
    ticker: ticker ?? this.ticker,
    exchange: exchange.present ? exchange.value : this.exchange,
    currency: currency ?? this.currency,
    currentPrice: currentPrice.present ? currentPrice.value : this.currentPrice,
    priceUpdatedAt: priceUpdatedAt.present
        ? priceUpdatedAt.value
        : this.priceUpdatedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  InvestmentPosition copyWithCompanion(InvestmentPositionsCompanion data) {
    return InvestmentPosition(
      id: data.id.present ? data.id.value : this.id,
      company: data.company.present ? data.company.value : this.company,
      ticker: data.ticker.present ? data.ticker.value : this.ticker,
      exchange: data.exchange.present ? data.exchange.value : this.exchange,
      currency: data.currency.present ? data.currency.value : this.currency,
      currentPrice: data.currentPrice.present
          ? data.currentPrice.value
          : this.currentPrice,
      priceUpdatedAt: data.priceUpdatedAt.present
          ? data.priceUpdatedAt.value
          : this.priceUpdatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentPosition(')
          ..write('id: $id, ')
          ..write('company: $company, ')
          ..write('ticker: $ticker, ')
          ..write('exchange: $exchange, ')
          ..write('currency: $currency, ')
          ..write('currentPrice: $currentPrice, ')
          ..write('priceUpdatedAt: $priceUpdatedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    company,
    ticker,
    exchange,
    currency,
    currentPrice,
    priceUpdatedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvestmentPosition &&
          other.id == this.id &&
          other.company == this.company &&
          other.ticker == this.ticker &&
          other.exchange == this.exchange &&
          other.currency == this.currency &&
          other.currentPrice == this.currentPrice &&
          other.priceUpdatedAt == this.priceUpdatedAt &&
          other.createdAt == this.createdAt);
}

class InvestmentPositionsCompanion extends UpdateCompanion<InvestmentPosition> {
  final Value<int> id;
  final Value<String> company;
  final Value<String> ticker;
  final Value<String?> exchange;
  final Value<String> currency;
  final Value<int?> currentPrice;
  final Value<DateTime?> priceUpdatedAt;
  final Value<DateTime> createdAt;
  const InvestmentPositionsCompanion({
    this.id = const Value.absent(),
    this.company = const Value.absent(),
    this.ticker = const Value.absent(),
    this.exchange = const Value.absent(),
    this.currency = const Value.absent(),
    this.currentPrice = const Value.absent(),
    this.priceUpdatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  InvestmentPositionsCompanion.insert({
    this.id = const Value.absent(),
    required String company,
    required String ticker,
    this.exchange = const Value.absent(),
    this.currency = const Value.absent(),
    this.currentPrice = const Value.absent(),
    this.priceUpdatedAt = const Value.absent(),
    required DateTime createdAt,
  }) : company = Value(company),
       ticker = Value(ticker),
       createdAt = Value(createdAt);
  static Insertable<InvestmentPosition> custom({
    Expression<int>? id,
    Expression<String>? company,
    Expression<String>? ticker,
    Expression<String>? exchange,
    Expression<String>? currency,
    Expression<int>? currentPrice,
    Expression<DateTime>? priceUpdatedAt,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (company != null) 'company': company,
      if (ticker != null) 'ticker': ticker,
      if (exchange != null) 'exchange': exchange,
      if (currency != null) 'currency': currency,
      if (currentPrice != null) 'current_price': currentPrice,
      if (priceUpdatedAt != null) 'price_updated_at': priceUpdatedAt,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  InvestmentPositionsCompanion copyWith({
    Value<int>? id,
    Value<String>? company,
    Value<String>? ticker,
    Value<String?>? exchange,
    Value<String>? currency,
    Value<int?>? currentPrice,
    Value<DateTime?>? priceUpdatedAt,
    Value<DateTime>? createdAt,
  }) {
    return InvestmentPositionsCompanion(
      id: id ?? this.id,
      company: company ?? this.company,
      ticker: ticker ?? this.ticker,
      exchange: exchange ?? this.exchange,
      currency: currency ?? this.currency,
      currentPrice: currentPrice ?? this.currentPrice,
      priceUpdatedAt: priceUpdatedAt ?? this.priceUpdatedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (company.present) {
      map['company'] = Variable<String>(company.value);
    }
    if (ticker.present) {
      map['ticker'] = Variable<String>(ticker.value);
    }
    if (exchange.present) {
      map['exchange'] = Variable<String>(exchange.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (currentPrice.present) {
      map['current_price'] = Variable<int>(currentPrice.value);
    }
    if (priceUpdatedAt.present) {
      map['price_updated_at'] = Variable<DateTime>(priceUpdatedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentPositionsCompanion(')
          ..write('id: $id, ')
          ..write('company: $company, ')
          ..write('ticker: $ticker, ')
          ..write('exchange: $exchange, ')
          ..write('currency: $currency, ')
          ..write('currentPrice: $currentPrice, ')
          ..write('priceUpdatedAt: $priceUpdatedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $InvestmentTransactionsTable extends InvestmentTransactions
    with TableInfo<$InvestmentTransactionsTable, InvestmentTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvestmentTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _positionIdMeta = const VerificationMeta(
    'positionId',
  );
  @override
  late final GeneratedColumn<int> positionId = GeneratedColumn<int>(
    'position_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES investment_positions (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    check: () => ComparableExpr(quantity).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feeMeta = const VerificationMeta('fee');
  @override
  late final GeneratedColumn<int> fee = GeneratedColumn<int>(
    'fee',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
    'account_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    positionId,
    type,
    quantity,
    price,
    fee,
    date,
    accountId,
    comment,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'investment_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<InvestmentTransaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('position_id')) {
      context.handle(
        _positionIdMeta,
        positionId.isAcceptableOrUnknown(data['position_id']!, _positionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_positionIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('fee')) {
      context.handle(
        _feeMeta,
        fee.isAcceptableOrUnknown(data['fee']!, _feeMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InvestmentTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvestmentTransaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      positionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price'],
      )!,
      fee: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fee'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}account_id'],
      ),
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
    );
  }

  @override
  $InvestmentTransactionsTable createAlias(String alias) {
    return $InvestmentTransactionsTable(attachedDatabase, alias);
  }
}

class InvestmentTransaction extends DataClass
    implements Insertable<InvestmentTransaction> {
  final int id;
  final int positionId;

  /// buy | sell
  final String type;

  /// Количество × 10 000.
  final int quantity;

  /// Цена за 1 бумагу в минимальных единицах.
  final int price;
  final int fee;
  final DateTime date;
  final int? accountId;
  final String? comment;
  const InvestmentTransaction({
    required this.id,
    required this.positionId,
    required this.type,
    required this.quantity,
    required this.price,
    required this.fee,
    required this.date,
    this.accountId,
    this.comment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['position_id'] = Variable<int>(positionId);
    map['type'] = Variable<String>(type);
    map['quantity'] = Variable<int>(quantity);
    map['price'] = Variable<int>(price);
    map['fee'] = Variable<int>(fee);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<int>(accountId);
    }
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    return map;
  }

  InvestmentTransactionsCompanion toCompanion(bool nullToAbsent) {
    return InvestmentTransactionsCompanion(
      id: Value(id),
      positionId: Value(positionId),
      type: Value(type),
      quantity: Value(quantity),
      price: Value(price),
      fee: Value(fee),
      date: Value(date),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
    );
  }

  factory InvestmentTransaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvestmentTransaction(
      id: serializer.fromJson<int>(json['id']),
      positionId: serializer.fromJson<int>(json['positionId']),
      type: serializer.fromJson<String>(json['type']),
      quantity: serializer.fromJson<int>(json['quantity']),
      price: serializer.fromJson<int>(json['price']),
      fee: serializer.fromJson<int>(json['fee']),
      date: serializer.fromJson<DateTime>(json['date']),
      accountId: serializer.fromJson<int?>(json['accountId']),
      comment: serializer.fromJson<String?>(json['comment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'positionId': serializer.toJson<int>(positionId),
      'type': serializer.toJson<String>(type),
      'quantity': serializer.toJson<int>(quantity),
      'price': serializer.toJson<int>(price),
      'fee': serializer.toJson<int>(fee),
      'date': serializer.toJson<DateTime>(date),
      'accountId': serializer.toJson<int?>(accountId),
      'comment': serializer.toJson<String?>(comment),
    };
  }

  InvestmentTransaction copyWith({
    int? id,
    int? positionId,
    String? type,
    int? quantity,
    int? price,
    int? fee,
    DateTime? date,
    Value<int?> accountId = const Value.absent(),
    Value<String?> comment = const Value.absent(),
  }) => InvestmentTransaction(
    id: id ?? this.id,
    positionId: positionId ?? this.positionId,
    type: type ?? this.type,
    quantity: quantity ?? this.quantity,
    price: price ?? this.price,
    fee: fee ?? this.fee,
    date: date ?? this.date,
    accountId: accountId.present ? accountId.value : this.accountId,
    comment: comment.present ? comment.value : this.comment,
  );
  InvestmentTransaction copyWithCompanion(
    InvestmentTransactionsCompanion data,
  ) {
    return InvestmentTransaction(
      id: data.id.present ? data.id.value : this.id,
      positionId: data.positionId.present
          ? data.positionId.value
          : this.positionId,
      type: data.type.present ? data.type.value : this.type,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      price: data.price.present ? data.price.value : this.price,
      fee: data.fee.present ? data.fee.value : this.fee,
      date: data.date.present ? data.date.value : this.date,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      comment: data.comment.present ? data.comment.value : this.comment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentTransaction(')
          ..write('id: $id, ')
          ..write('positionId: $positionId, ')
          ..write('type: $type, ')
          ..write('quantity: $quantity, ')
          ..write('price: $price, ')
          ..write('fee: $fee, ')
          ..write('date: $date, ')
          ..write('accountId: $accountId, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    positionId,
    type,
    quantity,
    price,
    fee,
    date,
    accountId,
    comment,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvestmentTransaction &&
          other.id == this.id &&
          other.positionId == this.positionId &&
          other.type == this.type &&
          other.quantity == this.quantity &&
          other.price == this.price &&
          other.fee == this.fee &&
          other.date == this.date &&
          other.accountId == this.accountId &&
          other.comment == this.comment);
}

class InvestmentTransactionsCompanion
    extends UpdateCompanion<InvestmentTransaction> {
  final Value<int> id;
  final Value<int> positionId;
  final Value<String> type;
  final Value<int> quantity;
  final Value<int> price;
  final Value<int> fee;
  final Value<DateTime> date;
  final Value<int?> accountId;
  final Value<String?> comment;
  const InvestmentTransactionsCompanion({
    this.id = const Value.absent(),
    this.positionId = const Value.absent(),
    this.type = const Value.absent(),
    this.quantity = const Value.absent(),
    this.price = const Value.absent(),
    this.fee = const Value.absent(),
    this.date = const Value.absent(),
    this.accountId = const Value.absent(),
    this.comment = const Value.absent(),
  });
  InvestmentTransactionsCompanion.insert({
    this.id = const Value.absent(),
    required int positionId,
    required String type,
    required int quantity,
    required int price,
    this.fee = const Value.absent(),
    required DateTime date,
    this.accountId = const Value.absent(),
    this.comment = const Value.absent(),
  }) : positionId = Value(positionId),
       type = Value(type),
       quantity = Value(quantity),
       price = Value(price),
       date = Value(date);
  static Insertable<InvestmentTransaction> custom({
    Expression<int>? id,
    Expression<int>? positionId,
    Expression<String>? type,
    Expression<int>? quantity,
    Expression<int>? price,
    Expression<int>? fee,
    Expression<DateTime>? date,
    Expression<int>? accountId,
    Expression<String>? comment,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (positionId != null) 'position_id': positionId,
      if (type != null) 'type': type,
      if (quantity != null) 'quantity': quantity,
      if (price != null) 'price': price,
      if (fee != null) 'fee': fee,
      if (date != null) 'date': date,
      if (accountId != null) 'account_id': accountId,
      if (comment != null) 'comment': comment,
    });
  }

  InvestmentTransactionsCompanion copyWith({
    Value<int>? id,
    Value<int>? positionId,
    Value<String>? type,
    Value<int>? quantity,
    Value<int>? price,
    Value<int>? fee,
    Value<DateTime>? date,
    Value<int?>? accountId,
    Value<String?>? comment,
  }) {
    return InvestmentTransactionsCompanion(
      id: id ?? this.id,
      positionId: positionId ?? this.positionId,
      type: type ?? this.type,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      fee: fee ?? this.fee,
      date: date ?? this.date,
      accountId: accountId ?? this.accountId,
      comment: comment ?? this.comment,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (positionId.present) {
      map['position_id'] = Variable<int>(positionId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (fee.present) {
      map['fee'] = Variable<int>(fee.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentTransactionsCompanion(')
          ..write('id: $id, ')
          ..write('positionId: $positionId, ')
          ..write('type: $type, ')
          ..write('quantity: $quantity, ')
          ..write('price: $price, ')
          ..write('fee: $fee, ')
          ..write('date: $date, ')
          ..write('accountId: $accountId, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }
}

class $DividendsTable extends Dividends
    with TableInfo<$DividendsTable, Dividend> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DividendsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _positionIdMeta = const VerificationMeta(
    'positionId',
  );
  @override
  late final GeneratedColumn<int> positionId = GeneratedColumn<int>(
    'position_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES investment_positions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taxMeta = const VerificationMeta('tax');
  @override
  late final GeneratedColumn<int> tax = GeneratedColumn<int>(
    'tax',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
    'account_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    positionId,
    amount,
    tax,
    date,
    accountId,
    comment,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dividends';
  @override
  VerificationContext validateIntegrity(
    Insertable<Dividend> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('position_id')) {
      context.handle(
        _positionIdMeta,
        positionId.isAcceptableOrUnknown(data['position_id']!, _positionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_positionIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('tax')) {
      context.handle(
        _taxMeta,
        tax.isAcceptableOrUnknown(data['tax']!, _taxMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Dividend map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Dividend(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      positionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      tax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tax'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}account_id'],
      ),
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
    );
  }

  @override
  $DividendsTable createAlias(String alias) {
    return $DividendsTable(attachedDatabase, alias);
  }
}

class Dividend extends DataClass implements Insertable<Dividend> {
  final int id;
  final int positionId;

  /// Сумма после налога.
  final int amount;
  final int tax;
  final DateTime date;
  final int? accountId;
  final String? comment;
  const Dividend({
    required this.id,
    required this.positionId,
    required this.amount,
    required this.tax,
    required this.date,
    this.accountId,
    this.comment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['position_id'] = Variable<int>(positionId);
    map['amount'] = Variable<int>(amount);
    map['tax'] = Variable<int>(tax);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<int>(accountId);
    }
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    return map;
  }

  DividendsCompanion toCompanion(bool nullToAbsent) {
    return DividendsCompanion(
      id: Value(id),
      positionId: Value(positionId),
      amount: Value(amount),
      tax: Value(tax),
      date: Value(date),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
    );
  }

  factory Dividend.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Dividend(
      id: serializer.fromJson<int>(json['id']),
      positionId: serializer.fromJson<int>(json['positionId']),
      amount: serializer.fromJson<int>(json['amount']),
      tax: serializer.fromJson<int>(json['tax']),
      date: serializer.fromJson<DateTime>(json['date']),
      accountId: serializer.fromJson<int?>(json['accountId']),
      comment: serializer.fromJson<String?>(json['comment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'positionId': serializer.toJson<int>(positionId),
      'amount': serializer.toJson<int>(amount),
      'tax': serializer.toJson<int>(tax),
      'date': serializer.toJson<DateTime>(date),
      'accountId': serializer.toJson<int?>(accountId),
      'comment': serializer.toJson<String?>(comment),
    };
  }

  Dividend copyWith({
    int? id,
    int? positionId,
    int? amount,
    int? tax,
    DateTime? date,
    Value<int?> accountId = const Value.absent(),
    Value<String?> comment = const Value.absent(),
  }) => Dividend(
    id: id ?? this.id,
    positionId: positionId ?? this.positionId,
    amount: amount ?? this.amount,
    tax: tax ?? this.tax,
    date: date ?? this.date,
    accountId: accountId.present ? accountId.value : this.accountId,
    comment: comment.present ? comment.value : this.comment,
  );
  Dividend copyWithCompanion(DividendsCompanion data) {
    return Dividend(
      id: data.id.present ? data.id.value : this.id,
      positionId: data.positionId.present
          ? data.positionId.value
          : this.positionId,
      amount: data.amount.present ? data.amount.value : this.amount,
      tax: data.tax.present ? data.tax.value : this.tax,
      date: data.date.present ? data.date.value : this.date,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      comment: data.comment.present ? data.comment.value : this.comment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Dividend(')
          ..write('id: $id, ')
          ..write('positionId: $positionId, ')
          ..write('amount: $amount, ')
          ..write('tax: $tax, ')
          ..write('date: $date, ')
          ..write('accountId: $accountId, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, positionId, amount, tax, date, accountId, comment);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Dividend &&
          other.id == this.id &&
          other.positionId == this.positionId &&
          other.amount == this.amount &&
          other.tax == this.tax &&
          other.date == this.date &&
          other.accountId == this.accountId &&
          other.comment == this.comment);
}

class DividendsCompanion extends UpdateCompanion<Dividend> {
  final Value<int> id;
  final Value<int> positionId;
  final Value<int> amount;
  final Value<int> tax;
  final Value<DateTime> date;
  final Value<int?> accountId;
  final Value<String?> comment;
  const DividendsCompanion({
    this.id = const Value.absent(),
    this.positionId = const Value.absent(),
    this.amount = const Value.absent(),
    this.tax = const Value.absent(),
    this.date = const Value.absent(),
    this.accountId = const Value.absent(),
    this.comment = const Value.absent(),
  });
  DividendsCompanion.insert({
    this.id = const Value.absent(),
    required int positionId,
    required int amount,
    this.tax = const Value.absent(),
    required DateTime date,
    this.accountId = const Value.absent(),
    this.comment = const Value.absent(),
  }) : positionId = Value(positionId),
       amount = Value(amount),
       date = Value(date);
  static Insertable<Dividend> custom({
    Expression<int>? id,
    Expression<int>? positionId,
    Expression<int>? amount,
    Expression<int>? tax,
    Expression<DateTime>? date,
    Expression<int>? accountId,
    Expression<String>? comment,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (positionId != null) 'position_id': positionId,
      if (amount != null) 'amount': amount,
      if (tax != null) 'tax': tax,
      if (date != null) 'date': date,
      if (accountId != null) 'account_id': accountId,
      if (comment != null) 'comment': comment,
    });
  }

  DividendsCompanion copyWith({
    Value<int>? id,
    Value<int>? positionId,
    Value<int>? amount,
    Value<int>? tax,
    Value<DateTime>? date,
    Value<int?>? accountId,
    Value<String?>? comment,
  }) {
    return DividendsCompanion(
      id: id ?? this.id,
      positionId: positionId ?? this.positionId,
      amount: amount ?? this.amount,
      tax: tax ?? this.tax,
      date: date ?? this.date,
      accountId: accountId ?? this.accountId,
      comment: comment ?? this.comment,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (positionId.present) {
      map['position_id'] = Variable<int>(positionId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (tax.present) {
      map['tax'] = Variable<int>(tax.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DividendsCompanion(')
          ..write('id: $id, ')
          ..write('positionId: $positionId, ')
          ..write('amount: $amount, ')
          ..write('tax: $tax, ')
          ..write('date: $date, ')
          ..write('accountId: $accountId, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }
}

class $LoansTable extends Loans with TableInfo<$LoansTable, Loan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bankMeta = const VerificationMeta('bank');
  @override
  late final GeneratedColumn<String> bank = GeneratedColumn<String>(
    'bank',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('KZT'),
  );
  static const VerificationMeta _principalMeta = const VerificationMeta(
    'principal',
  );
  @override
  late final GeneratedColumn<int> principal = GeneratedColumn<int>(
    'principal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startBalanceMeta = const VerificationMeta(
    'startBalance',
  );
  @override
  late final GeneratedColumn<int> startBalance = GeneratedColumn<int>(
    'start_balance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rateBpsMeta = const VerificationMeta(
    'rateBps',
  );
  @override
  late final GeneratedColumn<int> rateBps = GeneratedColumn<int>(
    'rate_bps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _monthlyPaymentMeta = const VerificationMeta(
    'monthlyPayment',
  );
  @override
  late final GeneratedColumn<int> monthlyPayment = GeneratedColumn<int>(
    'monthly_payment',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextPaymentDateMeta = const VerificationMeta(
    'nextPaymentDate',
  );
  @override
  late final GeneratedColumn<DateTime> nextPaymentDate =
      GeneratedColumn<DateTime>(
        'next_payment_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _closedMeta = const VerificationMeta('closed');
  @override
  late final GeneratedColumn<bool> closed = GeneratedColumn<bool>(
    'closed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("closed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    bank,
    currency,
    principal,
    startBalance,
    rateBps,
    monthlyPayment,
    startDate,
    endDate,
    nextPaymentDate,
    closed,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'loans';
  @override
  VerificationContext validateIntegrity(
    Insertable<Loan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('bank')) {
      context.handle(
        _bankMeta,
        bank.isAcceptableOrUnknown(data['bank']!, _bankMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('principal')) {
      context.handle(
        _principalMeta,
        principal.isAcceptableOrUnknown(data['principal']!, _principalMeta),
      );
    } else if (isInserting) {
      context.missing(_principalMeta);
    }
    if (data.containsKey('start_balance')) {
      context.handle(
        _startBalanceMeta,
        startBalance.isAcceptableOrUnknown(
          data['start_balance']!,
          _startBalanceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startBalanceMeta);
    }
    if (data.containsKey('rate_bps')) {
      context.handle(
        _rateBpsMeta,
        rateBps.isAcceptableOrUnknown(data['rate_bps']!, _rateBpsMeta),
      );
    }
    if (data.containsKey('monthly_payment')) {
      context.handle(
        _monthlyPaymentMeta,
        monthlyPayment.isAcceptableOrUnknown(
          data['monthly_payment']!,
          _monthlyPaymentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthlyPaymentMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('next_payment_date')) {
      context.handle(
        _nextPaymentDateMeta,
        nextPaymentDate.isAcceptableOrUnknown(
          data['next_payment_date']!,
          _nextPaymentDateMeta,
        ),
      );
    }
    if (data.containsKey('closed')) {
      context.handle(
        _closedMeta,
        closed.isAcceptableOrUnknown(data['closed']!, _closedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Loan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Loan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      bank: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      principal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}principal'],
      )!,
      startBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_balance'],
      )!,
      rateBps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate_bps'],
      )!,
      monthlyPayment: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_payment'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      ),
      nextPaymentDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_payment_date'],
      ),
      closed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}closed'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LoansTable createAlias(String alias) {
    return $LoansTable(attachedDatabase, alias);
  }
}

class Loan extends DataClass implements Insertable<Loan> {
  final int id;
  final String name;
  final String? bank;
  final String currency;
  final int principal;

  /// Остаток долга на дату начала учёта (если кредит взят раньше).
  final int startBalance;
  final int rateBps;
  final int monthlyPayment;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime? nextPaymentDate;
  final bool closed;
  final DateTime createdAt;
  const Loan({
    required this.id,
    required this.name,
    this.bank,
    required this.currency,
    required this.principal,
    required this.startBalance,
    required this.rateBps,
    required this.monthlyPayment,
    required this.startDate,
    this.endDate,
    this.nextPaymentDate,
    required this.closed,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || bank != null) {
      map['bank'] = Variable<String>(bank);
    }
    map['currency'] = Variable<String>(currency);
    map['principal'] = Variable<int>(principal);
    map['start_balance'] = Variable<int>(startBalance);
    map['rate_bps'] = Variable<int>(rateBps);
    map['monthly_payment'] = Variable<int>(monthlyPayment);
    map['start_date'] = Variable<DateTime>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    if (!nullToAbsent || nextPaymentDate != null) {
      map['next_payment_date'] = Variable<DateTime>(nextPaymentDate);
    }
    map['closed'] = Variable<bool>(closed);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LoansCompanion toCompanion(bool nullToAbsent) {
    return LoansCompanion(
      id: Value(id),
      name: Value(name),
      bank: bank == null && nullToAbsent ? const Value.absent() : Value(bank),
      currency: Value(currency),
      principal: Value(principal),
      startBalance: Value(startBalance),
      rateBps: Value(rateBps),
      monthlyPayment: Value(monthlyPayment),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      nextPaymentDate: nextPaymentDate == null && nullToAbsent
          ? const Value.absent()
          : Value(nextPaymentDate),
      closed: Value(closed),
      createdAt: Value(createdAt),
    );
  }

  factory Loan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Loan(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      bank: serializer.fromJson<String?>(json['bank']),
      currency: serializer.fromJson<String>(json['currency']),
      principal: serializer.fromJson<int>(json['principal']),
      startBalance: serializer.fromJson<int>(json['startBalance']),
      rateBps: serializer.fromJson<int>(json['rateBps']),
      monthlyPayment: serializer.fromJson<int>(json['monthlyPayment']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      nextPaymentDate: serializer.fromJson<DateTime?>(json['nextPaymentDate']),
      closed: serializer.fromJson<bool>(json['closed']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'bank': serializer.toJson<String?>(bank),
      'currency': serializer.toJson<String>(currency),
      'principal': serializer.toJson<int>(principal),
      'startBalance': serializer.toJson<int>(startBalance),
      'rateBps': serializer.toJson<int>(rateBps),
      'monthlyPayment': serializer.toJson<int>(monthlyPayment),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'nextPaymentDate': serializer.toJson<DateTime?>(nextPaymentDate),
      'closed': serializer.toJson<bool>(closed),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Loan copyWith({
    int? id,
    String? name,
    Value<String?> bank = const Value.absent(),
    String? currency,
    int? principal,
    int? startBalance,
    int? rateBps,
    int? monthlyPayment,
    DateTime? startDate,
    Value<DateTime?> endDate = const Value.absent(),
    Value<DateTime?> nextPaymentDate = const Value.absent(),
    bool? closed,
    DateTime? createdAt,
  }) => Loan(
    id: id ?? this.id,
    name: name ?? this.name,
    bank: bank.present ? bank.value : this.bank,
    currency: currency ?? this.currency,
    principal: principal ?? this.principal,
    startBalance: startBalance ?? this.startBalance,
    rateBps: rateBps ?? this.rateBps,
    monthlyPayment: monthlyPayment ?? this.monthlyPayment,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    nextPaymentDate: nextPaymentDate.present
        ? nextPaymentDate.value
        : this.nextPaymentDate,
    closed: closed ?? this.closed,
    createdAt: createdAt ?? this.createdAt,
  );
  Loan copyWithCompanion(LoansCompanion data) {
    return Loan(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      bank: data.bank.present ? data.bank.value : this.bank,
      currency: data.currency.present ? data.currency.value : this.currency,
      principal: data.principal.present ? data.principal.value : this.principal,
      startBalance: data.startBalance.present
          ? data.startBalance.value
          : this.startBalance,
      rateBps: data.rateBps.present ? data.rateBps.value : this.rateBps,
      monthlyPayment: data.monthlyPayment.present
          ? data.monthlyPayment.value
          : this.monthlyPayment,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      nextPaymentDate: data.nextPaymentDate.present
          ? data.nextPaymentDate.value
          : this.nextPaymentDate,
      closed: data.closed.present ? data.closed.value : this.closed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Loan(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('bank: $bank, ')
          ..write('currency: $currency, ')
          ..write('principal: $principal, ')
          ..write('startBalance: $startBalance, ')
          ..write('rateBps: $rateBps, ')
          ..write('monthlyPayment: $monthlyPayment, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('nextPaymentDate: $nextPaymentDate, ')
          ..write('closed: $closed, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    bank,
    currency,
    principal,
    startBalance,
    rateBps,
    monthlyPayment,
    startDate,
    endDate,
    nextPaymentDate,
    closed,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Loan &&
          other.id == this.id &&
          other.name == this.name &&
          other.bank == this.bank &&
          other.currency == this.currency &&
          other.principal == this.principal &&
          other.startBalance == this.startBalance &&
          other.rateBps == this.rateBps &&
          other.monthlyPayment == this.monthlyPayment &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.nextPaymentDate == this.nextPaymentDate &&
          other.closed == this.closed &&
          other.createdAt == this.createdAt);
}

class LoansCompanion extends UpdateCompanion<Loan> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> bank;
  final Value<String> currency;
  final Value<int> principal;
  final Value<int> startBalance;
  final Value<int> rateBps;
  final Value<int> monthlyPayment;
  final Value<DateTime> startDate;
  final Value<DateTime?> endDate;
  final Value<DateTime?> nextPaymentDate;
  final Value<bool> closed;
  final Value<DateTime> createdAt;
  const LoansCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.bank = const Value.absent(),
    this.currency = const Value.absent(),
    this.principal = const Value.absent(),
    this.startBalance = const Value.absent(),
    this.rateBps = const Value.absent(),
    this.monthlyPayment = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.nextPaymentDate = const Value.absent(),
    this.closed = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  LoansCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.bank = const Value.absent(),
    this.currency = const Value.absent(),
    required int principal,
    required int startBalance,
    this.rateBps = const Value.absent(),
    required int monthlyPayment,
    required DateTime startDate,
    this.endDate = const Value.absent(),
    this.nextPaymentDate = const Value.absent(),
    this.closed = const Value.absent(),
    required DateTime createdAt,
  }) : name = Value(name),
       principal = Value(principal),
       startBalance = Value(startBalance),
       monthlyPayment = Value(monthlyPayment),
       startDate = Value(startDate),
       createdAt = Value(createdAt);
  static Insertable<Loan> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? bank,
    Expression<String>? currency,
    Expression<int>? principal,
    Expression<int>? startBalance,
    Expression<int>? rateBps,
    Expression<int>? monthlyPayment,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<DateTime>? nextPaymentDate,
    Expression<bool>? closed,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (bank != null) 'bank': bank,
      if (currency != null) 'currency': currency,
      if (principal != null) 'principal': principal,
      if (startBalance != null) 'start_balance': startBalance,
      if (rateBps != null) 'rate_bps': rateBps,
      if (monthlyPayment != null) 'monthly_payment': monthlyPayment,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (nextPaymentDate != null) 'next_payment_date': nextPaymentDate,
      if (closed != null) 'closed': closed,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  LoansCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? bank,
    Value<String>? currency,
    Value<int>? principal,
    Value<int>? startBalance,
    Value<int>? rateBps,
    Value<int>? monthlyPayment,
    Value<DateTime>? startDate,
    Value<DateTime?>? endDate,
    Value<DateTime?>? nextPaymentDate,
    Value<bool>? closed,
    Value<DateTime>? createdAt,
  }) {
    return LoansCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      bank: bank ?? this.bank,
      currency: currency ?? this.currency,
      principal: principal ?? this.principal,
      startBalance: startBalance ?? this.startBalance,
      rateBps: rateBps ?? this.rateBps,
      monthlyPayment: monthlyPayment ?? this.monthlyPayment,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      nextPaymentDate: nextPaymentDate ?? this.nextPaymentDate,
      closed: closed ?? this.closed,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (bank.present) {
      map['bank'] = Variable<String>(bank.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (principal.present) {
      map['principal'] = Variable<int>(principal.value);
    }
    if (startBalance.present) {
      map['start_balance'] = Variable<int>(startBalance.value);
    }
    if (rateBps.present) {
      map['rate_bps'] = Variable<int>(rateBps.value);
    }
    if (monthlyPayment.present) {
      map['monthly_payment'] = Variable<int>(monthlyPayment.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (nextPaymentDate.present) {
      map['next_payment_date'] = Variable<DateTime>(nextPaymentDate.value);
    }
    if (closed.present) {
      map['closed'] = Variable<bool>(closed.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoansCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('bank: $bank, ')
          ..write('currency: $currency, ')
          ..write('principal: $principal, ')
          ..write('startBalance: $startBalance, ')
          ..write('rateBps: $rateBps, ')
          ..write('monthlyPayment: $monthlyPayment, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('nextPaymentDate: $nextPaymentDate, ')
          ..write('closed: $closed, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $LoanPaymentsTable extends LoanPayments
    with TableInfo<$LoanPaymentsTable, LoanPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoanPaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _loanIdMeta = const VerificationMeta('loanId');
  @override
  late final GeneratedColumn<int> loanId = GeneratedColumn<int>(
    'loan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES loans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _principalPartMeta = const VerificationMeta(
    'principalPart',
  );
  @override
  late final GeneratedColumn<int> principalPart = GeneratedColumn<int>(
    'principal_part',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _interestPartMeta = const VerificationMeta(
    'interestPart',
  );
  @override
  late final GeneratedColumn<int> interestPart = GeneratedColumn<int>(
    'interest_part',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
    'transaction_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES transactions (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    loanId,
    date,
    amount,
    principalPart,
    interestPart,
    kind,
    transactionId,
    comment,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'loan_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoanPayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('loan_id')) {
      context.handle(
        _loanIdMeta,
        loanId.isAcceptableOrUnknown(data['loan_id']!, _loanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_loanIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('principal_part')) {
      context.handle(
        _principalPartMeta,
        principalPart.isAcceptableOrUnknown(
          data['principal_part']!,
          _principalPartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_principalPartMeta);
    }
    if (data.containsKey('interest_part')) {
      context.handle(
        _interestPartMeta,
        interestPart.isAcceptableOrUnknown(
          data['interest_part']!,
          _interestPartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_interestPartMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoanPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoanPayment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      loanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}loan_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      principalPart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}principal_part'],
      )!,
      interestPart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interest_part'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_id'],
      ),
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
    );
  }

  @override
  $LoanPaymentsTable createAlias(String alias) {
    return $LoanPaymentsTable(attachedDatabase, alias);
  }
}

class LoanPayment extends DataClass implements Insertable<LoanPayment> {
  final int id;
  final int loanId;
  final DateTime date;
  final int amount;
  final int principalPart;
  final int interestPart;

  /// regular | partial | early
  final String kind;
  final int? transactionId;
  final String? comment;
  const LoanPayment({
    required this.id,
    required this.loanId,
    required this.date,
    required this.amount,
    required this.principalPart,
    required this.interestPart,
    required this.kind,
    this.transactionId,
    this.comment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['loan_id'] = Variable<int>(loanId);
    map['date'] = Variable<DateTime>(date);
    map['amount'] = Variable<int>(amount);
    map['principal_part'] = Variable<int>(principalPart);
    map['interest_part'] = Variable<int>(interestPart);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || transactionId != null) {
      map['transaction_id'] = Variable<int>(transactionId);
    }
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    return map;
  }

  LoanPaymentsCompanion toCompanion(bool nullToAbsent) {
    return LoanPaymentsCompanion(
      id: Value(id),
      loanId: Value(loanId),
      date: Value(date),
      amount: Value(amount),
      principalPart: Value(principalPart),
      interestPart: Value(interestPart),
      kind: Value(kind),
      transactionId: transactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionId),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
    );
  }

  factory LoanPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoanPayment(
      id: serializer.fromJson<int>(json['id']),
      loanId: serializer.fromJson<int>(json['loanId']),
      date: serializer.fromJson<DateTime>(json['date']),
      amount: serializer.fromJson<int>(json['amount']),
      principalPart: serializer.fromJson<int>(json['principalPart']),
      interestPart: serializer.fromJson<int>(json['interestPart']),
      kind: serializer.fromJson<String>(json['kind']),
      transactionId: serializer.fromJson<int?>(json['transactionId']),
      comment: serializer.fromJson<String?>(json['comment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'loanId': serializer.toJson<int>(loanId),
      'date': serializer.toJson<DateTime>(date),
      'amount': serializer.toJson<int>(amount),
      'principalPart': serializer.toJson<int>(principalPart),
      'interestPart': serializer.toJson<int>(interestPart),
      'kind': serializer.toJson<String>(kind),
      'transactionId': serializer.toJson<int?>(transactionId),
      'comment': serializer.toJson<String?>(comment),
    };
  }

  LoanPayment copyWith({
    int? id,
    int? loanId,
    DateTime? date,
    int? amount,
    int? principalPart,
    int? interestPart,
    String? kind,
    Value<int?> transactionId = const Value.absent(),
    Value<String?> comment = const Value.absent(),
  }) => LoanPayment(
    id: id ?? this.id,
    loanId: loanId ?? this.loanId,
    date: date ?? this.date,
    amount: amount ?? this.amount,
    principalPart: principalPart ?? this.principalPart,
    interestPart: interestPart ?? this.interestPart,
    kind: kind ?? this.kind,
    transactionId: transactionId.present
        ? transactionId.value
        : this.transactionId,
    comment: comment.present ? comment.value : this.comment,
  );
  LoanPayment copyWithCompanion(LoanPaymentsCompanion data) {
    return LoanPayment(
      id: data.id.present ? data.id.value : this.id,
      loanId: data.loanId.present ? data.loanId.value : this.loanId,
      date: data.date.present ? data.date.value : this.date,
      amount: data.amount.present ? data.amount.value : this.amount,
      principalPart: data.principalPart.present
          ? data.principalPart.value
          : this.principalPart,
      interestPart: data.interestPart.present
          ? data.interestPart.value
          : this.interestPart,
      kind: data.kind.present ? data.kind.value : this.kind,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      comment: data.comment.present ? data.comment.value : this.comment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoanPayment(')
          ..write('id: $id, ')
          ..write('loanId: $loanId, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('principalPart: $principalPart, ')
          ..write('interestPart: $interestPart, ')
          ..write('kind: $kind, ')
          ..write('transactionId: $transactionId, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    loanId,
    date,
    amount,
    principalPart,
    interestPart,
    kind,
    transactionId,
    comment,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoanPayment &&
          other.id == this.id &&
          other.loanId == this.loanId &&
          other.date == this.date &&
          other.amount == this.amount &&
          other.principalPart == this.principalPart &&
          other.interestPart == this.interestPart &&
          other.kind == this.kind &&
          other.transactionId == this.transactionId &&
          other.comment == this.comment);
}

class LoanPaymentsCompanion extends UpdateCompanion<LoanPayment> {
  final Value<int> id;
  final Value<int> loanId;
  final Value<DateTime> date;
  final Value<int> amount;
  final Value<int> principalPart;
  final Value<int> interestPart;
  final Value<String> kind;
  final Value<int?> transactionId;
  final Value<String?> comment;
  const LoanPaymentsCompanion({
    this.id = const Value.absent(),
    this.loanId = const Value.absent(),
    this.date = const Value.absent(),
    this.amount = const Value.absent(),
    this.principalPart = const Value.absent(),
    this.interestPart = const Value.absent(),
    this.kind = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.comment = const Value.absent(),
  });
  LoanPaymentsCompanion.insert({
    this.id = const Value.absent(),
    required int loanId,
    required DateTime date,
    required int amount,
    required int principalPart,
    required int interestPart,
    required String kind,
    this.transactionId = const Value.absent(),
    this.comment = const Value.absent(),
  }) : loanId = Value(loanId),
       date = Value(date),
       amount = Value(amount),
       principalPart = Value(principalPart),
       interestPart = Value(interestPart),
       kind = Value(kind);
  static Insertable<LoanPayment> custom({
    Expression<int>? id,
    Expression<int>? loanId,
    Expression<DateTime>? date,
    Expression<int>? amount,
    Expression<int>? principalPart,
    Expression<int>? interestPart,
    Expression<String>? kind,
    Expression<int>? transactionId,
    Expression<String>? comment,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (loanId != null) 'loan_id': loanId,
      if (date != null) 'date': date,
      if (amount != null) 'amount': amount,
      if (principalPart != null) 'principal_part': principalPart,
      if (interestPart != null) 'interest_part': interestPart,
      if (kind != null) 'kind': kind,
      if (transactionId != null) 'transaction_id': transactionId,
      if (comment != null) 'comment': comment,
    });
  }

  LoanPaymentsCompanion copyWith({
    Value<int>? id,
    Value<int>? loanId,
    Value<DateTime>? date,
    Value<int>? amount,
    Value<int>? principalPart,
    Value<int>? interestPart,
    Value<String>? kind,
    Value<int?>? transactionId,
    Value<String?>? comment,
  }) {
    return LoanPaymentsCompanion(
      id: id ?? this.id,
      loanId: loanId ?? this.loanId,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      principalPart: principalPart ?? this.principalPart,
      interestPart: interestPart ?? this.interestPart,
      kind: kind ?? this.kind,
      transactionId: transactionId ?? this.transactionId,
      comment: comment ?? this.comment,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (loanId.present) {
      map['loan_id'] = Variable<int>(loanId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (principalPart.present) {
      map['principal_part'] = Variable<int>(principalPart.value);
    }
    if (interestPart.present) {
      map['interest_part'] = Variable<int>(interestPart.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoanPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('loanId: $loanId, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('principalPart: $principalPart, ')
          ..write('interestPart: $interestPart, ')
          ..write('kind: $kind, ')
          ..write('transactionId: $transactionId, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }
}

class $InstallmentsTable extends Installments
    with TableInfo<$InstallmentsTable, Installment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InstallmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeMeta = const VerificationMeta('store');
  @override
  late final GeneratedColumn<String> store = GeneratedColumn<String>(
    'store',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bankMeta = const VerificationMeta('bank');
  @override
  late final GeneratedColumn<String> bank = GeneratedColumn<String>(
    'bank',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalPriceMeta = const VerificationMeta(
    'totalPrice',
  );
  @override
  late final GeneratedColumn<int> totalPrice = GeneratedColumn<int>(
    'total_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _downPaymentMeta = const VerificationMeta(
    'downPayment',
  );
  @override
  late final GeneratedColumn<int> downPayment = GeneratedColumn<int>(
    'down_payment',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _monthsMeta = const VerificationMeta('months');
  @override
  late final GeneratedColumn<int> months = GeneratedColumn<int>(
    'months',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthlyPaymentMeta = const VerificationMeta(
    'monthlyPayment',
  );
  @override
  late final GeneratedColumn<int> monthlyPayment = GeneratedColumn<int>(
    'monthly_payment',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstPaymentDateMeta = const VerificationMeta(
    'firstPaymentDate',
  );
  @override
  late final GeneratedColumn<DateTime> firstPaymentDate =
      GeneratedColumn<DateTime>(
        'first_payment_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _closedMeta = const VerificationMeta('closed');
  @override
  late final GeneratedColumn<bool> closed = GeneratedColumn<bool>(
    'closed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("closed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    store,
    bank,
    totalPrice,
    downPayment,
    months,
    monthlyPayment,
    firstPaymentDate,
    closed,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'installments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Installment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('store')) {
      context.handle(
        _storeMeta,
        store.isAcceptableOrUnknown(data['store']!, _storeMeta),
      );
    }
    if (data.containsKey('bank')) {
      context.handle(
        _bankMeta,
        bank.isAcceptableOrUnknown(data['bank']!, _bankMeta),
      );
    }
    if (data.containsKey('total_price')) {
      context.handle(
        _totalPriceMeta,
        totalPrice.isAcceptableOrUnknown(data['total_price']!, _totalPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_totalPriceMeta);
    }
    if (data.containsKey('down_payment')) {
      context.handle(
        _downPaymentMeta,
        downPayment.isAcceptableOrUnknown(
          data['down_payment']!,
          _downPaymentMeta,
        ),
      );
    }
    if (data.containsKey('months')) {
      context.handle(
        _monthsMeta,
        months.isAcceptableOrUnknown(data['months']!, _monthsMeta),
      );
    } else if (isInserting) {
      context.missing(_monthsMeta);
    }
    if (data.containsKey('monthly_payment')) {
      context.handle(
        _monthlyPaymentMeta,
        monthlyPayment.isAcceptableOrUnknown(
          data['monthly_payment']!,
          _monthlyPaymentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthlyPaymentMeta);
    }
    if (data.containsKey('first_payment_date')) {
      context.handle(
        _firstPaymentDateMeta,
        firstPaymentDate.isAcceptableOrUnknown(
          data['first_payment_date']!,
          _firstPaymentDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstPaymentDateMeta);
    }
    if (data.containsKey('closed')) {
      context.handle(
        _closedMeta,
        closed.isAcceptableOrUnknown(data['closed']!, _closedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Installment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Installment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      store: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store'],
      ),
      bank: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank'],
      ),
      totalPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_price'],
      )!,
      downPayment: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}down_payment'],
      )!,
      months: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}months'],
      )!,
      monthlyPayment: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_payment'],
      )!,
      firstPaymentDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_payment_date'],
      )!,
      closed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}closed'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $InstallmentsTable createAlias(String alias) {
    return $InstallmentsTable(attachedDatabase, alias);
  }
}

class Installment extends DataClass implements Insertable<Installment> {
  final int id;
  final String name;
  final String? store;
  final String? bank;
  final int totalPrice;
  final int downPayment;
  final int months;
  final int monthlyPayment;
  final DateTime firstPaymentDate;
  final bool closed;
  final DateTime createdAt;
  const Installment({
    required this.id,
    required this.name,
    this.store,
    this.bank,
    required this.totalPrice,
    required this.downPayment,
    required this.months,
    required this.monthlyPayment,
    required this.firstPaymentDate,
    required this.closed,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || store != null) {
      map['store'] = Variable<String>(store);
    }
    if (!nullToAbsent || bank != null) {
      map['bank'] = Variable<String>(bank);
    }
    map['total_price'] = Variable<int>(totalPrice);
    map['down_payment'] = Variable<int>(downPayment);
    map['months'] = Variable<int>(months);
    map['monthly_payment'] = Variable<int>(monthlyPayment);
    map['first_payment_date'] = Variable<DateTime>(firstPaymentDate);
    map['closed'] = Variable<bool>(closed);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  InstallmentsCompanion toCompanion(bool nullToAbsent) {
    return InstallmentsCompanion(
      id: Value(id),
      name: Value(name),
      store: store == null && nullToAbsent
          ? const Value.absent()
          : Value(store),
      bank: bank == null && nullToAbsent ? const Value.absent() : Value(bank),
      totalPrice: Value(totalPrice),
      downPayment: Value(downPayment),
      months: Value(months),
      monthlyPayment: Value(monthlyPayment),
      firstPaymentDate: Value(firstPaymentDate),
      closed: Value(closed),
      createdAt: Value(createdAt),
    );
  }

  factory Installment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Installment(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      store: serializer.fromJson<String?>(json['store']),
      bank: serializer.fromJson<String?>(json['bank']),
      totalPrice: serializer.fromJson<int>(json['totalPrice']),
      downPayment: serializer.fromJson<int>(json['downPayment']),
      months: serializer.fromJson<int>(json['months']),
      monthlyPayment: serializer.fromJson<int>(json['monthlyPayment']),
      firstPaymentDate: serializer.fromJson<DateTime>(json['firstPaymentDate']),
      closed: serializer.fromJson<bool>(json['closed']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'store': serializer.toJson<String?>(store),
      'bank': serializer.toJson<String?>(bank),
      'totalPrice': serializer.toJson<int>(totalPrice),
      'downPayment': serializer.toJson<int>(downPayment),
      'months': serializer.toJson<int>(months),
      'monthlyPayment': serializer.toJson<int>(monthlyPayment),
      'firstPaymentDate': serializer.toJson<DateTime>(firstPaymentDate),
      'closed': serializer.toJson<bool>(closed),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Installment copyWith({
    int? id,
    String? name,
    Value<String?> store = const Value.absent(),
    Value<String?> bank = const Value.absent(),
    int? totalPrice,
    int? downPayment,
    int? months,
    int? monthlyPayment,
    DateTime? firstPaymentDate,
    bool? closed,
    DateTime? createdAt,
  }) => Installment(
    id: id ?? this.id,
    name: name ?? this.name,
    store: store.present ? store.value : this.store,
    bank: bank.present ? bank.value : this.bank,
    totalPrice: totalPrice ?? this.totalPrice,
    downPayment: downPayment ?? this.downPayment,
    months: months ?? this.months,
    monthlyPayment: monthlyPayment ?? this.monthlyPayment,
    firstPaymentDate: firstPaymentDate ?? this.firstPaymentDate,
    closed: closed ?? this.closed,
    createdAt: createdAt ?? this.createdAt,
  );
  Installment copyWithCompanion(InstallmentsCompanion data) {
    return Installment(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      store: data.store.present ? data.store.value : this.store,
      bank: data.bank.present ? data.bank.value : this.bank,
      totalPrice: data.totalPrice.present
          ? data.totalPrice.value
          : this.totalPrice,
      downPayment: data.downPayment.present
          ? data.downPayment.value
          : this.downPayment,
      months: data.months.present ? data.months.value : this.months,
      monthlyPayment: data.monthlyPayment.present
          ? data.monthlyPayment.value
          : this.monthlyPayment,
      firstPaymentDate: data.firstPaymentDate.present
          ? data.firstPaymentDate.value
          : this.firstPaymentDate,
      closed: data.closed.present ? data.closed.value : this.closed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Installment(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('store: $store, ')
          ..write('bank: $bank, ')
          ..write('totalPrice: $totalPrice, ')
          ..write('downPayment: $downPayment, ')
          ..write('months: $months, ')
          ..write('monthlyPayment: $monthlyPayment, ')
          ..write('firstPaymentDate: $firstPaymentDate, ')
          ..write('closed: $closed, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    store,
    bank,
    totalPrice,
    downPayment,
    months,
    monthlyPayment,
    firstPaymentDate,
    closed,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Installment &&
          other.id == this.id &&
          other.name == this.name &&
          other.store == this.store &&
          other.bank == this.bank &&
          other.totalPrice == this.totalPrice &&
          other.downPayment == this.downPayment &&
          other.months == this.months &&
          other.monthlyPayment == this.monthlyPayment &&
          other.firstPaymentDate == this.firstPaymentDate &&
          other.closed == this.closed &&
          other.createdAt == this.createdAt);
}

class InstallmentsCompanion extends UpdateCompanion<Installment> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> store;
  final Value<String?> bank;
  final Value<int> totalPrice;
  final Value<int> downPayment;
  final Value<int> months;
  final Value<int> monthlyPayment;
  final Value<DateTime> firstPaymentDate;
  final Value<bool> closed;
  final Value<DateTime> createdAt;
  const InstallmentsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.store = const Value.absent(),
    this.bank = const Value.absent(),
    this.totalPrice = const Value.absent(),
    this.downPayment = const Value.absent(),
    this.months = const Value.absent(),
    this.monthlyPayment = const Value.absent(),
    this.firstPaymentDate = const Value.absent(),
    this.closed = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  InstallmentsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.store = const Value.absent(),
    this.bank = const Value.absent(),
    required int totalPrice,
    this.downPayment = const Value.absent(),
    required int months,
    required int monthlyPayment,
    required DateTime firstPaymentDate,
    this.closed = const Value.absent(),
    required DateTime createdAt,
  }) : name = Value(name),
       totalPrice = Value(totalPrice),
       months = Value(months),
       monthlyPayment = Value(monthlyPayment),
       firstPaymentDate = Value(firstPaymentDate),
       createdAt = Value(createdAt);
  static Insertable<Installment> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? store,
    Expression<String>? bank,
    Expression<int>? totalPrice,
    Expression<int>? downPayment,
    Expression<int>? months,
    Expression<int>? monthlyPayment,
    Expression<DateTime>? firstPaymentDate,
    Expression<bool>? closed,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (store != null) 'store': store,
      if (bank != null) 'bank': bank,
      if (totalPrice != null) 'total_price': totalPrice,
      if (downPayment != null) 'down_payment': downPayment,
      if (months != null) 'months': months,
      if (monthlyPayment != null) 'monthly_payment': monthlyPayment,
      if (firstPaymentDate != null) 'first_payment_date': firstPaymentDate,
      if (closed != null) 'closed': closed,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  InstallmentsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? store,
    Value<String?>? bank,
    Value<int>? totalPrice,
    Value<int>? downPayment,
    Value<int>? months,
    Value<int>? monthlyPayment,
    Value<DateTime>? firstPaymentDate,
    Value<bool>? closed,
    Value<DateTime>? createdAt,
  }) {
    return InstallmentsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      store: store ?? this.store,
      bank: bank ?? this.bank,
      totalPrice: totalPrice ?? this.totalPrice,
      downPayment: downPayment ?? this.downPayment,
      months: months ?? this.months,
      monthlyPayment: monthlyPayment ?? this.monthlyPayment,
      firstPaymentDate: firstPaymentDate ?? this.firstPaymentDate,
      closed: closed ?? this.closed,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (store.present) {
      map['store'] = Variable<String>(store.value);
    }
    if (bank.present) {
      map['bank'] = Variable<String>(bank.value);
    }
    if (totalPrice.present) {
      map['total_price'] = Variable<int>(totalPrice.value);
    }
    if (downPayment.present) {
      map['down_payment'] = Variable<int>(downPayment.value);
    }
    if (months.present) {
      map['months'] = Variable<int>(months.value);
    }
    if (monthlyPayment.present) {
      map['monthly_payment'] = Variable<int>(monthlyPayment.value);
    }
    if (firstPaymentDate.present) {
      map['first_payment_date'] = Variable<DateTime>(firstPaymentDate.value);
    }
    if (closed.present) {
      map['closed'] = Variable<bool>(closed.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InstallmentsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('store: $store, ')
          ..write('bank: $bank, ')
          ..write('totalPrice: $totalPrice, ')
          ..write('downPayment: $downPayment, ')
          ..write('months: $months, ')
          ..write('monthlyPayment: $monthlyPayment, ')
          ..write('firstPaymentDate: $firstPaymentDate, ')
          ..write('closed: $closed, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $InstallmentPaymentsTable extends InstallmentPayments
    with TableInfo<$InstallmentPaymentsTable, InstallmentPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InstallmentPaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _installmentIdMeta = const VerificationMeta(
    'installmentId',
  );
  @override
  late final GeneratedColumn<int> installmentId = GeneratedColumn<int>(
    'installment_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES installments (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('regular'),
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
    'transaction_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES transactions (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    installmentId,
    date,
    amount,
    kind,
    transactionId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'installment_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<InstallmentPayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('installment_id')) {
      context.handle(
        _installmentIdMeta,
        installmentId.isAcceptableOrUnknown(
          data['installment_id']!,
          _installmentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_installmentIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InstallmentPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InstallmentPayment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      installmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}installment_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_id'],
      ),
    );
  }

  @override
  $InstallmentPaymentsTable createAlias(String alias) {
    return $InstallmentPaymentsTable(attachedDatabase, alias);
  }
}

class InstallmentPayment extends DataClass
    implements Insertable<InstallmentPayment> {
  final int id;
  final int installmentId;
  final DateTime date;
  final int amount;

  /// regular | early
  final String kind;
  final int? transactionId;
  const InstallmentPayment({
    required this.id,
    required this.installmentId,
    required this.date,
    required this.amount,
    required this.kind,
    this.transactionId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['installment_id'] = Variable<int>(installmentId);
    map['date'] = Variable<DateTime>(date);
    map['amount'] = Variable<int>(amount);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || transactionId != null) {
      map['transaction_id'] = Variable<int>(transactionId);
    }
    return map;
  }

  InstallmentPaymentsCompanion toCompanion(bool nullToAbsent) {
    return InstallmentPaymentsCompanion(
      id: Value(id),
      installmentId: Value(installmentId),
      date: Value(date),
      amount: Value(amount),
      kind: Value(kind),
      transactionId: transactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionId),
    );
  }

  factory InstallmentPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InstallmentPayment(
      id: serializer.fromJson<int>(json['id']),
      installmentId: serializer.fromJson<int>(json['installmentId']),
      date: serializer.fromJson<DateTime>(json['date']),
      amount: serializer.fromJson<int>(json['amount']),
      kind: serializer.fromJson<String>(json['kind']),
      transactionId: serializer.fromJson<int?>(json['transactionId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'installmentId': serializer.toJson<int>(installmentId),
      'date': serializer.toJson<DateTime>(date),
      'amount': serializer.toJson<int>(amount),
      'kind': serializer.toJson<String>(kind),
      'transactionId': serializer.toJson<int?>(transactionId),
    };
  }

  InstallmentPayment copyWith({
    int? id,
    int? installmentId,
    DateTime? date,
    int? amount,
    String? kind,
    Value<int?> transactionId = const Value.absent(),
  }) => InstallmentPayment(
    id: id ?? this.id,
    installmentId: installmentId ?? this.installmentId,
    date: date ?? this.date,
    amount: amount ?? this.amount,
    kind: kind ?? this.kind,
    transactionId: transactionId.present
        ? transactionId.value
        : this.transactionId,
  );
  InstallmentPayment copyWithCompanion(InstallmentPaymentsCompanion data) {
    return InstallmentPayment(
      id: data.id.present ? data.id.value : this.id,
      installmentId: data.installmentId.present
          ? data.installmentId.value
          : this.installmentId,
      date: data.date.present ? data.date.value : this.date,
      amount: data.amount.present ? data.amount.value : this.amount,
      kind: data.kind.present ? data.kind.value : this.kind,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InstallmentPayment(')
          ..write('id: $id, ')
          ..write('installmentId: $installmentId, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('kind: $kind, ')
          ..write('transactionId: $transactionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, installmentId, date, amount, kind, transactionId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InstallmentPayment &&
          other.id == this.id &&
          other.installmentId == this.installmentId &&
          other.date == this.date &&
          other.amount == this.amount &&
          other.kind == this.kind &&
          other.transactionId == this.transactionId);
}

class InstallmentPaymentsCompanion extends UpdateCompanion<InstallmentPayment> {
  final Value<int> id;
  final Value<int> installmentId;
  final Value<DateTime> date;
  final Value<int> amount;
  final Value<String> kind;
  final Value<int?> transactionId;
  const InstallmentPaymentsCompanion({
    this.id = const Value.absent(),
    this.installmentId = const Value.absent(),
    this.date = const Value.absent(),
    this.amount = const Value.absent(),
    this.kind = const Value.absent(),
    this.transactionId = const Value.absent(),
  });
  InstallmentPaymentsCompanion.insert({
    this.id = const Value.absent(),
    required int installmentId,
    required DateTime date,
    required int amount,
    this.kind = const Value.absent(),
    this.transactionId = const Value.absent(),
  }) : installmentId = Value(installmentId),
       date = Value(date),
       amount = Value(amount);
  static Insertable<InstallmentPayment> custom({
    Expression<int>? id,
    Expression<int>? installmentId,
    Expression<DateTime>? date,
    Expression<int>? amount,
    Expression<String>? kind,
    Expression<int>? transactionId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (installmentId != null) 'installment_id': installmentId,
      if (date != null) 'date': date,
      if (amount != null) 'amount': amount,
      if (kind != null) 'kind': kind,
      if (transactionId != null) 'transaction_id': transactionId,
    });
  }

  InstallmentPaymentsCompanion copyWith({
    Value<int>? id,
    Value<int>? installmentId,
    Value<DateTime>? date,
    Value<int>? amount,
    Value<String>? kind,
    Value<int?>? transactionId,
  }) {
    return InstallmentPaymentsCompanion(
      id: id ?? this.id,
      installmentId: installmentId ?? this.installmentId,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      kind: kind ?? this.kind,
      transactionId: transactionId ?? this.transactionId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (installmentId.present) {
      map['installment_id'] = Variable<int>(installmentId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InstallmentPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('installmentId: $installmentId, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('kind: $kind, ')
          ..write('transactionId: $transactionId')
          ..write(')'))
        .toString();
  }
}

class $PersonalDebtsTable extends PersonalDebts
    with TableInfo<$PersonalDebtsTable, PersonalDebt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonalDebtsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personNameMeta = const VerificationMeta(
    'personName',
  );
  @override
  late final GeneratedColumn<String> personName = GeneratedColumn<String>(
    'person_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('KZT'),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    check: () => ComparableExpr(amount).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
    'account_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _forgivenMeta = const VerificationMeta(
    'forgiven',
  );
  @override
  late final GeneratedColumn<bool> forgiven = GeneratedColumn<bool>(
    'forgiven',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("forgiven" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    direction,
    personName,
    currency,
    amount,
    date,
    dueDate,
    comment,
    accountId,
    forgiven,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'personal_debts';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonalDebt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('person_name')) {
      context.handle(
        _personNameMeta,
        personName.isAcceptableOrUnknown(data['person_name']!, _personNameMeta),
      );
    } else if (isInserting) {
      context.missing(_personNameMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    }
    if (data.containsKey('forgiven')) {
      context.handle(
        _forgivenMeta,
        forgiven.isAcceptableOrUnknown(data['forgiven']!, _forgivenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonalDebt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonalDebt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      personName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_name'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      ),
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}account_id'],
      ),
      forgiven: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}forgiven'],
      )!,
    );
  }

  @override
  $PersonalDebtsTable createAlias(String alias) {
    return $PersonalDebtsTable(attachedDatabase, alias);
  }
}

class PersonalDebt extends DataClass implements Insertable<PersonalDebt> {
  final int id;

  /// i_owe — я должен; owes_me — мне должны.
  final String direction;
  final String personName;
  final String currency;
  final int amount;
  final DateTime date;
  final DateTime? dueDate;
  final String? comment;

  /// Счёт, через который прошли деньги при возникновении долга (необязательно).
  final int? accountId;
  final bool forgiven;
  const PersonalDebt({
    required this.id,
    required this.direction,
    required this.personName,
    required this.currency,
    required this.amount,
    required this.date,
    this.dueDate,
    this.comment,
    this.accountId,
    required this.forgiven,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['direction'] = Variable<String>(direction);
    map['person_name'] = Variable<String>(personName);
    map['currency'] = Variable<String>(currency);
    map['amount'] = Variable<int>(amount);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<DateTime>(dueDate);
    }
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<int>(accountId);
    }
    map['forgiven'] = Variable<bool>(forgiven);
    return map;
  }

  PersonalDebtsCompanion toCompanion(bool nullToAbsent) {
    return PersonalDebtsCompanion(
      id: Value(id),
      direction: Value(direction),
      personName: Value(personName),
      currency: Value(currency),
      amount: Value(amount),
      date: Value(date),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      forgiven: Value(forgiven),
    );
  }

  factory PersonalDebt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonalDebt(
      id: serializer.fromJson<int>(json['id']),
      direction: serializer.fromJson<String>(json['direction']),
      personName: serializer.fromJson<String>(json['personName']),
      currency: serializer.fromJson<String>(json['currency']),
      amount: serializer.fromJson<int>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
      dueDate: serializer.fromJson<DateTime?>(json['dueDate']),
      comment: serializer.fromJson<String?>(json['comment']),
      accountId: serializer.fromJson<int?>(json['accountId']),
      forgiven: serializer.fromJson<bool>(json['forgiven']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'direction': serializer.toJson<String>(direction),
      'personName': serializer.toJson<String>(personName),
      'currency': serializer.toJson<String>(currency),
      'amount': serializer.toJson<int>(amount),
      'date': serializer.toJson<DateTime>(date),
      'dueDate': serializer.toJson<DateTime?>(dueDate),
      'comment': serializer.toJson<String?>(comment),
      'accountId': serializer.toJson<int?>(accountId),
      'forgiven': serializer.toJson<bool>(forgiven),
    };
  }

  PersonalDebt copyWith({
    int? id,
    String? direction,
    String? personName,
    String? currency,
    int? amount,
    DateTime? date,
    Value<DateTime?> dueDate = const Value.absent(),
    Value<String?> comment = const Value.absent(),
    Value<int?> accountId = const Value.absent(),
    bool? forgiven,
  }) => PersonalDebt(
    id: id ?? this.id,
    direction: direction ?? this.direction,
    personName: personName ?? this.personName,
    currency: currency ?? this.currency,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    comment: comment.present ? comment.value : this.comment,
    accountId: accountId.present ? accountId.value : this.accountId,
    forgiven: forgiven ?? this.forgiven,
  );
  PersonalDebt copyWithCompanion(PersonalDebtsCompanion data) {
    return PersonalDebt(
      id: data.id.present ? data.id.value : this.id,
      direction: data.direction.present ? data.direction.value : this.direction,
      personName: data.personName.present
          ? data.personName.value
          : this.personName,
      currency: data.currency.present ? data.currency.value : this.currency,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      comment: data.comment.present ? data.comment.value : this.comment,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      forgiven: data.forgiven.present ? data.forgiven.value : this.forgiven,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonalDebt(')
          ..write('id: $id, ')
          ..write('direction: $direction, ')
          ..write('personName: $personName, ')
          ..write('currency: $currency, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('dueDate: $dueDate, ')
          ..write('comment: $comment, ')
          ..write('accountId: $accountId, ')
          ..write('forgiven: $forgiven')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    direction,
    personName,
    currency,
    amount,
    date,
    dueDate,
    comment,
    accountId,
    forgiven,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonalDebt &&
          other.id == this.id &&
          other.direction == this.direction &&
          other.personName == this.personName &&
          other.currency == this.currency &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.dueDate == this.dueDate &&
          other.comment == this.comment &&
          other.accountId == this.accountId &&
          other.forgiven == this.forgiven);
}

class PersonalDebtsCompanion extends UpdateCompanion<PersonalDebt> {
  final Value<int> id;
  final Value<String> direction;
  final Value<String> personName;
  final Value<String> currency;
  final Value<int> amount;
  final Value<DateTime> date;
  final Value<DateTime?> dueDate;
  final Value<String?> comment;
  final Value<int?> accountId;
  final Value<bool> forgiven;
  const PersonalDebtsCompanion({
    this.id = const Value.absent(),
    this.direction = const Value.absent(),
    this.personName = const Value.absent(),
    this.currency = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.comment = const Value.absent(),
    this.accountId = const Value.absent(),
    this.forgiven = const Value.absent(),
  });
  PersonalDebtsCompanion.insert({
    this.id = const Value.absent(),
    required String direction,
    required String personName,
    this.currency = const Value.absent(),
    required int amount,
    required DateTime date,
    this.dueDate = const Value.absent(),
    this.comment = const Value.absent(),
    this.accountId = const Value.absent(),
    this.forgiven = const Value.absent(),
  }) : direction = Value(direction),
       personName = Value(personName),
       amount = Value(amount),
       date = Value(date);
  static Insertable<PersonalDebt> custom({
    Expression<int>? id,
    Expression<String>? direction,
    Expression<String>? personName,
    Expression<String>? currency,
    Expression<int>? amount,
    Expression<DateTime>? date,
    Expression<DateTime>? dueDate,
    Expression<String>? comment,
    Expression<int>? accountId,
    Expression<bool>? forgiven,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (direction != null) 'direction': direction,
      if (personName != null) 'person_name': personName,
      if (currency != null) 'currency': currency,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (dueDate != null) 'due_date': dueDate,
      if (comment != null) 'comment': comment,
      if (accountId != null) 'account_id': accountId,
      if (forgiven != null) 'forgiven': forgiven,
    });
  }

  PersonalDebtsCompanion copyWith({
    Value<int>? id,
    Value<String>? direction,
    Value<String>? personName,
    Value<String>? currency,
    Value<int>? amount,
    Value<DateTime>? date,
    Value<DateTime?>? dueDate,
    Value<String?>? comment,
    Value<int?>? accountId,
    Value<bool>? forgiven,
  }) {
    return PersonalDebtsCompanion(
      id: id ?? this.id,
      direction: direction ?? this.direction,
      personName: personName ?? this.personName,
      currency: currency ?? this.currency,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      dueDate: dueDate ?? this.dueDate,
      comment: comment ?? this.comment,
      accountId: accountId ?? this.accountId,
      forgiven: forgiven ?? this.forgiven,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (personName.present) {
      map['person_name'] = Variable<String>(personName.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (forgiven.present) {
      map['forgiven'] = Variable<bool>(forgiven.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonalDebtsCompanion(')
          ..write('id: $id, ')
          ..write('direction: $direction, ')
          ..write('personName: $personName, ')
          ..write('currency: $currency, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('dueDate: $dueDate, ')
          ..write('comment: $comment, ')
          ..write('accountId: $accountId, ')
          ..write('forgiven: $forgiven')
          ..write(')'))
        .toString();
  }
}

class $PersonalDebtPaymentsTable extends PersonalDebtPayments
    with TableInfo<$PersonalDebtPaymentsTable, PersonalDebtPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonalDebtPaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _debtIdMeta = const VerificationMeta('debtId');
  @override
  late final GeneratedColumn<int> debtId = GeneratedColumn<int>(
    'debt_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES personal_debts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    check: () => ComparableExpr(amount).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
    'account_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    debtId,
    amount,
    date,
    accountId,
    comment,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'personal_debt_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonalDebtPayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('debt_id')) {
      context.handle(
        _debtIdMeta,
        debtId.isAcceptableOrUnknown(data['debt_id']!, _debtIdMeta),
      );
    } else if (isInserting) {
      context.missing(_debtIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonalDebtPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonalDebtPayment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      debtId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}debt_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}account_id'],
      ),
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
    );
  }

  @override
  $PersonalDebtPaymentsTable createAlias(String alias) {
    return $PersonalDebtPaymentsTable(attachedDatabase, alias);
  }
}

class PersonalDebtPayment extends DataClass
    implements Insertable<PersonalDebtPayment> {
  final int id;
  final int debtId;
  final int amount;
  final DateTime date;
  final int? accountId;
  final String? comment;
  const PersonalDebtPayment({
    required this.id,
    required this.debtId,
    required this.amount,
    required this.date,
    this.accountId,
    this.comment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['debt_id'] = Variable<int>(debtId);
    map['amount'] = Variable<int>(amount);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<int>(accountId);
    }
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    return map;
  }

  PersonalDebtPaymentsCompanion toCompanion(bool nullToAbsent) {
    return PersonalDebtPaymentsCompanion(
      id: Value(id),
      debtId: Value(debtId),
      amount: Value(amount),
      date: Value(date),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
    );
  }

  factory PersonalDebtPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonalDebtPayment(
      id: serializer.fromJson<int>(json['id']),
      debtId: serializer.fromJson<int>(json['debtId']),
      amount: serializer.fromJson<int>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
      accountId: serializer.fromJson<int?>(json['accountId']),
      comment: serializer.fromJson<String?>(json['comment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'debtId': serializer.toJson<int>(debtId),
      'amount': serializer.toJson<int>(amount),
      'date': serializer.toJson<DateTime>(date),
      'accountId': serializer.toJson<int?>(accountId),
      'comment': serializer.toJson<String?>(comment),
    };
  }

  PersonalDebtPayment copyWith({
    int? id,
    int? debtId,
    int? amount,
    DateTime? date,
    Value<int?> accountId = const Value.absent(),
    Value<String?> comment = const Value.absent(),
  }) => PersonalDebtPayment(
    id: id ?? this.id,
    debtId: debtId ?? this.debtId,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    accountId: accountId.present ? accountId.value : this.accountId,
    comment: comment.present ? comment.value : this.comment,
  );
  PersonalDebtPayment copyWithCompanion(PersonalDebtPaymentsCompanion data) {
    return PersonalDebtPayment(
      id: data.id.present ? data.id.value : this.id,
      debtId: data.debtId.present ? data.debtId.value : this.debtId,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      comment: data.comment.present ? data.comment.value : this.comment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonalDebtPayment(')
          ..write('id: $id, ')
          ..write('debtId: $debtId, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('accountId: $accountId, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, debtId, amount, date, accountId, comment);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonalDebtPayment &&
          other.id == this.id &&
          other.debtId == this.debtId &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.accountId == this.accountId &&
          other.comment == this.comment);
}

class PersonalDebtPaymentsCompanion
    extends UpdateCompanion<PersonalDebtPayment> {
  final Value<int> id;
  final Value<int> debtId;
  final Value<int> amount;
  final Value<DateTime> date;
  final Value<int?> accountId;
  final Value<String?> comment;
  const PersonalDebtPaymentsCompanion({
    this.id = const Value.absent(),
    this.debtId = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.accountId = const Value.absent(),
    this.comment = const Value.absent(),
  });
  PersonalDebtPaymentsCompanion.insert({
    this.id = const Value.absent(),
    required int debtId,
    required int amount,
    required DateTime date,
    this.accountId = const Value.absent(),
    this.comment = const Value.absent(),
  }) : debtId = Value(debtId),
       amount = Value(amount),
       date = Value(date);
  static Insertable<PersonalDebtPayment> custom({
    Expression<int>? id,
    Expression<int>? debtId,
    Expression<int>? amount,
    Expression<DateTime>? date,
    Expression<int>? accountId,
    Expression<String>? comment,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (debtId != null) 'debt_id': debtId,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (accountId != null) 'account_id': accountId,
      if (comment != null) 'comment': comment,
    });
  }

  PersonalDebtPaymentsCompanion copyWith({
    Value<int>? id,
    Value<int>? debtId,
    Value<int>? amount,
    Value<DateTime>? date,
    Value<int?>? accountId,
    Value<String?>? comment,
  }) {
    return PersonalDebtPaymentsCompanion(
      id: id ?? this.id,
      debtId: debtId ?? this.debtId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      accountId: accountId ?? this.accountId,
      comment: comment ?? this.comment,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (debtId.present) {
      map['debt_id'] = Variable<int>(debtId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonalDebtPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('debtId: $debtId, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('accountId: $accountId, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }
}

class $NetWorthSnapshotsTable extends NetWorthSnapshots
    with TableInfo<$NetWorthSnapshotsTable, NetWorthSnapshot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NetWorthSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<int> month = GeneratedColumn<int>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _assetsMeta = const VerificationMeta('assets');
  @override
  late final GeneratedColumn<int> assets = GeneratedColumn<int>(
    'assets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _liabilitiesMeta = const VerificationMeta(
    'liabilities',
  );
  @override
  late final GeneratedColumn<int> liabilities = GeneratedColumn<int>(
    'liabilities',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _netWorthMeta = const VerificationMeta(
    'netWorth',
  );
  @override
  late final GeneratedColumn<int> netWorth = GeneratedColumn<int>(
    'net_worth',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    month,
    assets,
    liabilities,
    netWorth,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'net_worth_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<NetWorthSnapshot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('assets')) {
      context.handle(
        _assetsMeta,
        assets.isAcceptableOrUnknown(data['assets']!, _assetsMeta),
      );
    } else if (isInserting) {
      context.missing(_assetsMeta);
    }
    if (data.containsKey('liabilities')) {
      context.handle(
        _liabilitiesMeta,
        liabilities.isAcceptableOrUnknown(
          data['liabilities']!,
          _liabilitiesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_liabilitiesMeta);
    }
    if (data.containsKey('net_worth')) {
      context.handle(
        _netWorthMeta,
        netWorth.isAcceptableOrUnknown(data['net_worth']!, _netWorthMeta),
      );
    } else if (isInserting) {
      context.missing(_netWorthMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NetWorthSnapshot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NetWorthSnapshot(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month'],
      )!,
      assets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}assets'],
      )!,
      liabilities: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}liabilities'],
      )!,
      netWorth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}net_worth'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $NetWorthSnapshotsTable createAlias(String alias) {
    return $NetWorthSnapshotsTable(attachedDatabase, alias);
  }
}

class NetWorthSnapshot extends DataClass
    implements Insertable<NetWorthSnapshot> {
  final int id;

  /// yyyymm
  final int month;
  final int assets;
  final int liabilities;
  final int netWorth;
  final DateTime updatedAt;
  const NetWorthSnapshot({
    required this.id,
    required this.month,
    required this.assets,
    required this.liabilities,
    required this.netWorth,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['month'] = Variable<int>(month);
    map['assets'] = Variable<int>(assets);
    map['liabilities'] = Variable<int>(liabilities);
    map['net_worth'] = Variable<int>(netWorth);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  NetWorthSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return NetWorthSnapshotsCompanion(
      id: Value(id),
      month: Value(month),
      assets: Value(assets),
      liabilities: Value(liabilities),
      netWorth: Value(netWorth),
      updatedAt: Value(updatedAt),
    );
  }

  factory NetWorthSnapshot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NetWorthSnapshot(
      id: serializer.fromJson<int>(json['id']),
      month: serializer.fromJson<int>(json['month']),
      assets: serializer.fromJson<int>(json['assets']),
      liabilities: serializer.fromJson<int>(json['liabilities']),
      netWorth: serializer.fromJson<int>(json['netWorth']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'month': serializer.toJson<int>(month),
      'assets': serializer.toJson<int>(assets),
      'liabilities': serializer.toJson<int>(liabilities),
      'netWorth': serializer.toJson<int>(netWorth),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  NetWorthSnapshot copyWith({
    int? id,
    int? month,
    int? assets,
    int? liabilities,
    int? netWorth,
    DateTime? updatedAt,
  }) => NetWorthSnapshot(
    id: id ?? this.id,
    month: month ?? this.month,
    assets: assets ?? this.assets,
    liabilities: liabilities ?? this.liabilities,
    netWorth: netWorth ?? this.netWorth,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  NetWorthSnapshot copyWithCompanion(NetWorthSnapshotsCompanion data) {
    return NetWorthSnapshot(
      id: data.id.present ? data.id.value : this.id,
      month: data.month.present ? data.month.value : this.month,
      assets: data.assets.present ? data.assets.value : this.assets,
      liabilities: data.liabilities.present
          ? data.liabilities.value
          : this.liabilities,
      netWorth: data.netWorth.present ? data.netWorth.value : this.netWorth,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NetWorthSnapshot(')
          ..write('id: $id, ')
          ..write('month: $month, ')
          ..write('assets: $assets, ')
          ..write('liabilities: $liabilities, ')
          ..write('netWorth: $netWorth, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, month, assets, liabilities, netWorth, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NetWorthSnapshot &&
          other.id == this.id &&
          other.month == this.month &&
          other.assets == this.assets &&
          other.liabilities == this.liabilities &&
          other.netWorth == this.netWorth &&
          other.updatedAt == this.updatedAt);
}

class NetWorthSnapshotsCompanion extends UpdateCompanion<NetWorthSnapshot> {
  final Value<int> id;
  final Value<int> month;
  final Value<int> assets;
  final Value<int> liabilities;
  final Value<int> netWorth;
  final Value<DateTime> updatedAt;
  const NetWorthSnapshotsCompanion({
    this.id = const Value.absent(),
    this.month = const Value.absent(),
    this.assets = const Value.absent(),
    this.liabilities = const Value.absent(),
    this.netWorth = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  NetWorthSnapshotsCompanion.insert({
    this.id = const Value.absent(),
    required int month,
    required int assets,
    required int liabilities,
    required int netWorth,
    required DateTime updatedAt,
  }) : month = Value(month),
       assets = Value(assets),
       liabilities = Value(liabilities),
       netWorth = Value(netWorth),
       updatedAt = Value(updatedAt);
  static Insertable<NetWorthSnapshot> custom({
    Expression<int>? id,
    Expression<int>? month,
    Expression<int>? assets,
    Expression<int>? liabilities,
    Expression<int>? netWorth,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (month != null) 'month': month,
      if (assets != null) 'assets': assets,
      if (liabilities != null) 'liabilities': liabilities,
      if (netWorth != null) 'net_worth': netWorth,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  NetWorthSnapshotsCompanion copyWith({
    Value<int>? id,
    Value<int>? month,
    Value<int>? assets,
    Value<int>? liabilities,
    Value<int>? netWorth,
    Value<DateTime>? updatedAt,
  }) {
    return NetWorthSnapshotsCompanion(
      id: id ?? this.id,
      month: month ?? this.month,
      assets: assets ?? this.assets,
      liabilities: liabilities ?? this.liabilities,
      netWorth: netWorth ?? this.netWorth,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (month.present) {
      map['month'] = Variable<int>(month.value);
    }
    if (assets.present) {
      map['assets'] = Variable<int>(assets.value);
    }
    if (liabilities.present) {
      map['liabilities'] = Variable<int>(liabilities.value);
    }
    if (netWorth.present) {
      map['net_worth'] = Variable<int>(netWorth.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NetWorthSnapshotsCompanion(')
          ..write('id: $id, ')
          ..write('month: $month, ')
          ..write('assets: $assets, ')
          ..write('liabilities: $liabilities, ')
          ..write('netWorth: $netWorth, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $BodyMeasurementsTable extends BodyMeasurements
    with TableInfo<$BodyMeasurementsTable, BodyMeasurement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BodyMeasurementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<int> weight = GeneratedColumn<int>(
    'weight',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chestMeta = const VerificationMeta('chest');
  @override
  late final GeneratedColumn<int> chest = GeneratedColumn<int>(
    'chest',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waistMeta = const VerificationMeta('waist');
  @override
  late final GeneratedColumn<int> waist = GeneratedColumn<int>(
    'waist',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bellyMeta = const VerificationMeta('belly');
  @override
  late final GeneratedColumn<int> belly = GeneratedColumn<int>(
    'belly',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shouldersMeta = const VerificationMeta(
    'shoulders',
  );
  @override
  late final GeneratedColumn<int> shoulders = GeneratedColumn<int>(
    'shoulders',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _armRightMeta = const VerificationMeta(
    'armRight',
  );
  @override
  late final GeneratedColumn<int> armRight = GeneratedColumn<int>(
    'arm_right',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _armLeftMeta = const VerificationMeta(
    'armLeft',
  );
  @override
  late final GeneratedColumn<int> armLeft = GeneratedColumn<int>(
    'arm_left',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _forearmMeta = const VerificationMeta(
    'forearm',
  );
  @override
  late final GeneratedColumn<int> forearm = GeneratedColumn<int>(
    'forearm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hipsMeta = const VerificationMeta('hips');
  @override
  late final GeneratedColumn<int> hips = GeneratedColumn<int>(
    'hips',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _legRightMeta = const VerificationMeta(
    'legRight',
  );
  @override
  late final GeneratedColumn<int> legRight = GeneratedColumn<int>(
    'leg_right',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _legLeftMeta = const VerificationMeta(
    'legLeft',
  );
  @override
  late final GeneratedColumn<int> legLeft = GeneratedColumn<int>(
    'leg_left',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _calvesMeta = const VerificationMeta('calves');
  @override
  late final GeneratedColumn<int> calves = GeneratedColumn<int>(
    'calves',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _neckMeta = const VerificationMeta('neck');
  @override
  late final GeneratedColumn<int> neck = GeneratedColumn<int>(
    'neck',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lowerBellyMeta = const VerificationMeta(
    'lowerBelly',
  );
  @override
  late final GeneratedColumn<int> lowerBelly = GeneratedColumn<int>(
    'lower_belly',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _forearmLeftMeta = const VerificationMeta(
    'forearmLeft',
  );
  @override
  late final GeneratedColumn<int> forearmLeft = GeneratedColumn<int>(
    'forearm_left',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _forearmRightMeta = const VerificationMeta(
    'forearmRight',
  );
  @override
  late final GeneratedColumn<int> forearmRight = GeneratedColumn<int>(
    'forearm_right',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _calfLeftMeta = const VerificationMeta(
    'calfLeft',
  );
  @override
  late final GeneratedColumn<int> calfLeft = GeneratedColumn<int>(
    'calf_left',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _calfRightMeta = const VerificationMeta(
    'calfRight',
  );
  @override
  late final GeneratedColumn<int> calfRight = GeneratedColumn<int>(
    'calf_right',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _backMeta = const VerificationMeta('back');
  @override
  late final GeneratedColumn<int> back = GeneratedColumn<int>(
    'back',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _backWidthMeta = const VerificationMeta(
    'backWidth',
  );
  @override
  late final GeneratedColumn<int> backWidth = GeneratedColumn<int>(
    'back_width',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tricepsMeta = const VerificationMeta(
    'triceps',
  );
  @override
  late final GeneratedColumn<int> triceps = GeneratedColumn<int>(
    'triceps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _glutesMeta = const VerificationMeta('glutes');
  @override
  late final GeneratedColumn<int> glutes = GeneratedColumn<int>(
    'glutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hamstringMeta = const VerificationMeta(
    'hamstring',
  );
  @override
  late final GeneratedColumn<int> hamstring = GeneratedColumn<int>(
    'hamstring',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    weight,
    chest,
    waist,
    belly,
    shoulders,
    armRight,
    armLeft,
    forearm,
    hips,
    legRight,
    legLeft,
    calves,
    neck,
    lowerBelly,
    forearmLeft,
    forearmRight,
    calfLeft,
    calfRight,
    back,
    backWidth,
    triceps,
    glutes,
    hamstring,
    comment,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'body_measurements';
  @override
  VerificationContext validateIntegrity(
    Insertable<BodyMeasurement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    }
    if (data.containsKey('chest')) {
      context.handle(
        _chestMeta,
        chest.isAcceptableOrUnknown(data['chest']!, _chestMeta),
      );
    }
    if (data.containsKey('waist')) {
      context.handle(
        _waistMeta,
        waist.isAcceptableOrUnknown(data['waist']!, _waistMeta),
      );
    }
    if (data.containsKey('belly')) {
      context.handle(
        _bellyMeta,
        belly.isAcceptableOrUnknown(data['belly']!, _bellyMeta),
      );
    }
    if (data.containsKey('shoulders')) {
      context.handle(
        _shouldersMeta,
        shoulders.isAcceptableOrUnknown(data['shoulders']!, _shouldersMeta),
      );
    }
    if (data.containsKey('arm_right')) {
      context.handle(
        _armRightMeta,
        armRight.isAcceptableOrUnknown(data['arm_right']!, _armRightMeta),
      );
    }
    if (data.containsKey('arm_left')) {
      context.handle(
        _armLeftMeta,
        armLeft.isAcceptableOrUnknown(data['arm_left']!, _armLeftMeta),
      );
    }
    if (data.containsKey('forearm')) {
      context.handle(
        _forearmMeta,
        forearm.isAcceptableOrUnknown(data['forearm']!, _forearmMeta),
      );
    }
    if (data.containsKey('hips')) {
      context.handle(
        _hipsMeta,
        hips.isAcceptableOrUnknown(data['hips']!, _hipsMeta),
      );
    }
    if (data.containsKey('leg_right')) {
      context.handle(
        _legRightMeta,
        legRight.isAcceptableOrUnknown(data['leg_right']!, _legRightMeta),
      );
    }
    if (data.containsKey('leg_left')) {
      context.handle(
        _legLeftMeta,
        legLeft.isAcceptableOrUnknown(data['leg_left']!, _legLeftMeta),
      );
    }
    if (data.containsKey('calves')) {
      context.handle(
        _calvesMeta,
        calves.isAcceptableOrUnknown(data['calves']!, _calvesMeta),
      );
    }
    if (data.containsKey('neck')) {
      context.handle(
        _neckMeta,
        neck.isAcceptableOrUnknown(data['neck']!, _neckMeta),
      );
    }
    if (data.containsKey('lower_belly')) {
      context.handle(
        _lowerBellyMeta,
        lowerBelly.isAcceptableOrUnknown(data['lower_belly']!, _lowerBellyMeta),
      );
    }
    if (data.containsKey('forearm_left')) {
      context.handle(
        _forearmLeftMeta,
        forearmLeft.isAcceptableOrUnknown(
          data['forearm_left']!,
          _forearmLeftMeta,
        ),
      );
    }
    if (data.containsKey('forearm_right')) {
      context.handle(
        _forearmRightMeta,
        forearmRight.isAcceptableOrUnknown(
          data['forearm_right']!,
          _forearmRightMeta,
        ),
      );
    }
    if (data.containsKey('calf_left')) {
      context.handle(
        _calfLeftMeta,
        calfLeft.isAcceptableOrUnknown(data['calf_left']!, _calfLeftMeta),
      );
    }
    if (data.containsKey('calf_right')) {
      context.handle(
        _calfRightMeta,
        calfRight.isAcceptableOrUnknown(data['calf_right']!, _calfRightMeta),
      );
    }
    if (data.containsKey('back')) {
      context.handle(
        _backMeta,
        back.isAcceptableOrUnknown(data['back']!, _backMeta),
      );
    }
    if (data.containsKey('back_width')) {
      context.handle(
        _backWidthMeta,
        backWidth.isAcceptableOrUnknown(data['back_width']!, _backWidthMeta),
      );
    }
    if (data.containsKey('triceps')) {
      context.handle(
        _tricepsMeta,
        triceps.isAcceptableOrUnknown(data['triceps']!, _tricepsMeta),
      );
    }
    if (data.containsKey('glutes')) {
      context.handle(
        _glutesMeta,
        glutes.isAcceptableOrUnknown(data['glutes']!, _glutesMeta),
      );
    }
    if (data.containsKey('hamstring')) {
      context.handle(
        _hamstringMeta,
        hamstring.isAcceptableOrUnknown(data['hamstring']!, _hamstringMeta),
      );
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BodyMeasurement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BodyMeasurement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weight'],
      ),
      chest: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chest'],
      ),
      waist: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}waist'],
      ),
      belly: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}belly'],
      ),
      shoulders: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shoulders'],
      ),
      armRight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}arm_right'],
      ),
      armLeft: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}arm_left'],
      ),
      forearm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}forearm'],
      ),
      hips: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hips'],
      ),
      legRight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}leg_right'],
      ),
      legLeft: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}leg_left'],
      ),
      calves: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}calves'],
      ),
      neck: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}neck'],
      ),
      lowerBelly: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lower_belly'],
      ),
      forearmLeft: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}forearm_left'],
      ),
      forearmRight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}forearm_right'],
      ),
      calfLeft: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}calf_left'],
      ),
      calfRight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}calf_right'],
      ),
      back: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}back'],
      ),
      backWidth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}back_width'],
      ),
      triceps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}triceps'],
      ),
      glutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}glutes'],
      ),
      hamstring: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hamstring'],
      ),
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
    );
  }

  @override
  $BodyMeasurementsTable createAlias(String alias) {
    return $BodyMeasurementsTable(attachedDatabase, alias);
  }
}

class BodyMeasurement extends DataClass implements Insertable<BodyMeasurement> {
  final int id;
  final DateTime date;

  /// Граммы.
  final int? weight;

  /// Все объёмы — миллиметры.
  final int? chest;
  final int? waist;
  final int? belly;
  final int? shoulders;
  final int? armRight;
  final int? armLeft;
  final int? forearm;
  final int? hips;
  final int? legRight;
  final int? legLeft;
  final int? calves;
  final int? neck;
  final int? lowerBelly;
  final int? forearmLeft;
  final int? forearmRight;
  final int? calfLeft;
  final int? calfRight;
  final int? back;
  final int? backWidth;
  final int? triceps;
  final int? glutes;
  final int? hamstring;
  final String? comment;
  const BodyMeasurement({
    required this.id,
    required this.date,
    this.weight,
    this.chest,
    this.waist,
    this.belly,
    this.shoulders,
    this.armRight,
    this.armLeft,
    this.forearm,
    this.hips,
    this.legRight,
    this.legLeft,
    this.calves,
    this.neck,
    this.lowerBelly,
    this.forearmLeft,
    this.forearmRight,
    this.calfLeft,
    this.calfRight,
    this.back,
    this.backWidth,
    this.triceps,
    this.glutes,
    this.hamstring,
    this.comment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || weight != null) {
      map['weight'] = Variable<int>(weight);
    }
    if (!nullToAbsent || chest != null) {
      map['chest'] = Variable<int>(chest);
    }
    if (!nullToAbsent || waist != null) {
      map['waist'] = Variable<int>(waist);
    }
    if (!nullToAbsent || belly != null) {
      map['belly'] = Variable<int>(belly);
    }
    if (!nullToAbsent || shoulders != null) {
      map['shoulders'] = Variable<int>(shoulders);
    }
    if (!nullToAbsent || armRight != null) {
      map['arm_right'] = Variable<int>(armRight);
    }
    if (!nullToAbsent || armLeft != null) {
      map['arm_left'] = Variable<int>(armLeft);
    }
    if (!nullToAbsent || forearm != null) {
      map['forearm'] = Variable<int>(forearm);
    }
    if (!nullToAbsent || hips != null) {
      map['hips'] = Variable<int>(hips);
    }
    if (!nullToAbsent || legRight != null) {
      map['leg_right'] = Variable<int>(legRight);
    }
    if (!nullToAbsent || legLeft != null) {
      map['leg_left'] = Variable<int>(legLeft);
    }
    if (!nullToAbsent || calves != null) {
      map['calves'] = Variable<int>(calves);
    }
    if (!nullToAbsent || neck != null) {
      map['neck'] = Variable<int>(neck);
    }
    if (!nullToAbsent || lowerBelly != null) {
      map['lower_belly'] = Variable<int>(lowerBelly);
    }
    if (!nullToAbsent || forearmLeft != null) {
      map['forearm_left'] = Variable<int>(forearmLeft);
    }
    if (!nullToAbsent || forearmRight != null) {
      map['forearm_right'] = Variable<int>(forearmRight);
    }
    if (!nullToAbsent || calfLeft != null) {
      map['calf_left'] = Variable<int>(calfLeft);
    }
    if (!nullToAbsent || calfRight != null) {
      map['calf_right'] = Variable<int>(calfRight);
    }
    if (!nullToAbsent || back != null) {
      map['back'] = Variable<int>(back);
    }
    if (!nullToAbsent || backWidth != null) {
      map['back_width'] = Variable<int>(backWidth);
    }
    if (!nullToAbsent || triceps != null) {
      map['triceps'] = Variable<int>(triceps);
    }
    if (!nullToAbsent || glutes != null) {
      map['glutes'] = Variable<int>(glutes);
    }
    if (!nullToAbsent || hamstring != null) {
      map['hamstring'] = Variable<int>(hamstring);
    }
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    return map;
  }

  BodyMeasurementsCompanion toCompanion(bool nullToAbsent) {
    return BodyMeasurementsCompanion(
      id: Value(id),
      date: Value(date),
      weight: weight == null && nullToAbsent
          ? const Value.absent()
          : Value(weight),
      chest: chest == null && nullToAbsent
          ? const Value.absent()
          : Value(chest),
      waist: waist == null && nullToAbsent
          ? const Value.absent()
          : Value(waist),
      belly: belly == null && nullToAbsent
          ? const Value.absent()
          : Value(belly),
      shoulders: shoulders == null && nullToAbsent
          ? const Value.absent()
          : Value(shoulders),
      armRight: armRight == null && nullToAbsent
          ? const Value.absent()
          : Value(armRight),
      armLeft: armLeft == null && nullToAbsent
          ? const Value.absent()
          : Value(armLeft),
      forearm: forearm == null && nullToAbsent
          ? const Value.absent()
          : Value(forearm),
      hips: hips == null && nullToAbsent ? const Value.absent() : Value(hips),
      legRight: legRight == null && nullToAbsent
          ? const Value.absent()
          : Value(legRight),
      legLeft: legLeft == null && nullToAbsent
          ? const Value.absent()
          : Value(legLeft),
      calves: calves == null && nullToAbsent
          ? const Value.absent()
          : Value(calves),
      neck: neck == null && nullToAbsent ? const Value.absent() : Value(neck),
      lowerBelly: lowerBelly == null && nullToAbsent
          ? const Value.absent()
          : Value(lowerBelly),
      forearmLeft: forearmLeft == null && nullToAbsent
          ? const Value.absent()
          : Value(forearmLeft),
      forearmRight: forearmRight == null && nullToAbsent
          ? const Value.absent()
          : Value(forearmRight),
      calfLeft: calfLeft == null && nullToAbsent
          ? const Value.absent()
          : Value(calfLeft),
      calfRight: calfRight == null && nullToAbsent
          ? const Value.absent()
          : Value(calfRight),
      back: back == null && nullToAbsent ? const Value.absent() : Value(back),
      backWidth: backWidth == null && nullToAbsent
          ? const Value.absent()
          : Value(backWidth),
      triceps: triceps == null && nullToAbsent
          ? const Value.absent()
          : Value(triceps),
      glutes: glutes == null && nullToAbsent
          ? const Value.absent()
          : Value(glutes),
      hamstring: hamstring == null && nullToAbsent
          ? const Value.absent()
          : Value(hamstring),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
    );
  }

  factory BodyMeasurement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BodyMeasurement(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      weight: serializer.fromJson<int?>(json['weight']),
      chest: serializer.fromJson<int?>(json['chest']),
      waist: serializer.fromJson<int?>(json['waist']),
      belly: serializer.fromJson<int?>(json['belly']),
      shoulders: serializer.fromJson<int?>(json['shoulders']),
      armRight: serializer.fromJson<int?>(json['armRight']),
      armLeft: serializer.fromJson<int?>(json['armLeft']),
      forearm: serializer.fromJson<int?>(json['forearm']),
      hips: serializer.fromJson<int?>(json['hips']),
      legRight: serializer.fromJson<int?>(json['legRight']),
      legLeft: serializer.fromJson<int?>(json['legLeft']),
      calves: serializer.fromJson<int?>(json['calves']),
      neck: serializer.fromJson<int?>(json['neck']),
      lowerBelly: serializer.fromJson<int?>(json['lowerBelly']),
      forearmLeft: serializer.fromJson<int?>(json['forearmLeft']),
      forearmRight: serializer.fromJson<int?>(json['forearmRight']),
      calfLeft: serializer.fromJson<int?>(json['calfLeft']),
      calfRight: serializer.fromJson<int?>(json['calfRight']),
      back: serializer.fromJson<int?>(json['back']),
      backWidth: serializer.fromJson<int?>(json['backWidth']),
      triceps: serializer.fromJson<int?>(json['triceps']),
      glutes: serializer.fromJson<int?>(json['glutes']),
      hamstring: serializer.fromJson<int?>(json['hamstring']),
      comment: serializer.fromJson<String?>(json['comment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<DateTime>(date),
      'weight': serializer.toJson<int?>(weight),
      'chest': serializer.toJson<int?>(chest),
      'waist': serializer.toJson<int?>(waist),
      'belly': serializer.toJson<int?>(belly),
      'shoulders': serializer.toJson<int?>(shoulders),
      'armRight': serializer.toJson<int?>(armRight),
      'armLeft': serializer.toJson<int?>(armLeft),
      'forearm': serializer.toJson<int?>(forearm),
      'hips': serializer.toJson<int?>(hips),
      'legRight': serializer.toJson<int?>(legRight),
      'legLeft': serializer.toJson<int?>(legLeft),
      'calves': serializer.toJson<int?>(calves),
      'neck': serializer.toJson<int?>(neck),
      'lowerBelly': serializer.toJson<int?>(lowerBelly),
      'forearmLeft': serializer.toJson<int?>(forearmLeft),
      'forearmRight': serializer.toJson<int?>(forearmRight),
      'calfLeft': serializer.toJson<int?>(calfLeft),
      'calfRight': serializer.toJson<int?>(calfRight),
      'back': serializer.toJson<int?>(back),
      'backWidth': serializer.toJson<int?>(backWidth),
      'triceps': serializer.toJson<int?>(triceps),
      'glutes': serializer.toJson<int?>(glutes),
      'hamstring': serializer.toJson<int?>(hamstring),
      'comment': serializer.toJson<String?>(comment),
    };
  }

  BodyMeasurement copyWith({
    int? id,
    DateTime? date,
    Value<int?> weight = const Value.absent(),
    Value<int?> chest = const Value.absent(),
    Value<int?> waist = const Value.absent(),
    Value<int?> belly = const Value.absent(),
    Value<int?> shoulders = const Value.absent(),
    Value<int?> armRight = const Value.absent(),
    Value<int?> armLeft = const Value.absent(),
    Value<int?> forearm = const Value.absent(),
    Value<int?> hips = const Value.absent(),
    Value<int?> legRight = const Value.absent(),
    Value<int?> legLeft = const Value.absent(),
    Value<int?> calves = const Value.absent(),
    Value<int?> neck = const Value.absent(),
    Value<int?> lowerBelly = const Value.absent(),
    Value<int?> forearmLeft = const Value.absent(),
    Value<int?> forearmRight = const Value.absent(),
    Value<int?> calfLeft = const Value.absent(),
    Value<int?> calfRight = const Value.absent(),
    Value<int?> back = const Value.absent(),
    Value<int?> backWidth = const Value.absent(),
    Value<int?> triceps = const Value.absent(),
    Value<int?> glutes = const Value.absent(),
    Value<int?> hamstring = const Value.absent(),
    Value<String?> comment = const Value.absent(),
  }) => BodyMeasurement(
    id: id ?? this.id,
    date: date ?? this.date,
    weight: weight.present ? weight.value : this.weight,
    chest: chest.present ? chest.value : this.chest,
    waist: waist.present ? waist.value : this.waist,
    belly: belly.present ? belly.value : this.belly,
    shoulders: shoulders.present ? shoulders.value : this.shoulders,
    armRight: armRight.present ? armRight.value : this.armRight,
    armLeft: armLeft.present ? armLeft.value : this.armLeft,
    forearm: forearm.present ? forearm.value : this.forearm,
    hips: hips.present ? hips.value : this.hips,
    legRight: legRight.present ? legRight.value : this.legRight,
    legLeft: legLeft.present ? legLeft.value : this.legLeft,
    calves: calves.present ? calves.value : this.calves,
    neck: neck.present ? neck.value : this.neck,
    lowerBelly: lowerBelly.present ? lowerBelly.value : this.lowerBelly,
    forearmLeft: forearmLeft.present ? forearmLeft.value : this.forearmLeft,
    forearmRight: forearmRight.present ? forearmRight.value : this.forearmRight,
    calfLeft: calfLeft.present ? calfLeft.value : this.calfLeft,
    calfRight: calfRight.present ? calfRight.value : this.calfRight,
    back: back.present ? back.value : this.back,
    backWidth: backWidth.present ? backWidth.value : this.backWidth,
    triceps: triceps.present ? triceps.value : this.triceps,
    glutes: glutes.present ? glutes.value : this.glutes,
    hamstring: hamstring.present ? hamstring.value : this.hamstring,
    comment: comment.present ? comment.value : this.comment,
  );
  BodyMeasurement copyWithCompanion(BodyMeasurementsCompanion data) {
    return BodyMeasurement(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      weight: data.weight.present ? data.weight.value : this.weight,
      chest: data.chest.present ? data.chest.value : this.chest,
      waist: data.waist.present ? data.waist.value : this.waist,
      belly: data.belly.present ? data.belly.value : this.belly,
      shoulders: data.shoulders.present ? data.shoulders.value : this.shoulders,
      armRight: data.armRight.present ? data.armRight.value : this.armRight,
      armLeft: data.armLeft.present ? data.armLeft.value : this.armLeft,
      forearm: data.forearm.present ? data.forearm.value : this.forearm,
      hips: data.hips.present ? data.hips.value : this.hips,
      legRight: data.legRight.present ? data.legRight.value : this.legRight,
      legLeft: data.legLeft.present ? data.legLeft.value : this.legLeft,
      calves: data.calves.present ? data.calves.value : this.calves,
      neck: data.neck.present ? data.neck.value : this.neck,
      lowerBelly: data.lowerBelly.present
          ? data.lowerBelly.value
          : this.lowerBelly,
      forearmLeft: data.forearmLeft.present
          ? data.forearmLeft.value
          : this.forearmLeft,
      forearmRight: data.forearmRight.present
          ? data.forearmRight.value
          : this.forearmRight,
      calfLeft: data.calfLeft.present ? data.calfLeft.value : this.calfLeft,
      calfRight: data.calfRight.present ? data.calfRight.value : this.calfRight,
      back: data.back.present ? data.back.value : this.back,
      backWidth: data.backWidth.present ? data.backWidth.value : this.backWidth,
      triceps: data.triceps.present ? data.triceps.value : this.triceps,
      glutes: data.glutes.present ? data.glutes.value : this.glutes,
      hamstring: data.hamstring.present ? data.hamstring.value : this.hamstring,
      comment: data.comment.present ? data.comment.value : this.comment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BodyMeasurement(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('weight: $weight, ')
          ..write('chest: $chest, ')
          ..write('waist: $waist, ')
          ..write('belly: $belly, ')
          ..write('shoulders: $shoulders, ')
          ..write('armRight: $armRight, ')
          ..write('armLeft: $armLeft, ')
          ..write('forearm: $forearm, ')
          ..write('hips: $hips, ')
          ..write('legRight: $legRight, ')
          ..write('legLeft: $legLeft, ')
          ..write('calves: $calves, ')
          ..write('neck: $neck, ')
          ..write('lowerBelly: $lowerBelly, ')
          ..write('forearmLeft: $forearmLeft, ')
          ..write('forearmRight: $forearmRight, ')
          ..write('calfLeft: $calfLeft, ')
          ..write('calfRight: $calfRight, ')
          ..write('back: $back, ')
          ..write('backWidth: $backWidth, ')
          ..write('triceps: $triceps, ')
          ..write('glutes: $glutes, ')
          ..write('hamstring: $hamstring, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    date,
    weight,
    chest,
    waist,
    belly,
    shoulders,
    armRight,
    armLeft,
    forearm,
    hips,
    legRight,
    legLeft,
    calves,
    neck,
    lowerBelly,
    forearmLeft,
    forearmRight,
    calfLeft,
    calfRight,
    back,
    backWidth,
    triceps,
    glutes,
    hamstring,
    comment,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BodyMeasurement &&
          other.id == this.id &&
          other.date == this.date &&
          other.weight == this.weight &&
          other.chest == this.chest &&
          other.waist == this.waist &&
          other.belly == this.belly &&
          other.shoulders == this.shoulders &&
          other.armRight == this.armRight &&
          other.armLeft == this.armLeft &&
          other.forearm == this.forearm &&
          other.hips == this.hips &&
          other.legRight == this.legRight &&
          other.legLeft == this.legLeft &&
          other.calves == this.calves &&
          other.neck == this.neck &&
          other.lowerBelly == this.lowerBelly &&
          other.forearmLeft == this.forearmLeft &&
          other.forearmRight == this.forearmRight &&
          other.calfLeft == this.calfLeft &&
          other.calfRight == this.calfRight &&
          other.back == this.back &&
          other.backWidth == this.backWidth &&
          other.triceps == this.triceps &&
          other.glutes == this.glutes &&
          other.hamstring == this.hamstring &&
          other.comment == this.comment);
}

class BodyMeasurementsCompanion extends UpdateCompanion<BodyMeasurement> {
  final Value<int> id;
  final Value<DateTime> date;
  final Value<int?> weight;
  final Value<int?> chest;
  final Value<int?> waist;
  final Value<int?> belly;
  final Value<int?> shoulders;
  final Value<int?> armRight;
  final Value<int?> armLeft;
  final Value<int?> forearm;
  final Value<int?> hips;
  final Value<int?> legRight;
  final Value<int?> legLeft;
  final Value<int?> calves;
  final Value<int?> neck;
  final Value<int?> lowerBelly;
  final Value<int?> forearmLeft;
  final Value<int?> forearmRight;
  final Value<int?> calfLeft;
  final Value<int?> calfRight;
  final Value<int?> back;
  final Value<int?> backWidth;
  final Value<int?> triceps;
  final Value<int?> glutes;
  final Value<int?> hamstring;
  final Value<String?> comment;
  const BodyMeasurementsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.weight = const Value.absent(),
    this.chest = const Value.absent(),
    this.waist = const Value.absent(),
    this.belly = const Value.absent(),
    this.shoulders = const Value.absent(),
    this.armRight = const Value.absent(),
    this.armLeft = const Value.absent(),
    this.forearm = const Value.absent(),
    this.hips = const Value.absent(),
    this.legRight = const Value.absent(),
    this.legLeft = const Value.absent(),
    this.calves = const Value.absent(),
    this.neck = const Value.absent(),
    this.lowerBelly = const Value.absent(),
    this.forearmLeft = const Value.absent(),
    this.forearmRight = const Value.absent(),
    this.calfLeft = const Value.absent(),
    this.calfRight = const Value.absent(),
    this.back = const Value.absent(),
    this.backWidth = const Value.absent(),
    this.triceps = const Value.absent(),
    this.glutes = const Value.absent(),
    this.hamstring = const Value.absent(),
    this.comment = const Value.absent(),
  });
  BodyMeasurementsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime date,
    this.weight = const Value.absent(),
    this.chest = const Value.absent(),
    this.waist = const Value.absent(),
    this.belly = const Value.absent(),
    this.shoulders = const Value.absent(),
    this.armRight = const Value.absent(),
    this.armLeft = const Value.absent(),
    this.forearm = const Value.absent(),
    this.hips = const Value.absent(),
    this.legRight = const Value.absent(),
    this.legLeft = const Value.absent(),
    this.calves = const Value.absent(),
    this.neck = const Value.absent(),
    this.lowerBelly = const Value.absent(),
    this.forearmLeft = const Value.absent(),
    this.forearmRight = const Value.absent(),
    this.calfLeft = const Value.absent(),
    this.calfRight = const Value.absent(),
    this.back = const Value.absent(),
    this.backWidth = const Value.absent(),
    this.triceps = const Value.absent(),
    this.glutes = const Value.absent(),
    this.hamstring = const Value.absent(),
    this.comment = const Value.absent(),
  }) : date = Value(date);
  static Insertable<BodyMeasurement> custom({
    Expression<int>? id,
    Expression<DateTime>? date,
    Expression<int>? weight,
    Expression<int>? chest,
    Expression<int>? waist,
    Expression<int>? belly,
    Expression<int>? shoulders,
    Expression<int>? armRight,
    Expression<int>? armLeft,
    Expression<int>? forearm,
    Expression<int>? hips,
    Expression<int>? legRight,
    Expression<int>? legLeft,
    Expression<int>? calves,
    Expression<int>? neck,
    Expression<int>? lowerBelly,
    Expression<int>? forearmLeft,
    Expression<int>? forearmRight,
    Expression<int>? calfLeft,
    Expression<int>? calfRight,
    Expression<int>? back,
    Expression<int>? backWidth,
    Expression<int>? triceps,
    Expression<int>? glutes,
    Expression<int>? hamstring,
    Expression<String>? comment,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (weight != null) 'weight': weight,
      if (chest != null) 'chest': chest,
      if (waist != null) 'waist': waist,
      if (belly != null) 'belly': belly,
      if (shoulders != null) 'shoulders': shoulders,
      if (armRight != null) 'arm_right': armRight,
      if (armLeft != null) 'arm_left': armLeft,
      if (forearm != null) 'forearm': forearm,
      if (hips != null) 'hips': hips,
      if (legRight != null) 'leg_right': legRight,
      if (legLeft != null) 'leg_left': legLeft,
      if (calves != null) 'calves': calves,
      if (neck != null) 'neck': neck,
      if (lowerBelly != null) 'lower_belly': lowerBelly,
      if (forearmLeft != null) 'forearm_left': forearmLeft,
      if (forearmRight != null) 'forearm_right': forearmRight,
      if (calfLeft != null) 'calf_left': calfLeft,
      if (calfRight != null) 'calf_right': calfRight,
      if (back != null) 'back': back,
      if (backWidth != null) 'back_width': backWidth,
      if (triceps != null) 'triceps': triceps,
      if (glutes != null) 'glutes': glutes,
      if (hamstring != null) 'hamstring': hamstring,
      if (comment != null) 'comment': comment,
    });
  }

  BodyMeasurementsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? date,
    Value<int?>? weight,
    Value<int?>? chest,
    Value<int?>? waist,
    Value<int?>? belly,
    Value<int?>? shoulders,
    Value<int?>? armRight,
    Value<int?>? armLeft,
    Value<int?>? forearm,
    Value<int?>? hips,
    Value<int?>? legRight,
    Value<int?>? legLeft,
    Value<int?>? calves,
    Value<int?>? neck,
    Value<int?>? lowerBelly,
    Value<int?>? forearmLeft,
    Value<int?>? forearmRight,
    Value<int?>? calfLeft,
    Value<int?>? calfRight,
    Value<int?>? back,
    Value<int?>? backWidth,
    Value<int?>? triceps,
    Value<int?>? glutes,
    Value<int?>? hamstring,
    Value<String?>? comment,
  }) {
    return BodyMeasurementsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      weight: weight ?? this.weight,
      chest: chest ?? this.chest,
      waist: waist ?? this.waist,
      belly: belly ?? this.belly,
      shoulders: shoulders ?? this.shoulders,
      armRight: armRight ?? this.armRight,
      armLeft: armLeft ?? this.armLeft,
      forearm: forearm ?? this.forearm,
      hips: hips ?? this.hips,
      legRight: legRight ?? this.legRight,
      legLeft: legLeft ?? this.legLeft,
      calves: calves ?? this.calves,
      neck: neck ?? this.neck,
      lowerBelly: lowerBelly ?? this.lowerBelly,
      forearmLeft: forearmLeft ?? this.forearmLeft,
      forearmRight: forearmRight ?? this.forearmRight,
      calfLeft: calfLeft ?? this.calfLeft,
      calfRight: calfRight ?? this.calfRight,
      back: back ?? this.back,
      backWidth: backWidth ?? this.backWidth,
      triceps: triceps ?? this.triceps,
      glutes: glutes ?? this.glutes,
      hamstring: hamstring ?? this.hamstring,
      comment: comment ?? this.comment,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (weight.present) {
      map['weight'] = Variable<int>(weight.value);
    }
    if (chest.present) {
      map['chest'] = Variable<int>(chest.value);
    }
    if (waist.present) {
      map['waist'] = Variable<int>(waist.value);
    }
    if (belly.present) {
      map['belly'] = Variable<int>(belly.value);
    }
    if (shoulders.present) {
      map['shoulders'] = Variable<int>(shoulders.value);
    }
    if (armRight.present) {
      map['arm_right'] = Variable<int>(armRight.value);
    }
    if (armLeft.present) {
      map['arm_left'] = Variable<int>(armLeft.value);
    }
    if (forearm.present) {
      map['forearm'] = Variable<int>(forearm.value);
    }
    if (hips.present) {
      map['hips'] = Variable<int>(hips.value);
    }
    if (legRight.present) {
      map['leg_right'] = Variable<int>(legRight.value);
    }
    if (legLeft.present) {
      map['leg_left'] = Variable<int>(legLeft.value);
    }
    if (calves.present) {
      map['calves'] = Variable<int>(calves.value);
    }
    if (neck.present) {
      map['neck'] = Variable<int>(neck.value);
    }
    if (lowerBelly.present) {
      map['lower_belly'] = Variable<int>(lowerBelly.value);
    }
    if (forearmLeft.present) {
      map['forearm_left'] = Variable<int>(forearmLeft.value);
    }
    if (forearmRight.present) {
      map['forearm_right'] = Variable<int>(forearmRight.value);
    }
    if (calfLeft.present) {
      map['calf_left'] = Variable<int>(calfLeft.value);
    }
    if (calfRight.present) {
      map['calf_right'] = Variable<int>(calfRight.value);
    }
    if (back.present) {
      map['back'] = Variable<int>(back.value);
    }
    if (backWidth.present) {
      map['back_width'] = Variable<int>(backWidth.value);
    }
    if (triceps.present) {
      map['triceps'] = Variable<int>(triceps.value);
    }
    if (glutes.present) {
      map['glutes'] = Variable<int>(glutes.value);
    }
    if (hamstring.present) {
      map['hamstring'] = Variable<int>(hamstring.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BodyMeasurementsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('weight: $weight, ')
          ..write('chest: $chest, ')
          ..write('waist: $waist, ')
          ..write('belly: $belly, ')
          ..write('shoulders: $shoulders, ')
          ..write('armRight: $armRight, ')
          ..write('armLeft: $armLeft, ')
          ..write('forearm: $forearm, ')
          ..write('hips: $hips, ')
          ..write('legRight: $legRight, ')
          ..write('legLeft: $legLeft, ')
          ..write('calves: $calves, ')
          ..write('neck: $neck, ')
          ..write('lowerBelly: $lowerBelly, ')
          ..write('forearmLeft: $forearmLeft, ')
          ..write('forearmRight: $forearmRight, ')
          ..write('calfLeft: $calfLeft, ')
          ..write('calfRight: $calfRight, ')
          ..write('back: $back, ')
          ..write('backWidth: $backWidth, ')
          ..write('triceps: $triceps, ')
          ..write('glutes: $glutes, ')
          ..write('hamstring: $hamstring, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }
}

class $ProgressPhotosTable extends ProgressPhotos
    with TableInfo<$ProgressPhotosTable, ProgressPhoto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProgressPhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _measurementIdMeta = const VerificationMeta(
    'measurementId',
  );
  @override
  late final GeneratedColumn<int> measurementId = GeneratedColumn<int>(
    'measurement_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES body_measurements (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, measurementId, date, fileName];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'progress_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProgressPhoto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('measurement_id')) {
      context.handle(
        _measurementIdMeta,
        measurementId.isAcceptableOrUnknown(
          data['measurement_id']!,
          _measurementIdMeta,
        ),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProgressPhoto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProgressPhoto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      measurementId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}measurement_id'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
    );
  }

  @override
  $ProgressPhotosTable createAlias(String alias) {
    return $ProgressPhotosTable(attachedDatabase, alias);
  }
}

class ProgressPhoto extends DataClass implements Insertable<ProgressPhoto> {
  final int id;
  final int? measurementId;
  final DateTime date;

  /// Имя файла в каталоге документов приложения.
  final String fileName;
  const ProgressPhoto({
    required this.id,
    this.measurementId,
    required this.date,
    required this.fileName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || measurementId != null) {
      map['measurement_id'] = Variable<int>(measurementId);
    }
    map['date'] = Variable<DateTime>(date);
    map['file_name'] = Variable<String>(fileName);
    return map;
  }

  ProgressPhotosCompanion toCompanion(bool nullToAbsent) {
    return ProgressPhotosCompanion(
      id: Value(id),
      measurementId: measurementId == null && nullToAbsent
          ? const Value.absent()
          : Value(measurementId),
      date: Value(date),
      fileName: Value(fileName),
    );
  }

  factory ProgressPhoto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProgressPhoto(
      id: serializer.fromJson<int>(json['id']),
      measurementId: serializer.fromJson<int?>(json['measurementId']),
      date: serializer.fromJson<DateTime>(json['date']),
      fileName: serializer.fromJson<String>(json['fileName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'measurementId': serializer.toJson<int?>(measurementId),
      'date': serializer.toJson<DateTime>(date),
      'fileName': serializer.toJson<String>(fileName),
    };
  }

  ProgressPhoto copyWith({
    int? id,
    Value<int?> measurementId = const Value.absent(),
    DateTime? date,
    String? fileName,
  }) => ProgressPhoto(
    id: id ?? this.id,
    measurementId: measurementId.present
        ? measurementId.value
        : this.measurementId,
    date: date ?? this.date,
    fileName: fileName ?? this.fileName,
  );
  ProgressPhoto copyWithCompanion(ProgressPhotosCompanion data) {
    return ProgressPhoto(
      id: data.id.present ? data.id.value : this.id,
      measurementId: data.measurementId.present
          ? data.measurementId.value
          : this.measurementId,
      date: data.date.present ? data.date.value : this.date,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProgressPhoto(')
          ..write('id: $id, ')
          ..write('measurementId: $measurementId, ')
          ..write('date: $date, ')
          ..write('fileName: $fileName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, measurementId, date, fileName);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProgressPhoto &&
          other.id == this.id &&
          other.measurementId == this.measurementId &&
          other.date == this.date &&
          other.fileName == this.fileName);
}

class ProgressPhotosCompanion extends UpdateCompanion<ProgressPhoto> {
  final Value<int> id;
  final Value<int?> measurementId;
  final Value<DateTime> date;
  final Value<String> fileName;
  const ProgressPhotosCompanion({
    this.id = const Value.absent(),
    this.measurementId = const Value.absent(),
    this.date = const Value.absent(),
    this.fileName = const Value.absent(),
  });
  ProgressPhotosCompanion.insert({
    this.id = const Value.absent(),
    this.measurementId = const Value.absent(),
    required DateTime date,
    required String fileName,
  }) : date = Value(date),
       fileName = Value(fileName);
  static Insertable<ProgressPhoto> custom({
    Expression<int>? id,
    Expression<int>? measurementId,
    Expression<DateTime>? date,
    Expression<String>? fileName,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (measurementId != null) 'measurement_id': measurementId,
      if (date != null) 'date': date,
      if (fileName != null) 'file_name': fileName,
    });
  }

  ProgressPhotosCompanion copyWith({
    Value<int>? id,
    Value<int?>? measurementId,
    Value<DateTime>? date,
    Value<String>? fileName,
  }) {
    return ProgressPhotosCompanion(
      id: id ?? this.id,
      measurementId: measurementId ?? this.measurementId,
      date: date ?? this.date,
      fileName: fileName ?? this.fileName,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (measurementId.present) {
      map['measurement_id'] = Variable<int>(measurementId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProgressPhotosCompanion(')
          ..write('id: $id, ')
          ..write('measurementId: $measurementId, ')
          ..write('date: $date, ')
          ..write('fileName: $fileName')
          ..write(')'))
        .toString();
  }
}

class $ExerciseLibraryTable extends ExerciseLibrary
    with TableInfo<$ExerciseLibraryTable, ExerciseDef> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseLibraryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('strength'),
  );
  static const VerificationMeta _muscleGroupMeta = const VerificationMeta(
    'muscleGroup',
  );
  @override
  late final GeneratedColumn<String> muscleGroup = GeneratedColumn<String>(
    'muscle_group',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    kind,
    muscleGroup,
    isDefault,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_library';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseDef> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('muscle_group')) {
      context.handle(
        _muscleGroupMeta,
        muscleGroup.isAcceptableOrUnknown(
          data['muscle_group']!,
          _muscleGroupMeta,
        ),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExerciseDef map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseDef(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      muscleGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}muscle_group'],
      ),
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
    );
  }

  @override
  $ExerciseLibraryTable createAlias(String alias) {
    return $ExerciseLibraryTable(attachedDatabase, alias);
  }
}

class ExerciseDef extends DataClass implements Insertable<ExerciseDef> {
  final int id;
  final String name;

  /// strength | bodyweight | pullup
  final String kind;
  final String? muscleGroup;
  final bool isDefault;
  const ExerciseDef({
    required this.id,
    required this.name,
    required this.kind,
    this.muscleGroup,
    required this.isDefault,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || muscleGroup != null) {
      map['muscle_group'] = Variable<String>(muscleGroup);
    }
    map['is_default'] = Variable<bool>(isDefault);
    return map;
  }

  ExerciseLibraryCompanion toCompanion(bool nullToAbsent) {
    return ExerciseLibraryCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      muscleGroup: muscleGroup == null && nullToAbsent
          ? const Value.absent()
          : Value(muscleGroup),
      isDefault: Value(isDefault),
    );
  }

  factory ExerciseDef.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseDef(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      muscleGroup: serializer.fromJson<String?>(json['muscleGroup']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'muscleGroup': serializer.toJson<String?>(muscleGroup),
      'isDefault': serializer.toJson<bool>(isDefault),
    };
  }

  ExerciseDef copyWith({
    int? id,
    String? name,
    String? kind,
    Value<String?> muscleGroup = const Value.absent(),
    bool? isDefault,
  }) => ExerciseDef(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    muscleGroup: muscleGroup.present ? muscleGroup.value : this.muscleGroup,
    isDefault: isDefault ?? this.isDefault,
  );
  ExerciseDef copyWithCompanion(ExerciseLibraryCompanion data) {
    return ExerciseDef(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      muscleGroup: data.muscleGroup.present
          ? data.muscleGroup.value
          : this.muscleGroup,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseDef(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('isDefault: $isDefault')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, kind, muscleGroup, isDefault);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseDef &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.muscleGroup == this.muscleGroup &&
          other.isDefault == this.isDefault);
}

class ExerciseLibraryCompanion extends UpdateCompanion<ExerciseDef> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> kind;
  final Value<String?> muscleGroup;
  final Value<bool> isDefault;
  const ExerciseLibraryCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.muscleGroup = const Value.absent(),
    this.isDefault = const Value.absent(),
  });
  ExerciseLibraryCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.kind = const Value.absent(),
    this.muscleGroup = const Value.absent(),
    this.isDefault = const Value.absent(),
  }) : name = Value(name);
  static Insertable<ExerciseDef> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? muscleGroup,
    Expression<bool>? isDefault,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (muscleGroup != null) 'muscle_group': muscleGroup,
      if (isDefault != null) 'is_default': isDefault,
    });
  }

  ExerciseLibraryCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? kind,
    Value<String?>? muscleGroup,
    Value<bool>? isDefault,
  }) {
    return ExerciseLibraryCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (muscleGroup.present) {
      map['muscle_group'] = Variable<String>(muscleGroup.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseLibraryCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('isDefault: $isDefault')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSessionsTable extends WorkoutSessions
    with TableInfo<$WorkoutSessionsTable, WorkoutSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('strength'),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecMeta = const VerificationMeta(
    'durationSec',
  );
  @override
  late final GeneratedColumn<int> durationSec = GeneratedColumn<int>(
    'duration_sec',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    type,
    startedAt,
    finishedAt,
    durationSec,
    comment,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    if (data.containsKey('duration_sec')) {
      context.handle(
        _durationSecMeta,
        durationSec.isAcceptableOrUnknown(
          data['duration_sec']!,
          _durationSecMeta,
        ),
      );
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      ),
      durationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_sec'],
      ),
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
    );
  }

  @override
  $WorkoutSessionsTable createAlias(String alias) {
    return $WorkoutSessionsTable(attachedDatabase, alias);
  }
}

class WorkoutSession extends DataClass implements Insertable<WorkoutSession> {
  final int id;
  final String title;

  /// strength | cardio | functional | stretching | other
  final String type;
  final DateTime startedAt;
  final DateTime? finishedAt;

  /// Продолжительность в секундах (заполняется при завершении или вручную).
  final int? durationSec;
  final String? comment;
  const WorkoutSession({
    required this.id,
    required this.title,
    required this.type,
    required this.startedAt,
    this.finishedAt,
    this.durationSec,
    this.comment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['type'] = Variable<String>(type);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<DateTime>(finishedAt);
    }
    if (!nullToAbsent || durationSec != null) {
      map['duration_sec'] = Variable<int>(durationSec);
    }
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    return map;
  }

  WorkoutSessionsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSessionsCompanion(
      id: Value(id),
      title: Value(title),
      type: Value(type),
      startedAt: Value(startedAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      durationSec: durationSec == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSec),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
    );
  }

  factory WorkoutSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSession(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      type: serializer.fromJson<String>(json['type']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
      durationSec: serializer.fromJson<int?>(json['durationSec']),
      comment: serializer.fromJson<String?>(json['comment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'type': serializer.toJson<String>(type),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
      'durationSec': serializer.toJson<int?>(durationSec),
      'comment': serializer.toJson<String?>(comment),
    };
  }

  WorkoutSession copyWith({
    int? id,
    String? title,
    String? type,
    DateTime? startedAt,
    Value<DateTime?> finishedAt = const Value.absent(),
    Value<int?> durationSec = const Value.absent(),
    Value<String?> comment = const Value.absent(),
  }) => WorkoutSession(
    id: id ?? this.id,
    title: title ?? this.title,
    type: type ?? this.type,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
    durationSec: durationSec.present ? durationSec.value : this.durationSec,
    comment: comment.present ? comment.value : this.comment,
  );
  WorkoutSession copyWithCompanion(WorkoutSessionsCompanion data) {
    return WorkoutSession(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      type: data.type.present ? data.type.value : this.type,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      durationSec: data.durationSec.present
          ? data.durationSec.value
          : this.durationSec,
      comment: data.comment.present ? data.comment.value : this.comment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSession(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('durationSec: $durationSec, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, type, startedAt, finishedAt, durationSec, comment);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSession &&
          other.id == this.id &&
          other.title == this.title &&
          other.type == this.type &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt &&
          other.durationSec == this.durationSec &&
          other.comment == this.comment);
}

class WorkoutSessionsCompanion extends UpdateCompanion<WorkoutSession> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> type;
  final Value<DateTime> startedAt;
  final Value<DateTime?> finishedAt;
  final Value<int?> durationSec;
  final Value<String?> comment;
  const WorkoutSessionsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.type = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.comment = const Value.absent(),
  });
  WorkoutSessionsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.type = const Value.absent(),
    required DateTime startedAt,
    this.finishedAt = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.comment = const Value.absent(),
  }) : title = Value(title),
       startedAt = Value(startedAt);
  static Insertable<WorkoutSession> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? type,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? finishedAt,
    Expression<int>? durationSec,
    Expression<String>? comment,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (type != null) 'type': type,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (durationSec != null) 'duration_sec': durationSec,
      if (comment != null) 'comment': comment,
    });
  }

  WorkoutSessionsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? type,
    Value<DateTime>? startedAt,
    Value<DateTime?>? finishedAt,
    Value<int?>? durationSec,
    Value<String?>? comment,
  }) {
    return WorkoutSessionsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      durationSec: durationSec ?? this.durationSec,
      comment: comment ?? this.comment,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (durationSec.present) {
      map['duration_sec'] = Variable<int>(durationSec.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('durationSec: $durationSec, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }
}

class $WorkoutExercisesTable extends WorkoutExercises
    with TableInfo<$WorkoutExercisesTable, WorkoutExercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<int> exerciseId = GeneratedColumn<int>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercise_library (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bodyWeightMeta = const VerificationMeta(
    'bodyWeight',
  );
  @override
  late final GeneratedColumn<int> bodyWeight = GeneratedColumn<int>(
    'body_weight',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    exerciseId,
    orderIndex,
    bodyWeight,
    comment,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutExercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    }
    if (data.containsKey('body_weight')) {
      context.handle(
        _bodyWeightMeta,
        bodyWeight.isAcceptableOrUnknown(data['body_weight']!, _bodyWeightMeta),
      );
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutExercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutExercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exercise_id'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      bodyWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}body_weight'],
      ),
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
    );
  }

  @override
  $WorkoutExercisesTable createAlias(String alias) {
    return $WorkoutExercisesTable(attachedDatabase, alias);
  }
}

class WorkoutExercise extends DataClass implements Insertable<WorkoutExercise> {
  final int id;
  final int sessionId;
  final int exerciseId;
  final int orderIndex;

  /// Собственный вес (граммы) — для подтягиваний.
  final int? bodyWeight;
  final String? comment;
  const WorkoutExercise({
    required this.id,
    required this.sessionId,
    required this.exerciseId,
    required this.orderIndex,
    this.bodyWeight,
    this.comment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    map['exercise_id'] = Variable<int>(exerciseId);
    map['order_index'] = Variable<int>(orderIndex);
    if (!nullToAbsent || bodyWeight != null) {
      map['body_weight'] = Variable<int>(bodyWeight);
    }
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    return map;
  }

  WorkoutExercisesCompanion toCompanion(bool nullToAbsent) {
    return WorkoutExercisesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      exerciseId: Value(exerciseId),
      orderIndex: Value(orderIndex),
      bodyWeight: bodyWeight == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyWeight),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
    );
  }

  factory WorkoutExercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutExercise(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      exerciseId: serializer.fromJson<int>(json['exerciseId']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      bodyWeight: serializer.fromJson<int?>(json['bodyWeight']),
      comment: serializer.fromJson<String?>(json['comment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'exerciseId': serializer.toJson<int>(exerciseId),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'bodyWeight': serializer.toJson<int?>(bodyWeight),
      'comment': serializer.toJson<String?>(comment),
    };
  }

  WorkoutExercise copyWith({
    int? id,
    int? sessionId,
    int? exerciseId,
    int? orderIndex,
    Value<int?> bodyWeight = const Value.absent(),
    Value<String?> comment = const Value.absent(),
  }) => WorkoutExercise(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    exerciseId: exerciseId ?? this.exerciseId,
    orderIndex: orderIndex ?? this.orderIndex,
    bodyWeight: bodyWeight.present ? bodyWeight.value : this.bodyWeight,
    comment: comment.present ? comment.value : this.comment,
  );
  WorkoutExercise copyWithCompanion(WorkoutExercisesCompanion data) {
    return WorkoutExercise(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      bodyWeight: data.bodyWeight.present
          ? data.bodyWeight.value
          : this.bodyWeight,
      comment: data.comment.present ? data.comment.value : this.comment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutExercise(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('bodyWeight: $bodyWeight, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sessionId, exerciseId, orderIndex, bodyWeight, comment);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutExercise &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.exerciseId == this.exerciseId &&
          other.orderIndex == this.orderIndex &&
          other.bodyWeight == this.bodyWeight &&
          other.comment == this.comment);
}

class WorkoutExercisesCompanion extends UpdateCompanion<WorkoutExercise> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<int> exerciseId;
  final Value<int> orderIndex;
  final Value<int?> bodyWeight;
  final Value<String?> comment;
  const WorkoutExercisesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.bodyWeight = const Value.absent(),
    this.comment = const Value.absent(),
  });
  WorkoutExercisesCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required int exerciseId,
    this.orderIndex = const Value.absent(),
    this.bodyWeight = const Value.absent(),
    this.comment = const Value.absent(),
  }) : sessionId = Value(sessionId),
       exerciseId = Value(exerciseId);
  static Insertable<WorkoutExercise> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<int>? exerciseId,
    Expression<int>? orderIndex,
    Expression<int>? bodyWeight,
    Expression<String>? comment,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (orderIndex != null) 'order_index': orderIndex,
      if (bodyWeight != null) 'body_weight': bodyWeight,
      if (comment != null) 'comment': comment,
    });
  }

  WorkoutExercisesCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<int>? exerciseId,
    Value<int>? orderIndex,
    Value<int?>? bodyWeight,
    Value<String?>? comment,
  }) {
    return WorkoutExercisesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      exerciseId: exerciseId ?? this.exerciseId,
      orderIndex: orderIndex ?? this.orderIndex,
      bodyWeight: bodyWeight ?? this.bodyWeight,
      comment: comment ?? this.comment,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<int>(exerciseId.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (bodyWeight.present) {
      map['body_weight'] = Variable<int>(bodyWeight.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutExercisesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('bodyWeight: $bodyWeight, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSetsTable extends WorkoutSets
    with TableInfo<$WorkoutSetsTable, WorkoutSet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _workoutExerciseIdMeta = const VerificationMeta(
    'workoutExerciseId',
  );
  @override
  late final GeneratedColumn<int> workoutExerciseId = GeneratedColumn<int>(
    'workout_exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_exercises (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<int> weight = GeneratedColumn<int>(
    'weight',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _restSecMeta = const VerificationMeta(
    'restSec',
  );
  @override
  late final GeneratedColumn<int> restSec = GeneratedColumn<int>(
    'rest_sec',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bandMeta = const VerificationMeta('band');
  @override
  late final GeneratedColumn<String> band = GeneratedColumn<String>(
    'band',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workoutExerciseId,
    orderIndex,
    weight,
    reps,
    restSec,
    band,
    comment,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sets';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('workout_exercise_id')) {
      context.handle(
        _workoutExerciseIdMeta,
        workoutExerciseId.isAcceptableOrUnknown(
          data['workout_exercise_id']!,
          _workoutExerciseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workoutExerciseIdMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('rest_sec')) {
      context.handle(
        _restSecMeta,
        restSec.isAcceptableOrUnknown(data['rest_sec']!, _restSecMeta),
      );
    }
    if (data.containsKey('band')) {
      context.handle(
        _bandMeta,
        band.isAcceptableOrUnknown(data['band']!, _bandMeta),
      );
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      workoutExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}workout_exercise_id'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weight'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      restSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_sec'],
      ),
      band: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}band'],
      ),
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
    );
  }

  @override
  $WorkoutSetsTable createAlias(String alias) {
    return $WorkoutSetsTable(attachedDatabase, alias);
  }
}

class WorkoutSet extends DataClass implements Insertable<WorkoutSet> {
  final int id;
  final int workoutExerciseId;
  final int orderIndex;

  /// Вес снаряда / дополнительный вес, граммы.
  final int weight;
  final int reps;
  final int? restSec;

  /// Резинка-помощник (подтягивания): null — без резинки.
  final String? band;
  final String? comment;
  const WorkoutSet({
    required this.id,
    required this.workoutExerciseId,
    required this.orderIndex,
    required this.weight,
    required this.reps,
    this.restSec,
    this.band,
    this.comment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['workout_exercise_id'] = Variable<int>(workoutExerciseId);
    map['order_index'] = Variable<int>(orderIndex);
    map['weight'] = Variable<int>(weight);
    map['reps'] = Variable<int>(reps);
    if (!nullToAbsent || restSec != null) {
      map['rest_sec'] = Variable<int>(restSec);
    }
    if (!nullToAbsent || band != null) {
      map['band'] = Variable<String>(band);
    }
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    return map;
  }

  WorkoutSetsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSetsCompanion(
      id: Value(id),
      workoutExerciseId: Value(workoutExerciseId),
      orderIndex: Value(orderIndex),
      weight: Value(weight),
      reps: Value(reps),
      restSec: restSec == null && nullToAbsent
          ? const Value.absent()
          : Value(restSec),
      band: band == null && nullToAbsent ? const Value.absent() : Value(band),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
    );
  }

  factory WorkoutSet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSet(
      id: serializer.fromJson<int>(json['id']),
      workoutExerciseId: serializer.fromJson<int>(json['workoutExerciseId']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      weight: serializer.fromJson<int>(json['weight']),
      reps: serializer.fromJson<int>(json['reps']),
      restSec: serializer.fromJson<int?>(json['restSec']),
      band: serializer.fromJson<String?>(json['band']),
      comment: serializer.fromJson<String?>(json['comment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'workoutExerciseId': serializer.toJson<int>(workoutExerciseId),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'weight': serializer.toJson<int>(weight),
      'reps': serializer.toJson<int>(reps),
      'restSec': serializer.toJson<int?>(restSec),
      'band': serializer.toJson<String?>(band),
      'comment': serializer.toJson<String?>(comment),
    };
  }

  WorkoutSet copyWith({
    int? id,
    int? workoutExerciseId,
    int? orderIndex,
    int? weight,
    int? reps,
    Value<int?> restSec = const Value.absent(),
    Value<String?> band = const Value.absent(),
    Value<String?> comment = const Value.absent(),
  }) => WorkoutSet(
    id: id ?? this.id,
    workoutExerciseId: workoutExerciseId ?? this.workoutExerciseId,
    orderIndex: orderIndex ?? this.orderIndex,
    weight: weight ?? this.weight,
    reps: reps ?? this.reps,
    restSec: restSec.present ? restSec.value : this.restSec,
    band: band.present ? band.value : this.band,
    comment: comment.present ? comment.value : this.comment,
  );
  WorkoutSet copyWithCompanion(WorkoutSetsCompanion data) {
    return WorkoutSet(
      id: data.id.present ? data.id.value : this.id,
      workoutExerciseId: data.workoutExerciseId.present
          ? data.workoutExerciseId.value
          : this.workoutExerciseId,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      weight: data.weight.present ? data.weight.value : this.weight,
      reps: data.reps.present ? data.reps.value : this.reps,
      restSec: data.restSec.present ? data.restSec.value : this.restSec,
      band: data.band.present ? data.band.value : this.band,
      comment: data.comment.present ? data.comment.value : this.comment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSet(')
          ..write('id: $id, ')
          ..write('workoutExerciseId: $workoutExerciseId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('weight: $weight, ')
          ..write('reps: $reps, ')
          ..write('restSec: $restSec, ')
          ..write('band: $band, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workoutExerciseId,
    orderIndex,
    weight,
    reps,
    restSec,
    band,
    comment,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSet &&
          other.id == this.id &&
          other.workoutExerciseId == this.workoutExerciseId &&
          other.orderIndex == this.orderIndex &&
          other.weight == this.weight &&
          other.reps == this.reps &&
          other.restSec == this.restSec &&
          other.band == this.band &&
          other.comment == this.comment);
}

class WorkoutSetsCompanion extends UpdateCompanion<WorkoutSet> {
  final Value<int> id;
  final Value<int> workoutExerciseId;
  final Value<int> orderIndex;
  final Value<int> weight;
  final Value<int> reps;
  final Value<int?> restSec;
  final Value<String?> band;
  final Value<String?> comment;
  const WorkoutSetsCompanion({
    this.id = const Value.absent(),
    this.workoutExerciseId = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.weight = const Value.absent(),
    this.reps = const Value.absent(),
    this.restSec = const Value.absent(),
    this.band = const Value.absent(),
    this.comment = const Value.absent(),
  });
  WorkoutSetsCompanion.insert({
    this.id = const Value.absent(),
    required int workoutExerciseId,
    this.orderIndex = const Value.absent(),
    this.weight = const Value.absent(),
    this.reps = const Value.absent(),
    this.restSec = const Value.absent(),
    this.band = const Value.absent(),
    this.comment = const Value.absent(),
  }) : workoutExerciseId = Value(workoutExerciseId);
  static Insertable<WorkoutSet> custom({
    Expression<int>? id,
    Expression<int>? workoutExerciseId,
    Expression<int>? orderIndex,
    Expression<int>? weight,
    Expression<int>? reps,
    Expression<int>? restSec,
    Expression<String>? band,
    Expression<String>? comment,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workoutExerciseId != null) 'workout_exercise_id': workoutExerciseId,
      if (orderIndex != null) 'order_index': orderIndex,
      if (weight != null) 'weight': weight,
      if (reps != null) 'reps': reps,
      if (restSec != null) 'rest_sec': restSec,
      if (band != null) 'band': band,
      if (comment != null) 'comment': comment,
    });
  }

  WorkoutSetsCompanion copyWith({
    Value<int>? id,
    Value<int>? workoutExerciseId,
    Value<int>? orderIndex,
    Value<int>? weight,
    Value<int>? reps,
    Value<int?>? restSec,
    Value<String?>? band,
    Value<String?>? comment,
  }) {
    return WorkoutSetsCompanion(
      id: id ?? this.id,
      workoutExerciseId: workoutExerciseId ?? this.workoutExerciseId,
      orderIndex: orderIndex ?? this.orderIndex,
      weight: weight ?? this.weight,
      reps: reps ?? this.reps,
      restSec: restSec ?? this.restSec,
      band: band ?? this.band,
      comment: comment ?? this.comment,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (workoutExerciseId.present) {
      map['workout_exercise_id'] = Variable<int>(workoutExerciseId.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (weight.present) {
      map['weight'] = Variable<int>(weight.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (restSec.present) {
      map['rest_sec'] = Variable<int>(restSec.value);
    }
    if (band.present) {
      map['band'] = Variable<String>(band.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSetsCompanion(')
          ..write('id: $id, ')
          ..write('workoutExerciseId: $workoutExerciseId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('weight: $weight, ')
          ..write('reps: $reps, ')
          ..write('restSec: $restSec, ')
          ..write('band: $band, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }
}

class $ExerciseRecordsTable extends ExerciseRecords
    with TableInfo<$ExerciseRecordsTable, ExerciseRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<int> exerciseId = GeneratedColumn<int>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercise_library (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _recordTypeMeta = const VerificationMeta(
    'recordType',
  );
  @override
  late final GeneratedColumn<String> recordType = GeneratedColumn<String>(
    'record_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<int> value = GeneratedColumn<int>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _achievedAtMeta = const VerificationMeta(
    'achievedAt',
  );
  @override
  late final GeneratedColumn<DateTime> achievedAt = GeneratedColumn<DateTime>(
    'achieved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    exerciseId,
    recordType,
    value,
    sessionId,
    achievedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('record_type')) {
      context.handle(
        _recordTypeMeta,
        recordType.isAcceptableOrUnknown(data['record_type']!, _recordTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_recordTypeMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('achieved_at')) {
      context.handle(
        _achievedAtMeta,
        achievedAt.isAcceptableOrUnknown(data['achieved_at']!, _achievedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_achievedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {exerciseId, recordType},
  ];
  @override
  ExerciseRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exercise_id'],
      )!,
      recordType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_type'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      ),
      achievedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}achieved_at'],
      )!,
    );
  }

  @override
  $ExerciseRecordsTable createAlias(String alias) {
    return $ExerciseRecordsTable(attachedDatabase, alias);
  }
}

class ExerciseRecord extends DataClass implements Insertable<ExerciseRecord> {
  final int id;
  final int exerciseId;

  /// max_weight | max_reps | max_volume_set | max_session_reps
  final String recordType;
  final int value;
  final int? sessionId;
  final DateTime achievedAt;
  const ExerciseRecord({
    required this.id,
    required this.exerciseId,
    required this.recordType,
    required this.value,
    this.sessionId,
    required this.achievedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['exercise_id'] = Variable<int>(exerciseId);
    map['record_type'] = Variable<String>(recordType);
    map['value'] = Variable<int>(value);
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<int>(sessionId);
    }
    map['achieved_at'] = Variable<DateTime>(achievedAt);
    return map;
  }

  ExerciseRecordsCompanion toCompanion(bool nullToAbsent) {
    return ExerciseRecordsCompanion(
      id: Value(id),
      exerciseId: Value(exerciseId),
      recordType: Value(recordType),
      value: Value(value),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      achievedAt: Value(achievedAt),
    );
  }

  factory ExerciseRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseRecord(
      id: serializer.fromJson<int>(json['id']),
      exerciseId: serializer.fromJson<int>(json['exerciseId']),
      recordType: serializer.fromJson<String>(json['recordType']),
      value: serializer.fromJson<int>(json['value']),
      sessionId: serializer.fromJson<int?>(json['sessionId']),
      achievedAt: serializer.fromJson<DateTime>(json['achievedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'exerciseId': serializer.toJson<int>(exerciseId),
      'recordType': serializer.toJson<String>(recordType),
      'value': serializer.toJson<int>(value),
      'sessionId': serializer.toJson<int?>(sessionId),
      'achievedAt': serializer.toJson<DateTime>(achievedAt),
    };
  }

  ExerciseRecord copyWith({
    int? id,
    int? exerciseId,
    String? recordType,
    int? value,
    Value<int?> sessionId = const Value.absent(),
    DateTime? achievedAt,
  }) => ExerciseRecord(
    id: id ?? this.id,
    exerciseId: exerciseId ?? this.exerciseId,
    recordType: recordType ?? this.recordType,
    value: value ?? this.value,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    achievedAt: achievedAt ?? this.achievedAt,
  );
  ExerciseRecord copyWithCompanion(ExerciseRecordsCompanion data) {
    return ExerciseRecord(
      id: data.id.present ? data.id.value : this.id,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      recordType: data.recordType.present
          ? data.recordType.value
          : this.recordType,
      value: data.value.present ? data.value.value : this.value,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      achievedAt: data.achievedAt.present
          ? data.achievedAt.value
          : this.achievedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseRecord(')
          ..write('id: $id, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('recordType: $recordType, ')
          ..write('value: $value, ')
          ..write('sessionId: $sessionId, ')
          ..write('achievedAt: $achievedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, exerciseId, recordType, value, sessionId, achievedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseRecord &&
          other.id == this.id &&
          other.exerciseId == this.exerciseId &&
          other.recordType == this.recordType &&
          other.value == this.value &&
          other.sessionId == this.sessionId &&
          other.achievedAt == this.achievedAt);
}

class ExerciseRecordsCompanion extends UpdateCompanion<ExerciseRecord> {
  final Value<int> id;
  final Value<int> exerciseId;
  final Value<String> recordType;
  final Value<int> value;
  final Value<int?> sessionId;
  final Value<DateTime> achievedAt;
  const ExerciseRecordsCompanion({
    this.id = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.recordType = const Value.absent(),
    this.value = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.achievedAt = const Value.absent(),
  });
  ExerciseRecordsCompanion.insert({
    this.id = const Value.absent(),
    required int exerciseId,
    required String recordType,
    required int value,
    this.sessionId = const Value.absent(),
    required DateTime achievedAt,
  }) : exerciseId = Value(exerciseId),
       recordType = Value(recordType),
       value = Value(value),
       achievedAt = Value(achievedAt);
  static Insertable<ExerciseRecord> custom({
    Expression<int>? id,
    Expression<int>? exerciseId,
    Expression<String>? recordType,
    Expression<int>? value,
    Expression<int>? sessionId,
    Expression<DateTime>? achievedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (recordType != null) 'record_type': recordType,
      if (value != null) 'value': value,
      if (sessionId != null) 'session_id': sessionId,
      if (achievedAt != null) 'achieved_at': achievedAt,
    });
  }

  ExerciseRecordsCompanion copyWith({
    Value<int>? id,
    Value<int>? exerciseId,
    Value<String>? recordType,
    Value<int>? value,
    Value<int?>? sessionId,
    Value<DateTime>? achievedAt,
  }) {
    return ExerciseRecordsCompanion(
      id: id ?? this.id,
      exerciseId: exerciseId ?? this.exerciseId,
      recordType: recordType ?? this.recordType,
      value: value ?? this.value,
      sessionId: sessionId ?? this.sessionId,
      achievedAt: achievedAt ?? this.achievedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<int>(exerciseId.value);
    }
    if (recordType.present) {
      map['record_type'] = Variable<String>(recordType.value);
    }
    if (value.present) {
      map['value'] = Variable<int>(value.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (achievedAt.present) {
      map['achieved_at'] = Variable<DateTime>(achievedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseRecordsCompanion(')
          ..write('id: $id, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('recordType: $recordType, ')
          ..write('value: $value, ')
          ..write('sessionId: $sessionId, ')
          ..write('achievedAt: $achievedAt')
          ..write(')'))
        .toString();
  }
}

class $HabitsTable extends Habits with TableInfo<$HabitsTable, Habit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('check'),
  );
  static const VerificationMeta _scheduleTypeMeta = const VerificationMeta(
    'scheduleType',
  );
  @override
  late final GeneratedColumn<String> scheduleType = GeneratedColumn<String>(
    'schedule_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('daily'),
  );
  static const VerificationMeta _weekdaysMeta = const VerificationMeta(
    'weekdays',
  );
  @override
  late final GeneratedColumn<int> weekdays = GeneratedColumn<int>(
    'weekdays',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(127),
  );
  static const VerificationMeta _reminderMinutesMeta = const VerificationMeta(
    'reminderMinutes',
  );
  @override
  late final GeneratedColumn<int> reminderMinutes = GeneratedColumn<int>(
    'reminder_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    icon,
    scheduleType,
    weekdays,
    reminderMinutes,
    archived,
    createdAt,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habits';
  @override
  VerificationContext validateIntegrity(
    Insertable<Habit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('schedule_type')) {
      context.handle(
        _scheduleTypeMeta,
        scheduleType.isAcceptableOrUnknown(
          data['schedule_type']!,
          _scheduleTypeMeta,
        ),
      );
    }
    if (data.containsKey('weekdays')) {
      context.handle(
        _weekdaysMeta,
        weekdays.isAcceptableOrUnknown(data['weekdays']!, _weekdaysMeta),
      );
    }
    if (data.containsKey('reminder_minutes')) {
      context.handle(
        _reminderMinutesMeta,
        reminderMinutes.isAcceptableOrUnknown(
          data['reminder_minutes']!,
          _reminderMinutesMeta,
        ),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Habit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Habit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      scheduleType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_type'],
      )!,
      weekdays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekdays'],
      )!,
      reminderMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minutes'],
      ),
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $HabitsTable createAlias(String alias) {
    return $HabitsTable(attachedDatabase, alias);
  }
}

class Habit extends DataClass implements Insertable<Habit> {
  final int id;
  final String name;
  final String icon;

  /// daily | weekly
  final String scheduleType;

  /// Битовая маска дней недели (Пн = 1, Вт = 2, ... Вс = 64).
  final int weekdays;

  /// Время напоминания в минутах от полуночи, null — без напоминания.
  final int? reminderMinutes;
  final bool archived;
  final DateTime createdAt;
  final int sortOrder;
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.scheduleType,
    required this.weekdays,
    this.reminderMinutes,
    required this.archived,
    required this.createdAt,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['icon'] = Variable<String>(icon);
    map['schedule_type'] = Variable<String>(scheduleType);
    map['weekdays'] = Variable<int>(weekdays);
    if (!nullToAbsent || reminderMinutes != null) {
      map['reminder_minutes'] = Variable<int>(reminderMinutes);
    }
    map['archived'] = Variable<bool>(archived);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  HabitsCompanion toCompanion(bool nullToAbsent) {
    return HabitsCompanion(
      id: Value(id),
      name: Value(name),
      icon: Value(icon),
      scheduleType: Value(scheduleType),
      weekdays: Value(weekdays),
      reminderMinutes: reminderMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderMinutes),
      archived: Value(archived),
      createdAt: Value(createdAt),
      sortOrder: Value(sortOrder),
    );
  }

  factory Habit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Habit(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      icon: serializer.fromJson<String>(json['icon']),
      scheduleType: serializer.fromJson<String>(json['scheduleType']),
      weekdays: serializer.fromJson<int>(json['weekdays']),
      reminderMinutes: serializer.fromJson<int?>(json['reminderMinutes']),
      archived: serializer.fromJson<bool>(json['archived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<String>(icon),
      'scheduleType': serializer.toJson<String>(scheduleType),
      'weekdays': serializer.toJson<int>(weekdays),
      'reminderMinutes': serializer.toJson<int?>(reminderMinutes),
      'archived': serializer.toJson<bool>(archived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  Habit copyWith({
    int? id,
    String? name,
    String? icon,
    String? scheduleType,
    int? weekdays,
    Value<int?> reminderMinutes = const Value.absent(),
    bool? archived,
    DateTime? createdAt,
    int? sortOrder,
  }) => Habit(
    id: id ?? this.id,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    scheduleType: scheduleType ?? this.scheduleType,
    weekdays: weekdays ?? this.weekdays,
    reminderMinutes: reminderMinutes.present
        ? reminderMinutes.value
        : this.reminderMinutes,
    archived: archived ?? this.archived,
    createdAt: createdAt ?? this.createdAt,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  Habit copyWithCompanion(HabitsCompanion data) {
    return Habit(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      scheduleType: data.scheduleType.present
          ? data.scheduleType.value
          : this.scheduleType,
      weekdays: data.weekdays.present ? data.weekdays.value : this.weekdays,
      reminderMinutes: data.reminderMinutes.present
          ? data.reminderMinutes.value
          : this.reminderMinutes,
      archived: data.archived.present ? data.archived.value : this.archived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Habit(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('scheduleType: $scheduleType, ')
          ..write('weekdays: $weekdays, ')
          ..write('reminderMinutes: $reminderMinutes, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    icon,
    scheduleType,
    weekdays,
    reminderMinutes,
    archived,
    createdAt,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Habit &&
          other.id == this.id &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.scheduleType == this.scheduleType &&
          other.weekdays == this.weekdays &&
          other.reminderMinutes == this.reminderMinutes &&
          other.archived == this.archived &&
          other.createdAt == this.createdAt &&
          other.sortOrder == this.sortOrder);
}

class HabitsCompanion extends UpdateCompanion<Habit> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> icon;
  final Value<String> scheduleType;
  final Value<int> weekdays;
  final Value<int?> reminderMinutes;
  final Value<bool> archived;
  final Value<DateTime> createdAt;
  final Value<int> sortOrder;
  const HabitsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.scheduleType = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
    this.archived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  HabitsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.icon = const Value.absent(),
    this.scheduleType = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
    this.archived = const Value.absent(),
    required DateTime createdAt,
    this.sortOrder = const Value.absent(),
  }) : name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<Habit> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<String>? scheduleType,
    Expression<int>? weekdays,
    Expression<int>? reminderMinutes,
    Expression<bool>? archived,
    Expression<DateTime>? createdAt,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (scheduleType != null) 'schedule_type': scheduleType,
      if (weekdays != null) 'weekdays': weekdays,
      if (reminderMinutes != null) 'reminder_minutes': reminderMinutes,
      if (archived != null) 'archived': archived,
      if (createdAt != null) 'created_at': createdAt,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  HabitsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? icon,
    Value<String>? scheduleType,
    Value<int>? weekdays,
    Value<int?>? reminderMinutes,
    Value<bool>? archived,
    Value<DateTime>? createdAt,
    Value<int>? sortOrder,
  }) {
    return HabitsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      scheduleType: scheduleType ?? this.scheduleType,
      weekdays: weekdays ?? this.weekdays,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      archived: archived ?? this.archived,
      createdAt: createdAt ?? this.createdAt,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (scheduleType.present) {
      map['schedule_type'] = Variable<String>(scheduleType.value);
    }
    if (weekdays.present) {
      map['weekdays'] = Variable<int>(weekdays.value);
    }
    if (reminderMinutes.present) {
      map['reminder_minutes'] = Variable<int>(reminderMinutes.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('scheduleType: $scheduleType, ')
          ..write('weekdays: $weekdays, ')
          ..write('reminderMinutes: $reminderMinutes, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $HabitCompletionsTable extends HabitCompletions
    with TableInfo<$HabitCompletionsTable, HabitCompletion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitCompletionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _habitIdMeta = const VerificationMeta(
    'habitId',
  );
  @override
  late final GeneratedColumn<int> habitId = GeneratedColumn<int>(
    'habit_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES habits (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dayKeyMeta = const VerificationMeta('dayKey');
  @override
  late final GeneratedColumn<int> dayKey = GeneratedColumn<int>(
    'day_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, habitId, dayKey, completedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habit_completions';
  @override
  VerificationContext validateIntegrity(
    Insertable<HabitCompletion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('habit_id')) {
      context.handle(
        _habitIdMeta,
        habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_habitIdMeta);
    }
    if (data.containsKey('day_key')) {
      context.handle(
        _dayKeyMeta,
        dayKey.isAcceptableOrUnknown(data['day_key']!, _dayKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dayKeyMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {habitId, dayKey},
  ];
  @override
  HabitCompletion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabitCompletion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      habitId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}habit_id'],
      )!,
      dayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_key'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
    );
  }

  @override
  $HabitCompletionsTable createAlias(String alias) {
    return $HabitCompletionsTable(attachedDatabase, alias);
  }
}

class HabitCompletion extends DataClass implements Insertable<HabitCompletion> {
  final int id;
  final int habitId;

  /// yyyymmdd
  final int dayKey;
  final DateTime completedAt;
  const HabitCompletion({
    required this.id,
    required this.habitId,
    required this.dayKey,
    required this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['habit_id'] = Variable<int>(habitId);
    map['day_key'] = Variable<int>(dayKey);
    map['completed_at'] = Variable<DateTime>(completedAt);
    return map;
  }

  HabitCompletionsCompanion toCompanion(bool nullToAbsent) {
    return HabitCompletionsCompanion(
      id: Value(id),
      habitId: Value(habitId),
      dayKey: Value(dayKey),
      completedAt: Value(completedAt),
    );
  }

  factory HabitCompletion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HabitCompletion(
      id: serializer.fromJson<int>(json['id']),
      habitId: serializer.fromJson<int>(json['habitId']),
      dayKey: serializer.fromJson<int>(json['dayKey']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'habitId': serializer.toJson<int>(habitId),
      'dayKey': serializer.toJson<int>(dayKey),
      'completedAt': serializer.toJson<DateTime>(completedAt),
    };
  }

  HabitCompletion copyWith({
    int? id,
    int? habitId,
    int? dayKey,
    DateTime? completedAt,
  }) => HabitCompletion(
    id: id ?? this.id,
    habitId: habitId ?? this.habitId,
    dayKey: dayKey ?? this.dayKey,
    completedAt: completedAt ?? this.completedAt,
  );
  HabitCompletion copyWithCompanion(HabitCompletionsCompanion data) {
    return HabitCompletion(
      id: data.id.present ? data.id.value : this.id,
      habitId: data.habitId.present ? data.habitId.value : this.habitId,
      dayKey: data.dayKey.present ? data.dayKey.value : this.dayKey,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HabitCompletion(')
          ..write('id: $id, ')
          ..write('habitId: $habitId, ')
          ..write('dayKey: $dayKey, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, habitId, dayKey, completedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HabitCompletion &&
          other.id == this.id &&
          other.habitId == this.habitId &&
          other.dayKey == this.dayKey &&
          other.completedAt == this.completedAt);
}

class HabitCompletionsCompanion extends UpdateCompanion<HabitCompletion> {
  final Value<int> id;
  final Value<int> habitId;
  final Value<int> dayKey;
  final Value<DateTime> completedAt;
  const HabitCompletionsCompanion({
    this.id = const Value.absent(),
    this.habitId = const Value.absent(),
    this.dayKey = const Value.absent(),
    this.completedAt = const Value.absent(),
  });
  HabitCompletionsCompanion.insert({
    this.id = const Value.absent(),
    required int habitId,
    required int dayKey,
    required DateTime completedAt,
  }) : habitId = Value(habitId),
       dayKey = Value(dayKey),
       completedAt = Value(completedAt);
  static Insertable<HabitCompletion> custom({
    Expression<int>? id,
    Expression<int>? habitId,
    Expression<int>? dayKey,
    Expression<DateTime>? completedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (habitId != null) 'habit_id': habitId,
      if (dayKey != null) 'day_key': dayKey,
      if (completedAt != null) 'completed_at': completedAt,
    });
  }

  HabitCompletionsCompanion copyWith({
    Value<int>? id,
    Value<int>? habitId,
    Value<int>? dayKey,
    Value<DateTime>? completedAt,
  }) {
    return HabitCompletionsCompanion(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      dayKey: dayKey ?? this.dayKey,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (habitId.present) {
      map['habit_id'] = Variable<int>(habitId.value);
    }
    if (dayKey.present) {
      map['day_key'] = Variable<int>(dayKey.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitCompletionsCompanion(')
          ..write('id: $id, ')
          ..write('habitId: $habitId, ')
          ..write('dayKey: $dayKey, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }
}

class $GoalsTable extends Goals with TableInfo<$GoalsTable, Goal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deadlineMeta = const VerificationMeta(
    'deadline',
  );
  @override
  late final GeneratedColumn<DateTime> deadline = GeneratedColumn<DateTime>(
    'deadline',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startValueMeta = const VerificationMeta(
    'startValue',
  );
  @override
  late final GeneratedColumn<double> startValue = GeneratedColumn<double>(
    'start_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _targetValueMeta = const VerificationMeta(
    'targetValue',
  );
  @override
  late final GeneratedColumn<double> targetValue = GeneratedColumn<double>(
    'target_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentValueMeta = const VerificationMeta(
    'currentValue',
  );
  @override
  late final GeneratedColumn<double> currentValue = GeneratedColumn<double>(
    'current_value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    description,
    category,
    startDate,
    deadline,
    startValue,
    targetValue,
    currentValue,
    unit,
    status,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<Goal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('deadline')) {
      context.handle(
        _deadlineMeta,
        deadline.isAcceptableOrUnknown(data['deadline']!, _deadlineMeta),
      );
    }
    if (data.containsKey('start_value')) {
      context.handle(
        _startValueMeta,
        startValue.isAcceptableOrUnknown(data['start_value']!, _startValueMeta),
      );
    }
    if (data.containsKey('target_value')) {
      context.handle(
        _targetValueMeta,
        targetValue.isAcceptableOrUnknown(
          data['target_value']!,
          _targetValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetValueMeta);
    }
    if (data.containsKey('current_value')) {
      context.handle(
        _currentValueMeta,
        currentValue.isAcceptableOrUnknown(
          data['current_value']!,
          _currentValueMeta,
        ),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Goal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Goal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      deadline: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deadline'],
      ),
      startValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_value'],
      )!,
      targetValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_value'],
      )!,
      currentValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}current_value'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $GoalsTable createAlias(String alias) {
    return $GoalsTable(attachedDatabase, alias);
  }
}

class Goal extends DataClass implements Insertable<Goal> {
  final int id;
  final String title;
  final String? description;

  /// finance | health | career | education | growth
  final String category;
  final DateTime startDate;
  final DateTime? deadline;
  final double startValue;
  final double targetValue;
  final double currentValue;
  final String? unit;

  /// active | done | archived
  final String status;
  final DateTime createdAt;
  const Goal({
    required this.id,
    required this.title,
    this.description,
    required this.category,
    required this.startDate,
    this.deadline,
    required this.startValue,
    required this.targetValue,
    required this.currentValue,
    this.unit,
    required this.status,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['category'] = Variable<String>(category);
    map['start_date'] = Variable<DateTime>(startDate);
    if (!nullToAbsent || deadline != null) {
      map['deadline'] = Variable<DateTime>(deadline);
    }
    map['start_value'] = Variable<double>(startValue);
    map['target_value'] = Variable<double>(targetValue);
    map['current_value'] = Variable<double>(currentValue);
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  GoalsCompanion toCompanion(bool nullToAbsent) {
    return GoalsCompanion(
      id: Value(id),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      category: Value(category),
      startDate: Value(startDate),
      deadline: deadline == null && nullToAbsent
          ? const Value.absent()
          : Value(deadline),
      startValue: Value(startValue),
      targetValue: Value(targetValue),
      currentValue: Value(currentValue),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      status: Value(status),
      createdAt: Value(createdAt),
    );
  }

  factory Goal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Goal(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      category: serializer.fromJson<String>(json['category']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      deadline: serializer.fromJson<DateTime?>(json['deadline']),
      startValue: serializer.fromJson<double>(json['startValue']),
      targetValue: serializer.fromJson<double>(json['targetValue']),
      currentValue: serializer.fromJson<double>(json['currentValue']),
      unit: serializer.fromJson<String?>(json['unit']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'category': serializer.toJson<String>(category),
      'startDate': serializer.toJson<DateTime>(startDate),
      'deadline': serializer.toJson<DateTime?>(deadline),
      'startValue': serializer.toJson<double>(startValue),
      'targetValue': serializer.toJson<double>(targetValue),
      'currentValue': serializer.toJson<double>(currentValue),
      'unit': serializer.toJson<String?>(unit),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Goal copyWith({
    int? id,
    String? title,
    Value<String?> description = const Value.absent(),
    String? category,
    DateTime? startDate,
    Value<DateTime?> deadline = const Value.absent(),
    double? startValue,
    double? targetValue,
    double? currentValue,
    Value<String?> unit = const Value.absent(),
    String? status,
    DateTime? createdAt,
  }) => Goal(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description.present ? description.value : this.description,
    category: category ?? this.category,
    startDate: startDate ?? this.startDate,
    deadline: deadline.present ? deadline.value : this.deadline,
    startValue: startValue ?? this.startValue,
    targetValue: targetValue ?? this.targetValue,
    currentValue: currentValue ?? this.currentValue,
    unit: unit.present ? unit.value : this.unit,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
  );
  Goal copyWithCompanion(GoalsCompanion data) {
    return Goal(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      category: data.category.present ? data.category.value : this.category,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      deadline: data.deadline.present ? data.deadline.value : this.deadline,
      startValue: data.startValue.present
          ? data.startValue.value
          : this.startValue,
      targetValue: data.targetValue.present
          ? data.targetValue.value
          : this.targetValue,
      currentValue: data.currentValue.present
          ? data.currentValue.value
          : this.currentValue,
      unit: data.unit.present ? data.unit.value : this.unit,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Goal(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('startDate: $startDate, ')
          ..write('deadline: $deadline, ')
          ..write('startValue: $startValue, ')
          ..write('targetValue: $targetValue, ')
          ..write('currentValue: $currentValue, ')
          ..write('unit: $unit, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    category,
    startDate,
    deadline,
    startValue,
    targetValue,
    currentValue,
    unit,
    status,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Goal &&
          other.id == this.id &&
          other.title == this.title &&
          other.description == this.description &&
          other.category == this.category &&
          other.startDate == this.startDate &&
          other.deadline == this.deadline &&
          other.startValue == this.startValue &&
          other.targetValue == this.targetValue &&
          other.currentValue == this.currentValue &&
          other.unit == this.unit &&
          other.status == this.status &&
          other.createdAt == this.createdAt);
}

class GoalsCompanion extends UpdateCompanion<Goal> {
  final Value<int> id;
  final Value<String> title;
  final Value<String?> description;
  final Value<String> category;
  final Value<DateTime> startDate;
  final Value<DateTime?> deadline;
  final Value<double> startValue;
  final Value<double> targetValue;
  final Value<double> currentValue;
  final Value<String?> unit;
  final Value<String> status;
  final Value<DateTime> createdAt;
  const GoalsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.startDate = const Value.absent(),
    this.deadline = const Value.absent(),
    this.startValue = const Value.absent(),
    this.targetValue = const Value.absent(),
    this.currentValue = const Value.absent(),
    this.unit = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  GoalsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.description = const Value.absent(),
    required String category,
    required DateTime startDate,
    this.deadline = const Value.absent(),
    this.startValue = const Value.absent(),
    required double targetValue,
    this.currentValue = const Value.absent(),
    this.unit = const Value.absent(),
    this.status = const Value.absent(),
    required DateTime createdAt,
  }) : title = Value(title),
       category = Value(category),
       startDate = Value(startDate),
       targetValue = Value(targetValue),
       createdAt = Value(createdAt);
  static Insertable<Goal> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? category,
    Expression<DateTime>? startDate,
    Expression<DateTime>? deadline,
    Expression<double>? startValue,
    Expression<double>? targetValue,
    Expression<double>? currentValue,
    Expression<String>? unit,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (startDate != null) 'start_date': startDate,
      if (deadline != null) 'deadline': deadline,
      if (startValue != null) 'start_value': startValue,
      if (targetValue != null) 'target_value': targetValue,
      if (currentValue != null) 'current_value': currentValue,
      if (unit != null) 'unit': unit,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  GoalsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String?>? description,
    Value<String>? category,
    Value<DateTime>? startDate,
    Value<DateTime?>? deadline,
    Value<double>? startValue,
    Value<double>? targetValue,
    Value<double>? currentValue,
    Value<String?>? unit,
    Value<String>? status,
    Value<DateTime>? createdAt,
  }) {
    return GoalsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      startDate: startDate ?? this.startDate,
      deadline: deadline ?? this.deadline,
      startValue: startValue ?? this.startValue,
      targetValue: targetValue ?? this.targetValue,
      currentValue: currentValue ?? this.currentValue,
      unit: unit ?? this.unit,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (deadline.present) {
      map['deadline'] = Variable<DateTime>(deadline.value);
    }
    if (startValue.present) {
      map['start_value'] = Variable<double>(startValue.value);
    }
    if (targetValue.present) {
      map['target_value'] = Variable<double>(targetValue.value);
    }
    if (currentValue.present) {
      map['current_value'] = Variable<double>(currentValue.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('startDate: $startDate, ')
          ..write('deadline: $deadline, ')
          ..write('startValue: $startValue, ')
          ..write('targetValue: $targetValue, ')
          ..write('currentValue: $currentValue, ')
          ..write('unit: $unit, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $GoalProgressTable extends GoalProgress
    with TableInfo<$GoalProgressTable, GoalProgressEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<int> goalId = GeneratedColumn<int>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES goals (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, goalId, date, value, note];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goal_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<GoalProgressEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GoalProgressEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalProgressEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $GoalProgressTable createAlias(String alias) {
    return $GoalProgressTable(attachedDatabase, alias);
  }
}

class GoalProgressEntry extends DataClass
    implements Insertable<GoalProgressEntry> {
  final int id;
  final int goalId;
  final DateTime date;
  final double value;
  final String? note;
  const GoalProgressEntry({
    required this.id,
    required this.goalId,
    required this.date,
    required this.value,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['goal_id'] = Variable<int>(goalId);
    map['date'] = Variable<DateTime>(date);
    map['value'] = Variable<double>(value);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  GoalProgressCompanion toCompanion(bool nullToAbsent) {
    return GoalProgressCompanion(
      id: Value(id),
      goalId: Value(goalId),
      date: Value(date),
      value: Value(value),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory GoalProgressEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalProgressEntry(
      id: serializer.fromJson<int>(json['id']),
      goalId: serializer.fromJson<int>(json['goalId']),
      date: serializer.fromJson<DateTime>(json['date']),
      value: serializer.fromJson<double>(json['value']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'goalId': serializer.toJson<int>(goalId),
      'date': serializer.toJson<DateTime>(date),
      'value': serializer.toJson<double>(value),
      'note': serializer.toJson<String?>(note),
    };
  }

  GoalProgressEntry copyWith({
    int? id,
    int? goalId,
    DateTime? date,
    double? value,
    Value<String?> note = const Value.absent(),
  }) => GoalProgressEntry(
    id: id ?? this.id,
    goalId: goalId ?? this.goalId,
    date: date ?? this.date,
    value: value ?? this.value,
    note: note.present ? note.value : this.note,
  );
  GoalProgressEntry copyWithCompanion(GoalProgressCompanion data) {
    return GoalProgressEntry(
      id: data.id.present ? data.id.value : this.id,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      date: data.date.present ? data.date.value : this.date,
      value: data.value.present ? data.value.value : this.value,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalProgressEntry(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('date: $date, ')
          ..write('value: $value, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, goalId, date, value, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalProgressEntry &&
          other.id == this.id &&
          other.goalId == this.goalId &&
          other.date == this.date &&
          other.value == this.value &&
          other.note == this.note);
}

class GoalProgressCompanion extends UpdateCompanion<GoalProgressEntry> {
  final Value<int> id;
  final Value<int> goalId;
  final Value<DateTime> date;
  final Value<double> value;
  final Value<String?> note;
  const GoalProgressCompanion({
    this.id = const Value.absent(),
    this.goalId = const Value.absent(),
    this.date = const Value.absent(),
    this.value = const Value.absent(),
    this.note = const Value.absent(),
  });
  GoalProgressCompanion.insert({
    this.id = const Value.absent(),
    required int goalId,
    required DateTime date,
    required double value,
    this.note = const Value.absent(),
  }) : goalId = Value(goalId),
       date = Value(date),
       value = Value(value);
  static Insertable<GoalProgressEntry> custom({
    Expression<int>? id,
    Expression<int>? goalId,
    Expression<DateTime>? date,
    Expression<double>? value,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (goalId != null) 'goal_id': goalId,
      if (date != null) 'date': date,
      if (value != null) 'value': value,
      if (note != null) 'note': note,
    });
  }

  GoalProgressCompanion copyWith({
    Value<int>? id,
    Value<int>? goalId,
    Value<DateTime>? date,
    Value<double>? value,
    Value<String?>? note,
  }) {
    return GoalProgressCompanion(
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      date: date ?? this.date,
      value: value ?? this.value,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<int>(goalId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalProgressCompanion(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('date: $date, ')
          ..write('value: $value, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

class $GoalMilestonesTable extends GoalMilestones
    with TableInfo<$GoalMilestonesTable, GoalMilestone> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalMilestonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<int> goalId = GeneratedColumn<int>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES goals (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    goalId,
    title,
    dueDate,
    done,
    orderIndex,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goal_milestones';
  @override
  VerificationContext validateIntegrity(
    Insertable<GoalMilestone> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GoalMilestone map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalMilestone(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      ),
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}done'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
    );
  }

  @override
  $GoalMilestonesTable createAlias(String alias) {
    return $GoalMilestonesTable(attachedDatabase, alias);
  }
}

class GoalMilestone extends DataClass implements Insertable<GoalMilestone> {
  final int id;
  final int goalId;
  final String title;
  final DateTime? dueDate;
  final bool done;
  final int orderIndex;
  const GoalMilestone({
    required this.id,
    required this.goalId,
    required this.title,
    this.dueDate,
    required this.done,
    required this.orderIndex,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['goal_id'] = Variable<int>(goalId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<DateTime>(dueDate);
    }
    map['done'] = Variable<bool>(done);
    map['order_index'] = Variable<int>(orderIndex);
    return map;
  }

  GoalMilestonesCompanion toCompanion(bool nullToAbsent) {
    return GoalMilestonesCompanion(
      id: Value(id),
      goalId: Value(goalId),
      title: Value(title),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      done: Value(done),
      orderIndex: Value(orderIndex),
    );
  }

  factory GoalMilestone.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalMilestone(
      id: serializer.fromJson<int>(json['id']),
      goalId: serializer.fromJson<int>(json['goalId']),
      title: serializer.fromJson<String>(json['title']),
      dueDate: serializer.fromJson<DateTime?>(json['dueDate']),
      done: serializer.fromJson<bool>(json['done']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'goalId': serializer.toJson<int>(goalId),
      'title': serializer.toJson<String>(title),
      'dueDate': serializer.toJson<DateTime?>(dueDate),
      'done': serializer.toJson<bool>(done),
      'orderIndex': serializer.toJson<int>(orderIndex),
    };
  }

  GoalMilestone copyWith({
    int? id,
    int? goalId,
    String? title,
    Value<DateTime?> dueDate = const Value.absent(),
    bool? done,
    int? orderIndex,
  }) => GoalMilestone(
    id: id ?? this.id,
    goalId: goalId ?? this.goalId,
    title: title ?? this.title,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    done: done ?? this.done,
    orderIndex: orderIndex ?? this.orderIndex,
  );
  GoalMilestone copyWithCompanion(GoalMilestonesCompanion data) {
    return GoalMilestone(
      id: data.id.present ? data.id.value : this.id,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      title: data.title.present ? data.title.value : this.title,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      done: data.done.present ? data.done.value : this.done,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalMilestone(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('title: $title, ')
          ..write('dueDate: $dueDate, ')
          ..write('done: $done, ')
          ..write('orderIndex: $orderIndex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, goalId, title, dueDate, done, orderIndex);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalMilestone &&
          other.id == this.id &&
          other.goalId == this.goalId &&
          other.title == this.title &&
          other.dueDate == this.dueDate &&
          other.done == this.done &&
          other.orderIndex == this.orderIndex);
}

class GoalMilestonesCompanion extends UpdateCompanion<GoalMilestone> {
  final Value<int> id;
  final Value<int> goalId;
  final Value<String> title;
  final Value<DateTime?> dueDate;
  final Value<bool> done;
  final Value<int> orderIndex;
  const GoalMilestonesCompanion({
    this.id = const Value.absent(),
    this.goalId = const Value.absent(),
    this.title = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.done = const Value.absent(),
    this.orderIndex = const Value.absent(),
  });
  GoalMilestonesCompanion.insert({
    this.id = const Value.absent(),
    required int goalId,
    required String title,
    this.dueDate = const Value.absent(),
    this.done = const Value.absent(),
    this.orderIndex = const Value.absent(),
  }) : goalId = Value(goalId),
       title = Value(title);
  static Insertable<GoalMilestone> custom({
    Expression<int>? id,
    Expression<int>? goalId,
    Expression<String>? title,
    Expression<DateTime>? dueDate,
    Expression<bool>? done,
    Expression<int>? orderIndex,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (goalId != null) 'goal_id': goalId,
      if (title != null) 'title': title,
      if (dueDate != null) 'due_date': dueDate,
      if (done != null) 'done': done,
      if (orderIndex != null) 'order_index': orderIndex,
    });
  }

  GoalMilestonesCompanion copyWith({
    Value<int>? id,
    Value<int>? goalId,
    Value<String>? title,
    Value<DateTime?>? dueDate,
    Value<bool>? done,
    Value<int>? orderIndex,
  }) {
    return GoalMilestonesCompanion(
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      title: title ?? this.title,
      dueDate: dueDate ?? this.dueDate,
      done: done ?? this.done,
      orderIndex: orderIndex ?? this.orderIndex,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<int>(goalId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalMilestonesCompanion(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('title: $title, ')
          ..write('dueDate: $dueDate, ')
          ..write('done: $done, ')
          ..write('orderIndex: $orderIndex')
          ..write(')'))
        .toString();
  }
}

class $TasksTable extends Tasks with TableInfo<$TasksTable, Task> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('todo'),
  );
  static const VerificationMeta _reminderAtMeta = const VerificationMeta(
    'reminderAt',
  );
  @override
  late final GeneratedColumn<DateTime> reminderAt = GeneratedColumn<DateTime>(
    'reminder_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<int> goalId = GeneratedColumn<int>(
    'goal_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES goals (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    notes,
    dueDate,
    priority,
    category,
    status,
    reminderAt,
    completedAt,
    goalId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Task> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('reminder_at')) {
      context.handle(
        _reminderAtMeta,
        reminderAt.isAcceptableOrUnknown(data['reminder_at']!, _reminderAtMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Task map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Task(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      reminderAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reminder_at'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }
}

class Task extends DataClass implements Insertable<Task> {
  final int id;
  final String title;
  final String? notes;
  final DateTime? dueDate;

  /// 0 — нет, 1 — низкий, 2 — средний, 3 — высокий.
  final int priority;
  final String? category;

  /// todo | in_progress | done
  final String status;
  final DateTime? reminderAt;
  final DateTime? completedAt;
  final int? goalId;
  final DateTime createdAt;
  const Task({
    required this.id,
    required this.title,
    this.notes,
    this.dueDate,
    required this.priority,
    this.category,
    required this.status,
    this.reminderAt,
    this.completedAt,
    this.goalId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<DateTime>(dueDate);
    }
    map['priority'] = Variable<int>(priority);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || reminderAt != null) {
      map['reminder_at'] = Variable<DateTime>(reminderAt);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || goalId != null) {
      map['goal_id'] = Variable<int>(goalId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      title: Value(title),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      priority: Value(priority),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      status: Value(status),
      reminderAt: reminderAt == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      goalId: goalId == null && nullToAbsent
          ? const Value.absent()
          : Value(goalId),
      createdAt: Value(createdAt),
    );
  }

  factory Task.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Task(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      notes: serializer.fromJson<String?>(json['notes']),
      dueDate: serializer.fromJson<DateTime?>(json['dueDate']),
      priority: serializer.fromJson<int>(json['priority']),
      category: serializer.fromJson<String?>(json['category']),
      status: serializer.fromJson<String>(json['status']),
      reminderAt: serializer.fromJson<DateTime?>(json['reminderAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      goalId: serializer.fromJson<int?>(json['goalId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'notes': serializer.toJson<String?>(notes),
      'dueDate': serializer.toJson<DateTime?>(dueDate),
      'priority': serializer.toJson<int>(priority),
      'category': serializer.toJson<String?>(category),
      'status': serializer.toJson<String>(status),
      'reminderAt': serializer.toJson<DateTime?>(reminderAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'goalId': serializer.toJson<int?>(goalId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Task copyWith({
    int? id,
    String? title,
    Value<String?> notes = const Value.absent(),
    Value<DateTime?> dueDate = const Value.absent(),
    int? priority,
    Value<String?> category = const Value.absent(),
    String? status,
    Value<DateTime?> reminderAt = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
    Value<int?> goalId = const Value.absent(),
    DateTime? createdAt,
  }) => Task(
    id: id ?? this.id,
    title: title ?? this.title,
    notes: notes.present ? notes.value : this.notes,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    priority: priority ?? this.priority,
    category: category.present ? category.value : this.category,
    status: status ?? this.status,
    reminderAt: reminderAt.present ? reminderAt.value : this.reminderAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    goalId: goalId.present ? goalId.value : this.goalId,
    createdAt: createdAt ?? this.createdAt,
  );
  Task copyWithCompanion(TasksCompanion data) {
    return Task(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      notes: data.notes.present ? data.notes.value : this.notes,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      priority: data.priority.present ? data.priority.value : this.priority,
      category: data.category.present ? data.category.value : this.category,
      status: data.status.present ? data.status.value : this.status,
      reminderAt: data.reminderAt.present
          ? data.reminderAt.value
          : this.reminderAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Task(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('dueDate: $dueDate, ')
          ..write('priority: $priority, ')
          ..write('category: $category, ')
          ..write('status: $status, ')
          ..write('reminderAt: $reminderAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('goalId: $goalId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    notes,
    dueDate,
    priority,
    category,
    status,
    reminderAt,
    completedAt,
    goalId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Task &&
          other.id == this.id &&
          other.title == this.title &&
          other.notes == this.notes &&
          other.dueDate == this.dueDate &&
          other.priority == this.priority &&
          other.category == this.category &&
          other.status == this.status &&
          other.reminderAt == this.reminderAt &&
          other.completedAt == this.completedAt &&
          other.goalId == this.goalId &&
          other.createdAt == this.createdAt);
}

class TasksCompanion extends UpdateCompanion<Task> {
  final Value<int> id;
  final Value<String> title;
  final Value<String?> notes;
  final Value<DateTime?> dueDate;
  final Value<int> priority;
  final Value<String?> category;
  final Value<String> status;
  final Value<DateTime?> reminderAt;
  final Value<DateTime?> completedAt;
  final Value<int?> goalId;
  final Value<DateTime> createdAt;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.notes = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.priority = const Value.absent(),
    this.category = const Value.absent(),
    this.status = const Value.absent(),
    this.reminderAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.goalId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TasksCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.notes = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.priority = const Value.absent(),
    this.category = const Value.absent(),
    this.status = const Value.absent(),
    this.reminderAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.goalId = const Value.absent(),
    required DateTime createdAt,
  }) : title = Value(title),
       createdAt = Value(createdAt);
  static Insertable<Task> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? notes,
    Expression<DateTime>? dueDate,
    Expression<int>? priority,
    Expression<String>? category,
    Expression<String>? status,
    Expression<DateTime>? reminderAt,
    Expression<DateTime>? completedAt,
    Expression<int>? goalId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (notes != null) 'notes': notes,
      if (dueDate != null) 'due_date': dueDate,
      if (priority != null) 'priority': priority,
      if (category != null) 'category': category,
      if (status != null) 'status': status,
      if (reminderAt != null) 'reminder_at': reminderAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (goalId != null) 'goal_id': goalId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TasksCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String?>? notes,
    Value<DateTime?>? dueDate,
    Value<int>? priority,
    Value<String?>? category,
    Value<String>? status,
    Value<DateTime?>? reminderAt,
    Value<DateTime?>? completedAt,
    Value<int?>? goalId,
    Value<DateTime>? createdAt,
  }) {
    return TasksCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      status: status ?? this.status,
      reminderAt: reminderAt ?? this.reminderAt,
      completedAt: completedAt ?? this.completedAt,
      goalId: goalId ?? this.goalId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (reminderAt.present) {
      map['reminder_at'] = Variable<DateTime>(reminderAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<int>(goalId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('dueDate: $dueDate, ')
          ..write('priority: $priority, ')
          ..write('category: $category, ')
          ..write('status: $status, ')
          ..write('reminderAt: $reminderAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('goalId: $goalId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $LifeScoreHistoryTable extends LifeScoreHistory
    with TableInfo<$LifeScoreHistoryTable, LifeScoreEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LifeScoreHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dayKeyMeta = const VerificationMeta('dayKey');
  @override
  late final GeneratedColumn<int> dayKey = GeneratedColumn<int>(
    'day_key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _financeMeta = const VerificationMeta(
    'finance',
  );
  @override
  late final GeneratedColumn<int> finance = GeneratedColumn<int>(
    'finance',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fitnessMeta = const VerificationMeta(
    'fitness',
  );
  @override
  late final GeneratedColumn<int> fitness = GeneratedColumn<int>(
    'fitness',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _habitsMeta = const VerificationMeta('habits');
  @override
  late final GeneratedColumn<int> habits = GeneratedColumn<int>(
    'habits',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goalsTasksMeta = const VerificationMeta(
    'goalsTasks',
  );
  @override
  late final GeneratedColumn<int> goalsTasks = GeneratedColumn<int>(
    'goals_tasks',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dayKey,
    total,
    finance,
    fitness,
    habits,
    goalsTasks,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'life_score_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<LifeScoreEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('day_key')) {
      context.handle(
        _dayKeyMeta,
        dayKey.isAcceptableOrUnknown(data['day_key']!, _dayKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dayKeyMeta);
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    if (data.containsKey('finance')) {
      context.handle(
        _financeMeta,
        finance.isAcceptableOrUnknown(data['finance']!, _financeMeta),
      );
    }
    if (data.containsKey('fitness')) {
      context.handle(
        _fitnessMeta,
        fitness.isAcceptableOrUnknown(data['fitness']!, _fitnessMeta),
      );
    }
    if (data.containsKey('habits')) {
      context.handle(
        _habitsMeta,
        habits.isAcceptableOrUnknown(data['habits']!, _habitsMeta),
      );
    }
    if (data.containsKey('goals_tasks')) {
      context.handle(
        _goalsTasksMeta,
        goalsTasks.isAcceptableOrUnknown(data['goals_tasks']!, _goalsTasksMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LifeScoreEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LifeScoreEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dayKey: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_key'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
      finance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}finance'],
      ),
      fitness: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fitness'],
      ),
      habits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}habits'],
      ),
      goalsTasks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goals_tasks'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LifeScoreHistoryTable createAlias(String alias) {
    return $LifeScoreHistoryTable(attachedDatabase, alias);
  }
}

class LifeScoreEntry extends DataClass implements Insertable<LifeScoreEntry> {
  final int id;

  /// yyyymmdd — одна запись в день.
  final int dayKey;
  final int total;
  final int? finance;
  final int? fitness;
  final int? habits;
  final int? goalsTasks;
  final DateTime updatedAt;
  const LifeScoreEntry({
    required this.id,
    required this.dayKey,
    required this.total,
    this.finance,
    this.fitness,
    this.habits,
    this.goalsTasks,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['day_key'] = Variable<int>(dayKey);
    map['total'] = Variable<int>(total);
    if (!nullToAbsent || finance != null) {
      map['finance'] = Variable<int>(finance);
    }
    if (!nullToAbsent || fitness != null) {
      map['fitness'] = Variable<int>(fitness);
    }
    if (!nullToAbsent || habits != null) {
      map['habits'] = Variable<int>(habits);
    }
    if (!nullToAbsent || goalsTasks != null) {
      map['goals_tasks'] = Variable<int>(goalsTasks);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LifeScoreHistoryCompanion toCompanion(bool nullToAbsent) {
    return LifeScoreHistoryCompanion(
      id: Value(id),
      dayKey: Value(dayKey),
      total: Value(total),
      finance: finance == null && nullToAbsent
          ? const Value.absent()
          : Value(finance),
      fitness: fitness == null && nullToAbsent
          ? const Value.absent()
          : Value(fitness),
      habits: habits == null && nullToAbsent
          ? const Value.absent()
          : Value(habits),
      goalsTasks: goalsTasks == null && nullToAbsent
          ? const Value.absent()
          : Value(goalsTasks),
      updatedAt: Value(updatedAt),
    );
  }

  factory LifeScoreEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LifeScoreEntry(
      id: serializer.fromJson<int>(json['id']),
      dayKey: serializer.fromJson<int>(json['dayKey']),
      total: serializer.fromJson<int>(json['total']),
      finance: serializer.fromJson<int?>(json['finance']),
      fitness: serializer.fromJson<int?>(json['fitness']),
      habits: serializer.fromJson<int?>(json['habits']),
      goalsTasks: serializer.fromJson<int?>(json['goalsTasks']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dayKey': serializer.toJson<int>(dayKey),
      'total': serializer.toJson<int>(total),
      'finance': serializer.toJson<int?>(finance),
      'fitness': serializer.toJson<int?>(fitness),
      'habits': serializer.toJson<int?>(habits),
      'goalsTasks': serializer.toJson<int?>(goalsTasks),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LifeScoreEntry copyWith({
    int? id,
    int? dayKey,
    int? total,
    Value<int?> finance = const Value.absent(),
    Value<int?> fitness = const Value.absent(),
    Value<int?> habits = const Value.absent(),
    Value<int?> goalsTasks = const Value.absent(),
    DateTime? updatedAt,
  }) => LifeScoreEntry(
    id: id ?? this.id,
    dayKey: dayKey ?? this.dayKey,
    total: total ?? this.total,
    finance: finance.present ? finance.value : this.finance,
    fitness: fitness.present ? fitness.value : this.fitness,
    habits: habits.present ? habits.value : this.habits,
    goalsTasks: goalsTasks.present ? goalsTasks.value : this.goalsTasks,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LifeScoreEntry copyWithCompanion(LifeScoreHistoryCompanion data) {
    return LifeScoreEntry(
      id: data.id.present ? data.id.value : this.id,
      dayKey: data.dayKey.present ? data.dayKey.value : this.dayKey,
      total: data.total.present ? data.total.value : this.total,
      finance: data.finance.present ? data.finance.value : this.finance,
      fitness: data.fitness.present ? data.fitness.value : this.fitness,
      habits: data.habits.present ? data.habits.value : this.habits,
      goalsTasks: data.goalsTasks.present
          ? data.goalsTasks.value
          : this.goalsTasks,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LifeScoreEntry(')
          ..write('id: $id, ')
          ..write('dayKey: $dayKey, ')
          ..write('total: $total, ')
          ..write('finance: $finance, ')
          ..write('fitness: $fitness, ')
          ..write('habits: $habits, ')
          ..write('goalsTasks: $goalsTasks, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dayKey,
    total,
    finance,
    fitness,
    habits,
    goalsTasks,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LifeScoreEntry &&
          other.id == this.id &&
          other.dayKey == this.dayKey &&
          other.total == this.total &&
          other.finance == this.finance &&
          other.fitness == this.fitness &&
          other.habits == this.habits &&
          other.goalsTasks == this.goalsTasks &&
          other.updatedAt == this.updatedAt);
}

class LifeScoreHistoryCompanion extends UpdateCompanion<LifeScoreEntry> {
  final Value<int> id;
  final Value<int> dayKey;
  final Value<int> total;
  final Value<int?> finance;
  final Value<int?> fitness;
  final Value<int?> habits;
  final Value<int?> goalsTasks;
  final Value<DateTime> updatedAt;
  const LifeScoreHistoryCompanion({
    this.id = const Value.absent(),
    this.dayKey = const Value.absent(),
    this.total = const Value.absent(),
    this.finance = const Value.absent(),
    this.fitness = const Value.absent(),
    this.habits = const Value.absent(),
    this.goalsTasks = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LifeScoreHistoryCompanion.insert({
    this.id = const Value.absent(),
    required int dayKey,
    required int total,
    this.finance = const Value.absent(),
    this.fitness = const Value.absent(),
    this.habits = const Value.absent(),
    this.goalsTasks = const Value.absent(),
    required DateTime updatedAt,
  }) : dayKey = Value(dayKey),
       total = Value(total),
       updatedAt = Value(updatedAt);
  static Insertable<LifeScoreEntry> custom({
    Expression<int>? id,
    Expression<int>? dayKey,
    Expression<int>? total,
    Expression<int>? finance,
    Expression<int>? fitness,
    Expression<int>? habits,
    Expression<int>? goalsTasks,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dayKey != null) 'day_key': dayKey,
      if (total != null) 'total': total,
      if (finance != null) 'finance': finance,
      if (fitness != null) 'fitness': fitness,
      if (habits != null) 'habits': habits,
      if (goalsTasks != null) 'goals_tasks': goalsTasks,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LifeScoreHistoryCompanion copyWith({
    Value<int>? id,
    Value<int>? dayKey,
    Value<int>? total,
    Value<int?>? finance,
    Value<int?>? fitness,
    Value<int?>? habits,
    Value<int?>? goalsTasks,
    Value<DateTime>? updatedAt,
  }) {
    return LifeScoreHistoryCompanion(
      id: id ?? this.id,
      dayKey: dayKey ?? this.dayKey,
      total: total ?? this.total,
      finance: finance ?? this.finance,
      fitness: fitness ?? this.fitness,
      habits: habits ?? this.habits,
      goalsTasks: goalsTasks ?? this.goalsTasks,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dayKey.present) {
      map['day_key'] = Variable<int>(dayKey.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (finance.present) {
      map['finance'] = Variable<int>(finance.value);
    }
    if (fitness.present) {
      map['fitness'] = Variable<int>(fitness.value);
    }
    if (habits.present) {
      map['habits'] = Variable<int>(habits.value);
    }
    if (goalsTasks.present) {
      map['goals_tasks'] = Variable<int>(goalsTasks.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LifeScoreHistoryCompanion(')
          ..write('id: $id, ')
          ..write('dayKey: $dayKey, ')
          ..write('total: $total, ')
          ..write('finance: $finance, ')
          ..write('fitness: $fitness, ')
          ..write('habits: $habits, ')
          ..write('goalsTasks: $goalsTasks, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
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
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  const AppSetting({required this.key, required this.value});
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

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSetting copyWith({String? key, String? value}) =>
      AppSetting(key: key ?? this.key, value: value ?? this.value);
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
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

class $LocalBlobsTable extends LocalBlobs
    with TableInfo<$LocalBlobsTable, LocalBlob> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalBlobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<Uint8List> data = GeneratedColumn<Uint8List>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name, kind, data, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_blobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalBlob> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  LocalBlob map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalBlob(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}data'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LocalBlobsTable createAlias(String alias) {
    return $LocalBlobsTable(attachedDatabase, alias);
  }
}

class LocalBlob extends DataClass implements Insertable<LocalBlob> {
  final String name;
  final String kind;
  final Uint8List data;
  final DateTime createdAt;
  const LocalBlob({
    required this.name,
    required this.kind,
    required this.data,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    map['data'] = Variable<Uint8List>(data);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LocalBlobsCompanion toCompanion(bool nullToAbsent) {
    return LocalBlobsCompanion(
      name: Value(name),
      kind: Value(kind),
      data: Value(data),
      createdAt: Value(createdAt),
    );
  }

  factory LocalBlob.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalBlob(
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      data: serializer.fromJson<Uint8List>(json['data']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'data': serializer.toJson<Uint8List>(data),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  LocalBlob copyWith({
    String? name,
    String? kind,
    Uint8List? data,
    DateTime? createdAt,
  }) => LocalBlob(
    name: name ?? this.name,
    kind: kind ?? this.kind,
    data: data ?? this.data,
    createdAt: createdAt ?? this.createdAt,
  );
  LocalBlob copyWithCompanion(LocalBlobsCompanion data) {
    return LocalBlob(
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      data: data.data.present ? data.data.value : this.data,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalBlob(')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('data: $data, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(name, kind, $driftBlobEquality.hash(data), createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalBlob &&
          other.name == this.name &&
          other.kind == this.kind &&
          $driftBlobEquality.equals(other.data, this.data) &&
          other.createdAt == this.createdAt);
}

class LocalBlobsCompanion extends UpdateCompanion<LocalBlob> {
  final Value<String> name;
  final Value<String> kind;
  final Value<Uint8List> data;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const LocalBlobsCompanion({
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.data = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalBlobsCompanion.insert({
    required String name,
    required String kind,
    required Uint8List data,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       kind = Value(kind),
       data = Value(data),
       createdAt = Value(createdAt);
  static Insertable<LocalBlob> custom({
    Expression<String>? name,
    Expression<String>? kind,
    Expression<Uint8List>? data,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (data != null) 'data': data,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalBlobsCompanion copyWith({
    Value<String>? name,
    Value<String>? kind,
    Value<Uint8List>? data,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return LocalBlobsCompanion(
      name: name ?? this.name,
      kind: kind ?? this.kind,
      data: data ?? this.data,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (data.present) {
      map['data'] = Variable<Uint8List>(data.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalBlobsCompanion(')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('data: $data, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $AccountTransfersTable accountTransfers = $AccountTransfersTable(
    this,
  );
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $BudgetsTable budgets = $BudgetsTable(this);
  late final $DepositsTable deposits = $DepositsTable(this);
  late final $DepositOperationsTable depositOperations =
      $DepositOperationsTable(this);
  late final $DepositInterestHistoryTable depositInterestHistory =
      $DepositInterestHistoryTable(this);
  late final $GovernmentBonusHistoryTable governmentBonusHistory =
      $GovernmentBonusHistoryTable(this);
  late final $InvestmentPositionsTable investmentPositions =
      $InvestmentPositionsTable(this);
  late final $InvestmentTransactionsTable investmentTransactions =
      $InvestmentTransactionsTable(this);
  late final $DividendsTable dividends = $DividendsTable(this);
  late final $LoansTable loans = $LoansTable(this);
  late final $LoanPaymentsTable loanPayments = $LoanPaymentsTable(this);
  late final $InstallmentsTable installments = $InstallmentsTable(this);
  late final $InstallmentPaymentsTable installmentPayments =
      $InstallmentPaymentsTable(this);
  late final $PersonalDebtsTable personalDebts = $PersonalDebtsTable(this);
  late final $PersonalDebtPaymentsTable personalDebtPayments =
      $PersonalDebtPaymentsTable(this);
  late final $NetWorthSnapshotsTable netWorthSnapshots =
      $NetWorthSnapshotsTable(this);
  late final $BodyMeasurementsTable bodyMeasurements = $BodyMeasurementsTable(
    this,
  );
  late final $ProgressPhotosTable progressPhotos = $ProgressPhotosTable(this);
  late final $ExerciseLibraryTable exerciseLibrary = $ExerciseLibraryTable(
    this,
  );
  late final $WorkoutSessionsTable workoutSessions = $WorkoutSessionsTable(
    this,
  );
  late final $WorkoutExercisesTable workoutExercises = $WorkoutExercisesTable(
    this,
  );
  late final $WorkoutSetsTable workoutSets = $WorkoutSetsTable(this);
  late final $ExerciseRecordsTable exerciseRecords = $ExerciseRecordsTable(
    this,
  );
  late final $HabitsTable habits = $HabitsTable(this);
  late final $HabitCompletionsTable habitCompletions = $HabitCompletionsTable(
    this,
  );
  late final $GoalsTable goals = $GoalsTable(this);
  late final $GoalProgressTable goalProgress = $GoalProgressTable(this);
  late final $GoalMilestonesTable goalMilestones = $GoalMilestonesTable(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $LifeScoreHistoryTable lifeScoreHistory = $LifeScoreHistoryTable(
    this,
  );
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $LocalBlobsTable localBlobs = $LocalBlobsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    accounts,
    accountTransfers,
    categories,
    transactions,
    budgets,
    deposits,
    depositOperations,
    depositInterestHistory,
    governmentBonusHistory,
    investmentPositions,
    investmentTransactions,
    dividends,
    loans,
    loanPayments,
    installments,
    installmentPayments,
    personalDebts,
    personalDebtPayments,
    netWorthSnapshots,
    bodyMeasurements,
    progressPhotos,
    exerciseLibrary,
    workoutSessions,
    workoutExercises,
    workoutSets,
    exerciseRecords,
    habits,
    habitCompletions,
    goals,
    goalProgress,
    goalMilestones,
    tasks,
    lifeScoreHistory,
    appSettings,
    localBlobs,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('account_transfers', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('account_transfers', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transactions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('budgets', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'deposits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('deposit_operations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('deposit_operations', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'deposits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('deposit_interest_history', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('deposit_interest_history', kind: UpdateKind.update),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'deposits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('government_bonus_history', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'investment_positions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('investment_transactions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('investment_transactions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'investment_positions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dividends', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dividends', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'loans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('loan_payments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('loan_payments', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'installments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('installment_payments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('installment_payments', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('personal_debts', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'personal_debts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('personal_debt_payments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('personal_debt_payments', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'body_measurements',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('progress_photos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('workout_exercises', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_exercises',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('workout_sets', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'exercise_library',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exercise_records', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('exercise_records', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'habits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('habit_completions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'goals',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('goal_progress', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'goals',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('goal_milestones', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'goals',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('tasks', kind: UpdateKind.update)],
    ),
  ]);
}
