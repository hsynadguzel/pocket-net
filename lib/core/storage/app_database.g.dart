// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SavedApiRequestsTable extends SavedApiRequests
    with TableInfo<$SavedApiRequestsTable, SavedApiRequest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedApiRequestsTable(this.attachedDatabase, [this._alias]);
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _collectionNameMeta = const VerificationMeta(
    'collectionName',
  );
  @override
  late final GeneratedColumn<String> collectionName = GeneratedColumn<String>(
    'collection_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Default'),
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _queryParamsJsonMeta = const VerificationMeta(
    'queryParamsJson',
  );
  @override
  late final GeneratedColumn<String> queryParamsJson = GeneratedColumn<String>(
    'query_params_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _headersJsonMeta = const VerificationMeta(
    'headersJson',
  );
  @override
  late final GeneratedColumn<String> headersJson = GeneratedColumn<String>(
    'headers_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _authTypeMeta = const VerificationMeta(
    'authType',
  );
  @override
  late final GeneratedColumn<String> authType = GeneratedColumn<String>(
    'auth_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _secretKeyRefMeta = const VerificationMeta(
    'secretKeyRef',
  );
  @override
  late final GeneratedColumn<String> secretKeyRef = GeneratedColumn<String>(
    'secret_key_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyTypeMeta = const VerificationMeta(
    'bodyType',
  );
  @override
  late final GeneratedColumn<String> bodyType = GeneratedColumn<String>(
    'body_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _bodyContentMeta = const VerificationMeta(
    'bodyContent',
  );
  @override
  late final GeneratedColumn<String> bodyContent = GeneratedColumn<String>(
    'body_content',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formFieldsJsonMeta = const VerificationMeta(
    'formFieldsJson',
  );
  @override
  late final GeneratedColumn<String> formFieldsJson = GeneratedColumn<String>(
    'form_fields_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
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
    name,
    collectionName,
    method,
    url,
    queryParamsJson,
    headersJson,
    authType,
    secretKeyRef,
    bodyType,
    bodyContent,
    formFieldsJson,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_api_requests';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedApiRequest> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('collection_name')) {
      context.handle(
        _collectionNameMeta,
        collectionName.isAcceptableOrUnknown(
          data['collection_name']!,
          _collectionNameMeta,
        ),
      );
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('query_params_json')) {
      context.handle(
        _queryParamsJsonMeta,
        queryParamsJson.isAcceptableOrUnknown(
          data['query_params_json']!,
          _queryParamsJsonMeta,
        ),
      );
    }
    if (data.containsKey('headers_json')) {
      context.handle(
        _headersJsonMeta,
        headersJson.isAcceptableOrUnknown(
          data['headers_json']!,
          _headersJsonMeta,
        ),
      );
    }
    if (data.containsKey('auth_type')) {
      context.handle(
        _authTypeMeta,
        authType.isAcceptableOrUnknown(data['auth_type']!, _authTypeMeta),
      );
    }
    if (data.containsKey('secret_key_ref')) {
      context.handle(
        _secretKeyRefMeta,
        secretKeyRef.isAcceptableOrUnknown(
          data['secret_key_ref']!,
          _secretKeyRefMeta,
        ),
      );
    }
    if (data.containsKey('body_type')) {
      context.handle(
        _bodyTypeMeta,
        bodyType.isAcceptableOrUnknown(data['body_type']!, _bodyTypeMeta),
      );
    }
    if (data.containsKey('body_content')) {
      context.handle(
        _bodyContentMeta,
        bodyContent.isAcceptableOrUnknown(
          data['body_content']!,
          _bodyContentMeta,
        ),
      );
    }
    if (data.containsKey('form_fields_json')) {
      context.handle(
        _formFieldsJsonMeta,
        formFieldsJson.isAcceptableOrUnknown(
          data['form_fields_json']!,
          _formFieldsJsonMeta,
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
  SavedApiRequest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedApiRequest(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      collectionName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collection_name'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      queryParamsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}query_params_json'],
      )!,
      headersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}headers_json'],
      )!,
      authType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auth_type'],
      )!,
      secretKeyRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}secret_key_ref'],
      ),
      bodyType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body_type'],
      )!,
      bodyContent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body_content'],
      ),
      formFieldsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_fields_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SavedApiRequestsTable createAlias(String alias) {
    return $SavedApiRequestsTable(attachedDatabase, alias);
  }
}

class SavedApiRequest extends DataClass implements Insertable<SavedApiRequest> {
  final String id;
  final String name;
  final String collectionName;
  final String method;
  final String url;
  final String queryParamsJson;
  final String headersJson;
  final String authType;
  final String? secretKeyRef;
  final String bodyType;
  final String? bodyContent;
  final String formFieldsJson;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SavedApiRequest({
    required this.id,
    required this.name,
    required this.collectionName,
    required this.method,
    required this.url,
    required this.queryParamsJson,
    required this.headersJson,
    required this.authType,
    this.secretKeyRef,
    required this.bodyType,
    this.bodyContent,
    required this.formFieldsJson,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['collection_name'] = Variable<String>(collectionName);
    map['method'] = Variable<String>(method);
    map['url'] = Variable<String>(url);
    map['query_params_json'] = Variable<String>(queryParamsJson);
    map['headers_json'] = Variable<String>(headersJson);
    map['auth_type'] = Variable<String>(authType);
    if (!nullToAbsent || secretKeyRef != null) {
      map['secret_key_ref'] = Variable<String>(secretKeyRef);
    }
    map['body_type'] = Variable<String>(bodyType);
    if (!nullToAbsent || bodyContent != null) {
      map['body_content'] = Variable<String>(bodyContent);
    }
    map['form_fields_json'] = Variable<String>(formFieldsJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SavedApiRequestsCompanion toCompanion(bool nullToAbsent) {
    return SavedApiRequestsCompanion(
      id: Value(id),
      name: Value(name),
      collectionName: Value(collectionName),
      method: Value(method),
      url: Value(url),
      queryParamsJson: Value(queryParamsJson),
      headersJson: Value(headersJson),
      authType: Value(authType),
      secretKeyRef: secretKeyRef == null && nullToAbsent
          ? const Value.absent()
          : Value(secretKeyRef),
      bodyType: Value(bodyType),
      bodyContent: bodyContent == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyContent),
      formFieldsJson: Value(formFieldsJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SavedApiRequest.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedApiRequest(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      collectionName: serializer.fromJson<String>(json['collectionName']),
      method: serializer.fromJson<String>(json['method']),
      url: serializer.fromJson<String>(json['url']),
      queryParamsJson: serializer.fromJson<String>(json['queryParamsJson']),
      headersJson: serializer.fromJson<String>(json['headersJson']),
      authType: serializer.fromJson<String>(json['authType']),
      secretKeyRef: serializer.fromJson<String?>(json['secretKeyRef']),
      bodyType: serializer.fromJson<String>(json['bodyType']),
      bodyContent: serializer.fromJson<String?>(json['bodyContent']),
      formFieldsJson: serializer.fromJson<String>(json['formFieldsJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'collectionName': serializer.toJson<String>(collectionName),
      'method': serializer.toJson<String>(method),
      'url': serializer.toJson<String>(url),
      'queryParamsJson': serializer.toJson<String>(queryParamsJson),
      'headersJson': serializer.toJson<String>(headersJson),
      'authType': serializer.toJson<String>(authType),
      'secretKeyRef': serializer.toJson<String?>(secretKeyRef),
      'bodyType': serializer.toJson<String>(bodyType),
      'bodyContent': serializer.toJson<String?>(bodyContent),
      'formFieldsJson': serializer.toJson<String>(formFieldsJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SavedApiRequest copyWith({
    String? id,
    String? name,
    String? collectionName,
    String? method,
    String? url,
    String? queryParamsJson,
    String? headersJson,
    String? authType,
    Value<String?> secretKeyRef = const Value.absent(),
    String? bodyType,
    Value<String?> bodyContent = const Value.absent(),
    String? formFieldsJson,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => SavedApiRequest(
    id: id ?? this.id,
    name: name ?? this.name,
    collectionName: collectionName ?? this.collectionName,
    method: method ?? this.method,
    url: url ?? this.url,
    queryParamsJson: queryParamsJson ?? this.queryParamsJson,
    headersJson: headersJson ?? this.headersJson,
    authType: authType ?? this.authType,
    secretKeyRef: secretKeyRef.present ? secretKeyRef.value : this.secretKeyRef,
    bodyType: bodyType ?? this.bodyType,
    bodyContent: bodyContent.present ? bodyContent.value : this.bodyContent,
    formFieldsJson: formFieldsJson ?? this.formFieldsJson,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SavedApiRequest copyWithCompanion(SavedApiRequestsCompanion data) {
    return SavedApiRequest(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      collectionName: data.collectionName.present
          ? data.collectionName.value
          : this.collectionName,
      method: data.method.present ? data.method.value : this.method,
      url: data.url.present ? data.url.value : this.url,
      queryParamsJson: data.queryParamsJson.present
          ? data.queryParamsJson.value
          : this.queryParamsJson,
      headersJson: data.headersJson.present
          ? data.headersJson.value
          : this.headersJson,
      authType: data.authType.present ? data.authType.value : this.authType,
      secretKeyRef: data.secretKeyRef.present
          ? data.secretKeyRef.value
          : this.secretKeyRef,
      bodyType: data.bodyType.present ? data.bodyType.value : this.bodyType,
      bodyContent: data.bodyContent.present
          ? data.bodyContent.value
          : this.bodyContent,
      formFieldsJson: data.formFieldsJson.present
          ? data.formFieldsJson.value
          : this.formFieldsJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedApiRequest(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('collectionName: $collectionName, ')
          ..write('method: $method, ')
          ..write('url: $url, ')
          ..write('queryParamsJson: $queryParamsJson, ')
          ..write('headersJson: $headersJson, ')
          ..write('authType: $authType, ')
          ..write('secretKeyRef: $secretKeyRef, ')
          ..write('bodyType: $bodyType, ')
          ..write('bodyContent: $bodyContent, ')
          ..write('formFieldsJson: $formFieldsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    collectionName,
    method,
    url,
    queryParamsJson,
    headersJson,
    authType,
    secretKeyRef,
    bodyType,
    bodyContent,
    formFieldsJson,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedApiRequest &&
          other.id == this.id &&
          other.name == this.name &&
          other.collectionName == this.collectionName &&
          other.method == this.method &&
          other.url == this.url &&
          other.queryParamsJson == this.queryParamsJson &&
          other.headersJson == this.headersJson &&
          other.authType == this.authType &&
          other.secretKeyRef == this.secretKeyRef &&
          other.bodyType == this.bodyType &&
          other.bodyContent == this.bodyContent &&
          other.formFieldsJson == this.formFieldsJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SavedApiRequestsCompanion extends UpdateCompanion<SavedApiRequest> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> collectionName;
  final Value<String> method;
  final Value<String> url;
  final Value<String> queryParamsJson;
  final Value<String> headersJson;
  final Value<String> authType;
  final Value<String?> secretKeyRef;
  final Value<String> bodyType;
  final Value<String?> bodyContent;
  final Value<String> formFieldsJson;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SavedApiRequestsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.collectionName = const Value.absent(),
    this.method = const Value.absent(),
    this.url = const Value.absent(),
    this.queryParamsJson = const Value.absent(),
    this.headersJson = const Value.absent(),
    this.authType = const Value.absent(),
    this.secretKeyRef = const Value.absent(),
    this.bodyType = const Value.absent(),
    this.bodyContent = const Value.absent(),
    this.formFieldsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedApiRequestsCompanion.insert({
    required String id,
    required String name,
    this.collectionName = const Value.absent(),
    required String method,
    required String url,
    this.queryParamsJson = const Value.absent(),
    this.headersJson = const Value.absent(),
    this.authType = const Value.absent(),
    this.secretKeyRef = const Value.absent(),
    this.bodyType = const Value.absent(),
    this.bodyContent = const Value.absent(),
    this.formFieldsJson = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       method = Value(method),
       url = Value(url),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<SavedApiRequest> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? collectionName,
    Expression<String>? method,
    Expression<String>? url,
    Expression<String>? queryParamsJson,
    Expression<String>? headersJson,
    Expression<String>? authType,
    Expression<String>? secretKeyRef,
    Expression<String>? bodyType,
    Expression<String>? bodyContent,
    Expression<String>? formFieldsJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (collectionName != null) 'collection_name': collectionName,
      if (method != null) 'method': method,
      if (url != null) 'url': url,
      if (queryParamsJson != null) 'query_params_json': queryParamsJson,
      if (headersJson != null) 'headers_json': headersJson,
      if (authType != null) 'auth_type': authType,
      if (secretKeyRef != null) 'secret_key_ref': secretKeyRef,
      if (bodyType != null) 'body_type': bodyType,
      if (bodyContent != null) 'body_content': bodyContent,
      if (formFieldsJson != null) 'form_fields_json': formFieldsJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedApiRequestsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? collectionName,
    Value<String>? method,
    Value<String>? url,
    Value<String>? queryParamsJson,
    Value<String>? headersJson,
    Value<String>? authType,
    Value<String?>? secretKeyRef,
    Value<String>? bodyType,
    Value<String?>? bodyContent,
    Value<String>? formFieldsJson,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SavedApiRequestsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      collectionName: collectionName ?? this.collectionName,
      method: method ?? this.method,
      url: url ?? this.url,
      queryParamsJson: queryParamsJson ?? this.queryParamsJson,
      headersJson: headersJson ?? this.headersJson,
      authType: authType ?? this.authType,
      secretKeyRef: secretKeyRef ?? this.secretKeyRef,
      bodyType: bodyType ?? this.bodyType,
      bodyContent: bodyContent ?? this.bodyContent,
      formFieldsJson: formFieldsJson ?? this.formFieldsJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (collectionName.present) {
      map['collection_name'] = Variable<String>(collectionName.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (queryParamsJson.present) {
      map['query_params_json'] = Variable<String>(queryParamsJson.value);
    }
    if (headersJson.present) {
      map['headers_json'] = Variable<String>(headersJson.value);
    }
    if (authType.present) {
      map['auth_type'] = Variable<String>(authType.value);
    }
    if (secretKeyRef.present) {
      map['secret_key_ref'] = Variable<String>(secretKeyRef.value);
    }
    if (bodyType.present) {
      map['body_type'] = Variable<String>(bodyType.value);
    }
    if (bodyContent.present) {
      map['body_content'] = Variable<String>(bodyContent.value);
    }
    if (formFieldsJson.present) {
      map['form_fields_json'] = Variable<String>(formFieldsJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedApiRequestsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('collectionName: $collectionName, ')
          ..write('method: $method, ')
          ..write('url: $url, ')
          ..write('queryParamsJson: $queryParamsJson, ')
          ..write('headersJson: $headersJson, ')
          ..write('authType: $authType, ')
          ..write('secretKeyRef: $secretKeyRef, ')
          ..write('bodyType: $bodyType, ')
          ..write('bodyContent: $bodyContent, ')
          ..write('formFieldsJson: $formFieldsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DiagnosticHistoryEntriesTable extends DiagnosticHistoryEntries
    with TableInfo<$DiagnosticHistoryEntriesTable, DiagnosticHistoryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DiagnosticHistoryEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moduleMeta = const VerificationMeta('module');
  @override
  late final GeneratedColumn<String> module = GeneratedColumn<String>(
    'module',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  List<GeneratedColumn> get $columns => [
    id,
    module,
    target,
    summary,
    payloadJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'diagnostic_history_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<DiagnosticHistoryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('module')) {
      context.handle(
        _moduleMeta,
        module.isAcceptableOrUnknown(data['module']!, _moduleMeta),
      );
    } else if (isInserting) {
      context.missing(_moduleMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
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
  DiagnosticHistoryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DiagnosticHistoryEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      module: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DiagnosticHistoryEntriesTable createAlias(String alias) {
    return $DiagnosticHistoryEntriesTable(attachedDatabase, alias);
  }
}

class DiagnosticHistoryEntry extends DataClass
    implements Insertable<DiagnosticHistoryEntry> {
  final String id;
  final String module;
  final String target;
  final String summary;
  final String payloadJson;
  final DateTime createdAt;
  const DiagnosticHistoryEntry({
    required this.id,
    required this.module,
    required this.target,
    required this.summary,
    required this.payloadJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['module'] = Variable<String>(module);
    map['target'] = Variable<String>(target);
    map['summary'] = Variable<String>(summary);
    map['payload_json'] = Variable<String>(payloadJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DiagnosticHistoryEntriesCompanion toCompanion(bool nullToAbsent) {
    return DiagnosticHistoryEntriesCompanion(
      id: Value(id),
      module: Value(module),
      target: Value(target),
      summary: Value(summary),
      payloadJson: Value(payloadJson),
      createdAt: Value(createdAt),
    );
  }

  factory DiagnosticHistoryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DiagnosticHistoryEntry(
      id: serializer.fromJson<String>(json['id']),
      module: serializer.fromJson<String>(json['module']),
      target: serializer.fromJson<String>(json['target']),
      summary: serializer.fromJson<String>(json['summary']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'module': serializer.toJson<String>(module),
      'target': serializer.toJson<String>(target),
      'summary': serializer.toJson<String>(summary),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DiagnosticHistoryEntry copyWith({
    String? id,
    String? module,
    String? target,
    String? summary,
    String? payloadJson,
    DateTime? createdAt,
  }) => DiagnosticHistoryEntry(
    id: id ?? this.id,
    module: module ?? this.module,
    target: target ?? this.target,
    summary: summary ?? this.summary,
    payloadJson: payloadJson ?? this.payloadJson,
    createdAt: createdAt ?? this.createdAt,
  );
  DiagnosticHistoryEntry copyWithCompanion(
    DiagnosticHistoryEntriesCompanion data,
  ) {
    return DiagnosticHistoryEntry(
      id: data.id.present ? data.id.value : this.id,
      module: data.module.present ? data.module.value : this.module,
      target: data.target.present ? data.target.value : this.target,
      summary: data.summary.present ? data.summary.value : this.summary,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DiagnosticHistoryEntry(')
          ..write('id: $id, ')
          ..write('module: $module, ')
          ..write('target: $target, ')
          ..write('summary: $summary, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, module, target, summary, payloadJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DiagnosticHistoryEntry &&
          other.id == this.id &&
          other.module == this.module &&
          other.target == this.target &&
          other.summary == this.summary &&
          other.payloadJson == this.payloadJson &&
          other.createdAt == this.createdAt);
}

class DiagnosticHistoryEntriesCompanion
    extends UpdateCompanion<DiagnosticHistoryEntry> {
  final Value<String> id;
  final Value<String> module;
  final Value<String> target;
  final Value<String> summary;
  final Value<String> payloadJson;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const DiagnosticHistoryEntriesCompanion({
    this.id = const Value.absent(),
    this.module = const Value.absent(),
    this.target = const Value.absent(),
    this.summary = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DiagnosticHistoryEntriesCompanion.insert({
    required String id,
    required String module,
    required String target,
    required String summary,
    required String payloadJson,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       module = Value(module),
       target = Value(target),
       summary = Value(summary),
       payloadJson = Value(payloadJson),
       createdAt = Value(createdAt);
  static Insertable<DiagnosticHistoryEntry> custom({
    Expression<String>? id,
    Expression<String>? module,
    Expression<String>? target,
    Expression<String>? summary,
    Expression<String>? payloadJson,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (module != null) 'module': module,
      if (target != null) 'target': target,
      if (summary != null) 'summary': summary,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DiagnosticHistoryEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? module,
    Value<String>? target,
    Value<String>? summary,
    Value<String>? payloadJson,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return DiagnosticHistoryEntriesCompanion(
      id: id ?? this.id,
      module: module ?? this.module,
      target: target ?? this.target,
      summary: summary ?? this.summary,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (module.present) {
      map['module'] = Variable<String>(module.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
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
    return (StringBuffer('DiagnosticHistoryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('module: $module, ')
          ..write('target: $target, ')
          ..write('summary: $summary, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SavedApiRequestsTable savedApiRequests = $SavedApiRequestsTable(
    this,
  );
  late final $DiagnosticHistoryEntriesTable diagnosticHistoryEntries =
      $DiagnosticHistoryEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    savedApiRequests,
    diagnosticHistoryEntries,
  ];
}

typedef $$SavedApiRequestsTableCreateCompanionBuilder =
    SavedApiRequestsCompanion Function({
      required String id,
      required String name,
      Value<String> collectionName,
      required String method,
      required String url,
      Value<String> queryParamsJson,
      Value<String> headersJson,
      Value<String> authType,
      Value<String?> secretKeyRef,
      Value<String> bodyType,
      Value<String?> bodyContent,
      Value<String> formFieldsJson,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$SavedApiRequestsTableUpdateCompanionBuilder =
    SavedApiRequestsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> collectionName,
      Value<String> method,
      Value<String> url,
      Value<String> queryParamsJson,
      Value<String> headersJson,
      Value<String> authType,
      Value<String?> secretKeyRef,
      Value<String> bodyType,
      Value<String?> bodyContent,
      Value<String> formFieldsJson,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$SavedApiRequestsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedApiRequestsTable> {
  $$SavedApiRequestsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get collectionName => $composableBuilder(
    column: $table.collectionName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get queryParamsJson => $composableBuilder(
    column: $table.queryParamsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get headersJson => $composableBuilder(
    column: $table.headersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authType => $composableBuilder(
    column: $table.authType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get secretKeyRef => $composableBuilder(
    column: $table.secretKeyRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bodyType => $composableBuilder(
    column: $table.bodyType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bodyContent => $composableBuilder(
    column: $table.bodyContent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formFieldsJson => $composableBuilder(
    column: $table.formFieldsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedApiRequestsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedApiRequestsTable> {
  $$SavedApiRequestsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get collectionName => $composableBuilder(
    column: $table.collectionName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get queryParamsJson => $composableBuilder(
    column: $table.queryParamsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headersJson => $composableBuilder(
    column: $table.headersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authType => $composableBuilder(
    column: $table.authType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secretKeyRef => $composableBuilder(
    column: $table.secretKeyRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bodyType => $composableBuilder(
    column: $table.bodyType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bodyContent => $composableBuilder(
    column: $table.bodyContent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formFieldsJson => $composableBuilder(
    column: $table.formFieldsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedApiRequestsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedApiRequestsTable> {
  $$SavedApiRequestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get collectionName => $composableBuilder(
    column: $table.collectionName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get queryParamsJson => $composableBuilder(
    column: $table.queryParamsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get headersJson => $composableBuilder(
    column: $table.headersJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authType =>
      $composableBuilder(column: $table.authType, builder: (column) => column);

  GeneratedColumn<String> get secretKeyRef => $composableBuilder(
    column: $table.secretKeyRef,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bodyType =>
      $composableBuilder(column: $table.bodyType, builder: (column) => column);

  GeneratedColumn<String> get bodyContent => $composableBuilder(
    column: $table.bodyContent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get formFieldsJson => $composableBuilder(
    column: $table.formFieldsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SavedApiRequestsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedApiRequestsTable,
          SavedApiRequest,
          $$SavedApiRequestsTableFilterComposer,
          $$SavedApiRequestsTableOrderingComposer,
          $$SavedApiRequestsTableAnnotationComposer,
          $$SavedApiRequestsTableCreateCompanionBuilder,
          $$SavedApiRequestsTableUpdateCompanionBuilder,
          (
            SavedApiRequest,
            BaseReferences<
              _$AppDatabase,
              $SavedApiRequestsTable,
              SavedApiRequest
            >,
          ),
          SavedApiRequest,
          PrefetchHooks Function()
        > {
  $$SavedApiRequestsTableTableManager(
    _$AppDatabase db,
    $SavedApiRequestsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedApiRequestsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedApiRequestsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedApiRequestsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> collectionName = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String> queryParamsJson = const Value.absent(),
                Value<String> headersJson = const Value.absent(),
                Value<String> authType = const Value.absent(),
                Value<String?> secretKeyRef = const Value.absent(),
                Value<String> bodyType = const Value.absent(),
                Value<String?> bodyContent = const Value.absent(),
                Value<String> formFieldsJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedApiRequestsCompanion(
                id: id,
                name: name,
                collectionName: collectionName,
                method: method,
                url: url,
                queryParamsJson: queryParamsJson,
                headersJson: headersJson,
                authType: authType,
                secretKeyRef: secretKeyRef,
                bodyType: bodyType,
                bodyContent: bodyContent,
                formFieldsJson: formFieldsJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> collectionName = const Value.absent(),
                required String method,
                required String url,
                Value<String> queryParamsJson = const Value.absent(),
                Value<String> headersJson = const Value.absent(),
                Value<String> authType = const Value.absent(),
                Value<String?> secretKeyRef = const Value.absent(),
                Value<String> bodyType = const Value.absent(),
                Value<String?> bodyContent = const Value.absent(),
                Value<String> formFieldsJson = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SavedApiRequestsCompanion.insert(
                id: id,
                name: name,
                collectionName: collectionName,
                method: method,
                url: url,
                queryParamsJson: queryParamsJson,
                headersJson: headersJson,
                authType: authType,
                secretKeyRef: secretKeyRef,
                bodyType: bodyType,
                bodyContent: bodyContent,
                formFieldsJson: formFieldsJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedApiRequestsTable, SavedApiRequest>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SavedApiRequestsTable,
                    SavedApiRequest
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedApiRequestsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedApiRequestsTable,
      SavedApiRequest,
      $$SavedApiRequestsTableFilterComposer,
      $$SavedApiRequestsTableOrderingComposer,
      $$SavedApiRequestsTableAnnotationComposer,
      $$SavedApiRequestsTableCreateCompanionBuilder,
      $$SavedApiRequestsTableUpdateCompanionBuilder,
      (
        SavedApiRequest,
        BaseReferences<_$AppDatabase, $SavedApiRequestsTable, SavedApiRequest>,
      ),
      SavedApiRequest,
      PrefetchHooks Function()
    >;
typedef $$DiagnosticHistoryEntriesTableCreateCompanionBuilder =
    DiagnosticHistoryEntriesCompanion Function({
      required String id,
      required String module,
      required String target,
      required String summary,
      required String payloadJson,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$DiagnosticHistoryEntriesTableUpdateCompanionBuilder =
    DiagnosticHistoryEntriesCompanion Function({
      Value<String> id,
      Value<String> module,
      Value<String> target,
      Value<String> summary,
      Value<String> payloadJson,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$DiagnosticHistoryEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $DiagnosticHistoryEntriesTable> {
  $$DiagnosticHistoryEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get module => $composableBuilder(
    column: $table.module,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DiagnosticHistoryEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $DiagnosticHistoryEntriesTable> {
  $$DiagnosticHistoryEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get module => $composableBuilder(
    column: $table.module,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DiagnosticHistoryEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DiagnosticHistoryEntriesTable> {
  $$DiagnosticHistoryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => column);

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$DiagnosticHistoryEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DiagnosticHistoryEntriesTable,
          DiagnosticHistoryEntry,
          $$DiagnosticHistoryEntriesTableFilterComposer,
          $$DiagnosticHistoryEntriesTableOrderingComposer,
          $$DiagnosticHistoryEntriesTableAnnotationComposer,
          $$DiagnosticHistoryEntriesTableCreateCompanionBuilder,
          $$DiagnosticHistoryEntriesTableUpdateCompanionBuilder,
          (
            DiagnosticHistoryEntry,
            BaseReferences<
              _$AppDatabase,
              $DiagnosticHistoryEntriesTable,
              DiagnosticHistoryEntry
            >,
          ),
          DiagnosticHistoryEntry,
          PrefetchHooks Function()
        > {
  $$DiagnosticHistoryEntriesTableTableManager(
    _$AppDatabase db,
    $DiagnosticHistoryEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DiagnosticHistoryEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DiagnosticHistoryEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DiagnosticHistoryEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> module = const Value.absent(),
                Value<String> target = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DiagnosticHistoryEntriesCompanion(
                id: id,
                module: module,
                target: target,
                summary: summary,
                payloadJson: payloadJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String module,
                required String target,
                required String summary,
                required String payloadJson,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => DiagnosticHistoryEntriesCompanion.insert(
                id: id,
                module: module,
                target: target,
                summary: summary,
                payloadJson: payloadJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $DiagnosticHistoryEntriesTable,
                    DiagnosticHistoryEntry
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DiagnosticHistoryEntriesTable,
                    DiagnosticHistoryEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DiagnosticHistoryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DiagnosticHistoryEntriesTable,
      DiagnosticHistoryEntry,
      $$DiagnosticHistoryEntriesTableFilterComposer,
      $$DiagnosticHistoryEntriesTableOrderingComposer,
      $$DiagnosticHistoryEntriesTableAnnotationComposer,
      $$DiagnosticHistoryEntriesTableCreateCompanionBuilder,
      $$DiagnosticHistoryEntriesTableUpdateCompanionBuilder,
      (
        DiagnosticHistoryEntry,
        BaseReferences<
          _$AppDatabase,
          $DiagnosticHistoryEntriesTable,
          DiagnosticHistoryEntry
        >,
      ),
      DiagnosticHistoryEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SavedApiRequestsTableTableManager get savedApiRequests =>
      $$SavedApiRequestsTableTableManager(_db, _db.savedApiRequests);
  $$DiagnosticHistoryEntriesTableTableManager get diagnosticHistoryEntries =>
      $$DiagnosticHistoryEntriesTableTableManager(
        _db,
        _db.diagnosticHistoryEntries,
      );
}
