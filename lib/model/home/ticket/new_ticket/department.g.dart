// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'department.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetDepartmentsCollection on Isar {
  IsarCollection<Departments> get departments => this.collection();
}

const DepartmentsSchema = CollectionSchema(
  name: r'Departments',
  id: -2897077790035803798,
  properties: {
    r'countAgent': PropertySchema(
      id: 0,
      name: r'countAgent',
      type: IsarType.long,
    ),
    r'teamName': PropertySchema(
      id: 1,
      name: r'teamName',
      type: IsarType.string,
    )
  },
  estimateSize: _departmentsEstimateSize,
  serialize: _departmentsSerialize,
  deserialize: _departmentsDeserialize,
  deserializeProp: _departmentsDeserializeProp,
  idName: r'teamId',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _departmentsGetId,
  getLinks: _departmentsGetLinks,
  attach: _departmentsAttach,
  version: '3.1.0+1',
);

int _departmentsEstimateSize(
  Departments object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.teamName.length * 3;
  return bytesCount;
}

void _departmentsSerialize(
  Departments object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.countAgent);
  writer.writeString(offsets[1], object.teamName);
}

Departments _departmentsDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Departments(
    countAgent: reader.readLongOrNull(offsets[0]) ?? 0,
    teamId: id,
    teamName: reader.readStringOrNull(offsets[1]) ?? '',
  );
  return object;
}

P _departmentsDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 1:
      return (reader.readStringOrNull(offset) ?? '') as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _departmentsGetId(Departments object) {
  return object.teamId;
}

List<IsarLinkBase<dynamic>> _departmentsGetLinks(Departments object) {
  return [];
}

void _departmentsAttach(
    IsarCollection<dynamic> col, Id id, Departments object) {
  object.teamId = id;
}

extension DepartmentsQueryWhereSort
    on QueryBuilder<Departments, Departments, QWhere> {
  QueryBuilder<Departments, Departments, QAfterWhere> anyTeamId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension DepartmentsQueryWhere
    on QueryBuilder<Departments, Departments, QWhereClause> {
  QueryBuilder<Departments, Departments, QAfterWhereClause> teamIdEqualTo(
      Id teamId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: teamId,
        upper: teamId,
      ));
    });
  }

  QueryBuilder<Departments, Departments, QAfterWhereClause> teamIdNotEqualTo(
      Id teamId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: teamId, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: teamId, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: teamId, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: teamId, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<Departments, Departments, QAfterWhereClause> teamIdGreaterThan(
      Id teamId,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: teamId, includeLower: include),
      );
    });
  }

  QueryBuilder<Departments, Departments, QAfterWhereClause> teamIdLessThan(
      Id teamId,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: teamId, includeUpper: include),
      );
    });
  }

  QueryBuilder<Departments, Departments, QAfterWhereClause> teamIdBetween(
    Id lowerTeamId,
    Id upperTeamId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerTeamId,
        includeLower: includeLower,
        upper: upperTeamId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension DepartmentsQueryFilter
    on QueryBuilder<Departments, Departments, QFilterCondition> {
  QueryBuilder<Departments, Departments, QAfterFilterCondition>
      countAgentEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'countAgent',
        value: value,
      ));
    });
  }

  QueryBuilder<Departments, Departments, QAfterFilterCondition>
      countAgentGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'countAgent',
        value: value,
      ));
    });
  }

  QueryBuilder<Departments, Departments, QAfterFilterCondition>
      countAgentLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'countAgent',
        value: value,
      ));
    });
  }

  QueryBuilder<Departments, Departments, QAfterFilterCondition>
      countAgentBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'countAgent',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Departments, Departments, QAfterFilterCondition> teamIdEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'teamId',
        value: value,
      ));
    });
  }

  QueryBuilder<Departments, Departments, QAfterFilterCondition>
      teamIdGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'teamId',
        value: value,
      ));
    });
  }

  QueryBuilder<Departments, Departments, QAfterFilterCondition> teamIdLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'teamId',
        value: value,
      ));
    });
  }

  QueryBuilder<Departments, Departments, QAfterFilterCondition> teamIdBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'teamId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Departments, Departments, QAfterFilterCondition> teamNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'teamName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Departments, Departments, QAfterFilterCondition>
      teamNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'teamName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Departments, Departments, QAfterFilterCondition>
      teamNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'teamName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Departments, Departments, QAfterFilterCondition> teamNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'teamName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Departments, Departments, QAfterFilterCondition>
      teamNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'teamName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Departments, Departments, QAfterFilterCondition>
      teamNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'teamName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Departments, Departments, QAfterFilterCondition>
      teamNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'teamName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Departments, Departments, QAfterFilterCondition> teamNameMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'teamName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Departments, Departments, QAfterFilterCondition>
      teamNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'teamName',
        value: '',
      ));
    });
  }

  QueryBuilder<Departments, Departments, QAfterFilterCondition>
      teamNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'teamName',
        value: '',
      ));
    });
  }
}

extension DepartmentsQueryObject
    on QueryBuilder<Departments, Departments, QFilterCondition> {}

extension DepartmentsQueryLinks
    on QueryBuilder<Departments, Departments, QFilterCondition> {}

extension DepartmentsQuerySortBy
    on QueryBuilder<Departments, Departments, QSortBy> {
  QueryBuilder<Departments, Departments, QAfterSortBy> sortByCountAgent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'countAgent', Sort.asc);
    });
  }

  QueryBuilder<Departments, Departments, QAfterSortBy> sortByCountAgentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'countAgent', Sort.desc);
    });
  }

  QueryBuilder<Departments, Departments, QAfterSortBy> sortByTeamName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'teamName', Sort.asc);
    });
  }

  QueryBuilder<Departments, Departments, QAfterSortBy> sortByTeamNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'teamName', Sort.desc);
    });
  }
}

extension DepartmentsQuerySortThenBy
    on QueryBuilder<Departments, Departments, QSortThenBy> {
  QueryBuilder<Departments, Departments, QAfterSortBy> thenByCountAgent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'countAgent', Sort.asc);
    });
  }

  QueryBuilder<Departments, Departments, QAfterSortBy> thenByCountAgentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'countAgent', Sort.desc);
    });
  }

  QueryBuilder<Departments, Departments, QAfterSortBy> thenByTeamId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'teamId', Sort.asc);
    });
  }

  QueryBuilder<Departments, Departments, QAfterSortBy> thenByTeamIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'teamId', Sort.desc);
    });
  }

  QueryBuilder<Departments, Departments, QAfterSortBy> thenByTeamName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'teamName', Sort.asc);
    });
  }

  QueryBuilder<Departments, Departments, QAfterSortBy> thenByTeamNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'teamName', Sort.desc);
    });
  }
}

extension DepartmentsQueryWhereDistinct
    on QueryBuilder<Departments, Departments, QDistinct> {
  QueryBuilder<Departments, Departments, QDistinct> distinctByCountAgent() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'countAgent');
    });
  }

  QueryBuilder<Departments, Departments, QDistinct> distinctByTeamName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'teamName', caseSensitive: caseSensitive);
    });
  }
}

extension DepartmentsQueryProperty
    on QueryBuilder<Departments, Departments, QQueryProperty> {
  QueryBuilder<Departments, int, QQueryOperations> teamIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'teamId');
    });
  }

  QueryBuilder<Departments, int, QQueryOperations> countAgentProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'countAgent');
    });
  }

  QueryBuilder<Departments, String, QQueryOperations> teamNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'teamName');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetAssignAgentsCollection on Isar {
  IsarCollection<AssignAgents> get assignAgents => this.collection();
}

const AssignAgentsSchema = CollectionSchema(
  name: r'AssignAgents',
  id: -912429225883706093,
  properties: {
    r'createBy': PropertySchema(
      id: 0,
      name: r'createBy',
      type: IsarType.long,
    ),
    r'dateCreate': PropertySchema(
      id: 1,
      name: r'dateCreate',
      type: IsarType.long,
    ),
    r'email': PropertySchema(
      id: 2,
      name: r'email',
      type: IsarType.string,
    ),
    r'id': PropertySchema(
      id: 3,
      name: r'id',
      type: IsarType.long,
    ),
    r'name': PropertySchema(
      id: 4,
      name: r'name',
      type: IsarType.string,
    ),
    r'phone': PropertySchema(
      id: 5,
      name: r'phone',
      type: IsarType.string,
    ),
    r'teamId': PropertySchema(
      id: 6,
      name: r'teamId',
      type: IsarType.long,
    )
  },
  estimateSize: _assignAgentsEstimateSize,
  serialize: _assignAgentsSerialize,
  deserialize: _assignAgentsDeserialize,
  deserializeProp: _assignAgentsDeserializeProp,
  idName: r'idAgent',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _assignAgentsGetId,
  getLinks: _assignAgentsGetLinks,
  attach: _assignAgentsAttach,
  version: '3.1.0+1',
);

int _assignAgentsEstimateSize(
  AssignAgents object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.email.length * 3;
  bytesCount += 3 + object.name.length * 3;
  bytesCount += 3 + object.phone.length * 3;
  return bytesCount;
}

void _assignAgentsSerialize(
  AssignAgents object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.createBy);
  writer.writeLong(offsets[1], object.dateCreate);
  writer.writeString(offsets[2], object.email);
  writer.writeLong(offsets[3], object.id);
  writer.writeString(offsets[4], object.name);
  writer.writeString(offsets[5], object.phone);
  writer.writeLong(offsets[6], object.teamId);
}

AssignAgents _assignAgentsDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = AssignAgents(
    createBy: reader.readLongOrNull(offsets[0]) ?? -1,
    dateCreate: reader.readLongOrNull(offsets[1]) ?? -1,
    email: reader.readStringOrNull(offsets[2]) ?? '',
    id: reader.readLongOrNull(offsets[3]) ?? -1,
    name: reader.readStringOrNull(offsets[4]) ?? '',
    phone: reader.readStringOrNull(offsets[5]) ?? '',
    teamId: reader.readLongOrNull(offsets[6]) ?? -1,
  );
  object.idAgent = id;
  return object;
}

P _assignAgentsDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset) ?? -1) as P;
    case 1:
      return (reader.readLongOrNull(offset) ?? -1) as P;
    case 2:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 3:
      return (reader.readLongOrNull(offset) ?? -1) as P;
    case 4:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 5:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 6:
      return (reader.readLongOrNull(offset) ?? -1) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _assignAgentsGetId(AssignAgents object) {
  return object.idAgent;
}

List<IsarLinkBase<dynamic>> _assignAgentsGetLinks(AssignAgents object) {
  return [];
}

void _assignAgentsAttach(
    IsarCollection<dynamic> col, Id id, AssignAgents object) {
  object.idAgent = id;
}

extension AssignAgentsQueryWhereSort
    on QueryBuilder<AssignAgents, AssignAgents, QWhere> {
  QueryBuilder<AssignAgents, AssignAgents, QAfterWhere> anyIdAgent() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension AssignAgentsQueryWhere
    on QueryBuilder<AssignAgents, AssignAgents, QWhereClause> {
  QueryBuilder<AssignAgents, AssignAgents, QAfterWhereClause> idAgentEqualTo(
      Id idAgent) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: idAgent,
        upper: idAgent,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterWhereClause> idAgentNotEqualTo(
      Id idAgent) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: idAgent, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: idAgent, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: idAgent, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: idAgent, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterWhereClause>
      idAgentGreaterThan(Id idAgent, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: idAgent, includeLower: include),
      );
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterWhereClause> idAgentLessThan(
      Id idAgent,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: idAgent, includeUpper: include),
      );
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterWhereClause> idAgentBetween(
    Id lowerIdAgent,
    Id upperIdAgent, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerIdAgent,
        includeLower: includeLower,
        upper: upperIdAgent,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension AssignAgentsQueryFilter
    on QueryBuilder<AssignAgents, AssignAgents, QFilterCondition> {
  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      createByEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createBy',
        value: value,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      createByGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createBy',
        value: value,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      createByLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createBy',
        value: value,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      createByBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createBy',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      dateCreateEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dateCreate',
        value: value,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      dateCreateGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'dateCreate',
        value: value,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      dateCreateLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'dateCreate',
        value: value,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      dateCreateBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'dateCreate',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> emailEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'email',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      emailGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'email',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> emailLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'email',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> emailBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'email',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      emailStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'email',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> emailEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'email',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> emailContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'email',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> emailMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'email',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      emailIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'email',
        value: '',
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      emailIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'email',
        value: '',
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> idEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> idGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> idLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> idBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      idAgentEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'idAgent',
        value: value,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      idAgentGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'idAgent',
        value: value,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      idAgentLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'idAgent',
        value: value,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      idAgentBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'idAgent',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> nameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      nameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> nameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> nameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'name',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      nameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> nameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> nameContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> nameMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'name',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> phoneEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'phone',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      phoneGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'phone',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> phoneLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'phone',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> phoneBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'phone',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      phoneStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'phone',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> phoneEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'phone',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> phoneContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'phone',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> phoneMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'phone',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      phoneIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'phone',
        value: '',
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      phoneIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'phone',
        value: '',
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> teamIdEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'teamId',
        value: value,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      teamIdGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'teamId',
        value: value,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition>
      teamIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'teamId',
        value: value,
      ));
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterFilterCondition> teamIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'teamId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension AssignAgentsQueryObject
    on QueryBuilder<AssignAgents, AssignAgents, QFilterCondition> {}

extension AssignAgentsQueryLinks
    on QueryBuilder<AssignAgents, AssignAgents, QFilterCondition> {}

extension AssignAgentsQuerySortBy
    on QueryBuilder<AssignAgents, AssignAgents, QSortBy> {
  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> sortByCreateBy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createBy', Sort.asc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> sortByCreateByDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createBy', Sort.desc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> sortByDateCreate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateCreate', Sort.asc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy>
      sortByDateCreateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateCreate', Sort.desc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> sortByEmail() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'email', Sort.asc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> sortByEmailDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'email', Sort.desc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> sortById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> sortByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> sortByPhone() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phone', Sort.asc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> sortByPhoneDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phone', Sort.desc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> sortByTeamId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'teamId', Sort.asc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> sortByTeamIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'teamId', Sort.desc);
    });
  }
}

extension AssignAgentsQuerySortThenBy
    on QueryBuilder<AssignAgents, AssignAgents, QSortThenBy> {
  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> thenByCreateBy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createBy', Sort.asc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> thenByCreateByDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createBy', Sort.desc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> thenByDateCreate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateCreate', Sort.asc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy>
      thenByDateCreateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateCreate', Sort.desc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> thenByEmail() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'email', Sort.asc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> thenByEmailDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'email', Sort.desc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> thenByIdAgent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'idAgent', Sort.asc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> thenByIdAgentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'idAgent', Sort.desc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> thenByPhone() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phone', Sort.asc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> thenByPhoneDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phone', Sort.desc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> thenByTeamId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'teamId', Sort.asc);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QAfterSortBy> thenByTeamIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'teamId', Sort.desc);
    });
  }
}

extension AssignAgentsQueryWhereDistinct
    on QueryBuilder<AssignAgents, AssignAgents, QDistinct> {
  QueryBuilder<AssignAgents, AssignAgents, QDistinct> distinctByCreateBy() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createBy');
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QDistinct> distinctByDateCreate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dateCreate');
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QDistinct> distinctByEmail(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'email', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QDistinct> distinctById() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'id');
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QDistinct> distinctByName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QDistinct> distinctByPhone(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'phone', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<AssignAgents, AssignAgents, QDistinct> distinctByTeamId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'teamId');
    });
  }
}

extension AssignAgentsQueryProperty
    on QueryBuilder<AssignAgents, AssignAgents, QQueryProperty> {
  QueryBuilder<AssignAgents, int, QQueryOperations> idAgentProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'idAgent');
    });
  }

  QueryBuilder<AssignAgents, int, QQueryOperations> createByProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createBy');
    });
  }

  QueryBuilder<AssignAgents, int, QQueryOperations> dateCreateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dateCreate');
    });
  }

  QueryBuilder<AssignAgents, String, QQueryOperations> emailProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'email');
    });
  }

  QueryBuilder<AssignAgents, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<AssignAgents, String, QQueryOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<AssignAgents, String, QQueryOperations> phoneProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'phone');
    });
  }

  QueryBuilder<AssignAgents, int, QQueryOperations> teamIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'teamId');
    });
  }
}
