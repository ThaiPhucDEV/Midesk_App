// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ticket_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetTicketdetailCollection on Isar {
  IsarCollection<Ticketdetail> get ticketdetails => this.collection();
}

const TicketdetailSchema = CollectionSchema(
  name: r'Ticketdetail',
  id: -467981449156524642,
  properties: {
    r'assignAgent': PropertySchema(
      id: 0,
      name: r'assignAgent',
      type: IsarType.long,
    ),
    r'assignTeam': PropertySchema(
      id: 1,
      name: r'assignTeam',
      type: IsarType.long,
    ),
    r'category': PropertySchema(
      id: 2,
      name: r'category',
      type: IsarType.long,
    ),
    r'channel': PropertySchema(
      id: 3,
      name: r'channel',
      type: IsarType.string,
    ),
    r'datecreate': PropertySchema(
      id: 4,
      name: r'datecreate',
      type: IsarType.long,
    ),
    r'dateupdate': PropertySchema(
      id: 5,
      name: r'dateupdate',
      type: IsarType.long,
    ),
    r'eventId': PropertySchema(
      id: 6,
      name: r'eventId',
      type: IsarType.long,
    ),
    r'getTicketAssign': PropertySchema(
      id: 7,
      name: r'getTicketAssign',
      type: IsarType.object,
      target: r'GetTicketAssign',
    ),
    r'getTicketCategory': PropertySchema(
      id: 8,
      name: r'getTicketCategory',
      type: IsarType.object,
      target: r'GetTicketCategory',
    ),
    r'getTicketLabel': PropertySchema(
      id: 9,
      name: r'getTicketLabel',
      type: IsarType.object,
      target: r'Tags',
    ),
    r'getTicketsDetail': PropertySchema(
      id: 10,
      name: r'getTicketsDetail',
      type: IsarType.objectList,
      target: r'GetTicketsDetail',
    ),
    r'isChild': PropertySchema(
      id: 11,
      name: r'isChild',
      type: IsarType.bool,
    ),
    r'isDeleted': PropertySchema(
      id: 12,
      name: r'isDeleted',
      type: IsarType.long,
    ),
    r'label': PropertySchema(
      id: 13,
      name: r'label',
      type: IsarType.long,
    ),
    r'labelCreby': PropertySchema(
      id: 14,
      name: r'labelCreby',
      type: IsarType.long,
    ),
    r'priority': PropertySchema(
      id: 15,
      name: r'priority',
      type: IsarType.long,
    ),
    r'requester': PropertySchema(
      id: 16,
      name: r'requester',
      type: IsarType.long,
    ),
    r'requesterInfo': PropertySchema(
      id: 17,
      name: r'requesterInfo',
      type: IsarType.object,
      target: r'RequesterInfo',
    ),
    r'requesterType': PropertySchema(
      id: 18,
      name: r'requesterType',
      type: IsarType.string,
    ),
    r'status': PropertySchema(
      id: 19,
      name: r'status',
      type: IsarType.string,
    ),
    r'tags': PropertySchema(
      id: 20,
      name: r'tags',
      type: IsarType.objectList,
      target: r'Tags',
    ),
    r'ticketId': PropertySchema(
      id: 21,
      name: r'ticketId',
      type: IsarType.string,
    ),
    r'ticketLink': PropertySchema(
      id: 22,
      name: r'ticketLink',
      type: IsarType.object,
      target: r'TicketLink',
    ),
    r'title': PropertySchema(
      id: 23,
      name: r'title',
      type: IsarType.string,
    ),
    r'types': PropertySchema(
      id: 24,
      name: r'types',
      type: IsarType.stringList,
    )
  },
  estimateSize: _ticketdetailEstimateSize,
  serialize: _ticketdetailSerialize,
  deserialize: _ticketdetailDeserialize,
  deserializeProp: _ticketdetailDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {
    r'RequesterInfo': RequesterInfoSchema,
    r'Tags': TagsSchema,
    r'GetTicketsDetail': GetTicketsDetailSchema,
    r'Attaments': AttamentsSchema,
    r'GetTicketsCreator': GetTicketsCreatorSchema,
    r'GetTicketAssign': GetTicketAssignSchema,
    r'GetTicketCategory': GetTicketCategorySchema,
    r'ChildrenLevel': ChildrenLevelSchema,
    r'TicketLink': TicketLinkSchema,
    r'GetListTicketLink': GetListTicketLinkSchema,
    r'Assignee': AssigneeSchema,
    r'GetTicketsComment': GetTicketsCommentSchema
  },
  getId: _ticketdetailGetId,
  getLinks: _ticketdetailGetLinks,
  attach: _ticketdetailAttach,
  version: '3.1.0+1',
);

int _ticketdetailEstimateSize(
  Ticketdetail object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.channel.length * 3;
  bytesCount += 3 +
      GetTicketAssignSchema.estimateSize(
          object.getTicketAssign, allOffsets[GetTicketAssign]!, allOffsets);
  bytesCount += 3 +
      GetTicketCategorySchema.estimateSize(
          object.getTicketCategory, allOffsets[GetTicketCategory]!, allOffsets);
  bytesCount += 3 +
      TagsSchema.estimateSize(
          object.getTicketLabel, allOffsets[Tags]!, allOffsets);
  bytesCount += 3 + object.getTicketsDetail.length * 3;
  {
    final offsets = allOffsets[GetTicketsDetail]!;
    for (var i = 0; i < object.getTicketsDetail.length; i++) {
      final value = object.getTicketsDetail[i];
      bytesCount +=
          GetTicketsDetailSchema.estimateSize(value, offsets, allOffsets);
    }
  }
  bytesCount += 3 +
      RequesterInfoSchema.estimateSize(
          object.requesterInfo, allOffsets[RequesterInfo]!, allOffsets);
  bytesCount += 3 + object.requesterType.length * 3;
  bytesCount += 3 + object.status.length * 3;
  bytesCount += 3 + object.tags.length * 3;
  {
    final offsets = allOffsets[Tags]!;
    for (var i = 0; i < object.tags.length; i++) {
      final value = object.tags[i];
      bytesCount += TagsSchema.estimateSize(value, offsets, allOffsets);
    }
  }
  bytesCount += 3 + object.ticketId.length * 3;
  bytesCount += 3 +
      TicketLinkSchema.estimateSize(
          object.ticketLink, allOffsets[TicketLink]!, allOffsets);
  bytesCount += 3 + object.title.length * 3;
  bytesCount += 3 + object.types.length * 3;
  {
    for (var i = 0; i < object.types.length; i++) {
      final value = object.types[i];
      bytesCount += value.length * 3;
    }
  }
  return bytesCount;
}

void _ticketdetailSerialize(
  Ticketdetail object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.assignAgent);
  writer.writeLong(offsets[1], object.assignTeam);
  writer.writeLong(offsets[2], object.category);
  writer.writeString(offsets[3], object.channel);
  writer.writeLong(offsets[4], object.datecreate);
  writer.writeLong(offsets[5], object.dateupdate);
  writer.writeLong(offsets[6], object.eventId);
  writer.writeObject<GetTicketAssign>(
    offsets[7],
    allOffsets,
    GetTicketAssignSchema.serialize,
    object.getTicketAssign,
  );
  writer.writeObject<GetTicketCategory>(
    offsets[8],
    allOffsets,
    GetTicketCategorySchema.serialize,
    object.getTicketCategory,
  );
  writer.writeObject<Tags>(
    offsets[9],
    allOffsets,
    TagsSchema.serialize,
    object.getTicketLabel,
  );
  writer.writeObjectList<GetTicketsDetail>(
    offsets[10],
    allOffsets,
    GetTicketsDetailSchema.serialize,
    object.getTicketsDetail,
  );
  writer.writeBool(offsets[11], object.isChild);
  writer.writeLong(offsets[12], object.isDeleted);
  writer.writeLong(offsets[13], object.label);
  writer.writeLong(offsets[14], object.labelCreby);
  writer.writeLong(offsets[15], object.priority);
  writer.writeLong(offsets[16], object.requester);
  writer.writeObject<RequesterInfo>(
    offsets[17],
    allOffsets,
    RequesterInfoSchema.serialize,
    object.requesterInfo,
  );
  writer.writeString(offsets[18], object.requesterType);
  writer.writeString(offsets[19], object.status);
  writer.writeObjectList<Tags>(
    offsets[20],
    allOffsets,
    TagsSchema.serialize,
    object.tags,
  );
  writer.writeString(offsets[21], object.ticketId);
  writer.writeObject<TicketLink>(
    offsets[22],
    allOffsets,
    TicketLinkSchema.serialize,
    object.ticketLink,
  );
  writer.writeString(offsets[23], object.title);
  writer.writeStringList(offsets[24], object.types);
}

Ticketdetail _ticketdetailDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Ticketdetail(
    assignAgent: reader.readLongOrNull(offsets[0]) ?? 0,
    assignTeam: reader.readLongOrNull(offsets[1]) ?? -1,
    category: reader.readLongOrNull(offsets[2]) ?? 0,
    channel: reader.readStringOrNull(offsets[3]) ?? '',
    datecreate: reader.readLongOrNull(offsets[4]) ?? -1,
    dateupdate: reader.readLongOrNull(offsets[5]) ?? -1,
    eventId: reader.readLongOrNull(offsets[6]) ?? -1,
    getTicketAssign: reader.readObjectOrNull<GetTicketAssign>(
          offsets[7],
          GetTicketAssignSchema.deserialize,
          allOffsets,
        ) ??
        const GetTicketAssign.empty(),
    getTicketCategory: reader.readObjectOrNull<GetTicketCategory>(
          offsets[8],
          GetTicketCategorySchema.deserialize,
          allOffsets,
        ) ??
        const GetTicketCategory.empty(),
    getTicketLabel: reader.readObjectOrNull<Tags>(
          offsets[9],
          TagsSchema.deserialize,
          allOffsets,
        ) ??
        const Tags.empty(),
    getTicketsDetail: reader.readObjectList<GetTicketsDetail>(
          offsets[10],
          GetTicketsDetailSchema.deserialize,
          allOffsets,
          GetTicketsDetail(),
        ) ??
        const [],
    id: id,
    isChild: reader.readBoolOrNull(offsets[11]) ?? false,
    isDeleted: reader.readLongOrNull(offsets[12]) ?? 0,
    label: reader.readLongOrNull(offsets[13]) ?? -1,
    labelCreby: reader.readLongOrNull(offsets[14]) ?? -1,
    priority: reader.readLongOrNull(offsets[15]) ?? -1,
    requester: reader.readLongOrNull(offsets[16]) ?? 0,
    requesterInfo: reader.readObjectOrNull<RequesterInfo>(
          offsets[17],
          RequesterInfoSchema.deserialize,
          allOffsets,
        ) ??
        const RequesterInfo.empty(),
    requesterType: reader.readStringOrNull(offsets[18]) ?? '',
    status: reader.readStringOrNull(offsets[19]) ?? '',
    tags: reader.readObjectList<Tags>(
          offsets[20],
          TagsSchema.deserialize,
          allOffsets,
          Tags(),
        ) ??
        const [],
    ticketId: reader.readStringOrNull(offsets[21]) ?? '',
    ticketLink: reader.readObjectOrNull<TicketLink>(
          offsets[22],
          TicketLinkSchema.deserialize,
          allOffsets,
        ) ??
        const TicketLink.empty(),
    title: reader.readStringOrNull(offsets[23]) ?? '',
    types: reader.readStringList(offsets[24]) ?? const [],
  );
  return object;
}

P _ticketdetailDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 1:
      return (reader.readLongOrNull(offset) ?? -1) as P;
    case 2:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 3:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 4:
      return (reader.readLongOrNull(offset) ?? -1) as P;
    case 5:
      return (reader.readLongOrNull(offset) ?? -1) as P;
    case 6:
      return (reader.readLongOrNull(offset) ?? -1) as P;
    case 7:
      return (reader.readObjectOrNull<GetTicketAssign>(
            offset,
            GetTicketAssignSchema.deserialize,
            allOffsets,
          ) ??
          const GetTicketAssign.empty()) as P;
    case 8:
      return (reader.readObjectOrNull<GetTicketCategory>(
            offset,
            GetTicketCategorySchema.deserialize,
            allOffsets,
          ) ??
          const GetTicketCategory.empty()) as P;
    case 9:
      return (reader.readObjectOrNull<Tags>(
            offset,
            TagsSchema.deserialize,
            allOffsets,
          ) ??
          const Tags.empty()) as P;
    case 10:
      return (reader.readObjectList<GetTicketsDetail>(
            offset,
            GetTicketsDetailSchema.deserialize,
            allOffsets,
            GetTicketsDetail(),
          ) ??
          const []) as P;
    case 11:
      return (reader.readBoolOrNull(offset) ?? false) as P;
    case 12:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 13:
      return (reader.readLongOrNull(offset) ?? -1) as P;
    case 14:
      return (reader.readLongOrNull(offset) ?? -1) as P;
    case 15:
      return (reader.readLongOrNull(offset) ?? -1) as P;
    case 16:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 17:
      return (reader.readObjectOrNull<RequesterInfo>(
            offset,
            RequesterInfoSchema.deserialize,
            allOffsets,
          ) ??
          const RequesterInfo.empty()) as P;
    case 18:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 19:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 20:
      return (reader.readObjectList<Tags>(
            offset,
            TagsSchema.deserialize,
            allOffsets,
            Tags(),
          ) ??
          const []) as P;
    case 21:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 22:
      return (reader.readObjectOrNull<TicketLink>(
            offset,
            TicketLinkSchema.deserialize,
            allOffsets,
          ) ??
          const TicketLink.empty()) as P;
    case 23:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 24:
      return (reader.readStringList(offset) ?? const []) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _ticketdetailGetId(Ticketdetail object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _ticketdetailGetLinks(Ticketdetail object) {
  return [];
}

void _ticketdetailAttach(
    IsarCollection<dynamic> col, Id id, Ticketdetail object) {}

extension TicketdetailQueryWhereSort
    on QueryBuilder<Ticketdetail, Ticketdetail, QWhere> {
  QueryBuilder<Ticketdetail, Ticketdetail, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension TicketdetailQueryWhere
    on QueryBuilder<Ticketdetail, Ticketdetail, QWhereClause> {
  QueryBuilder<Ticketdetail, Ticketdetail, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterWhereClause> idNotEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterWhereClause> idGreaterThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension TicketdetailQueryFilter
    on QueryBuilder<Ticketdetail, Ticketdetail, QFilterCondition> {
  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      assignAgentEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'assignAgent',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      assignAgentGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'assignAgent',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      assignAgentLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'assignAgent',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      assignAgentBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'assignAgent',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      assignTeamEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'assignTeam',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      assignTeamGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'assignTeam',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      assignTeamLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'assignTeam',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      assignTeamBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'assignTeam',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      categoryEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'category',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      categoryGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'category',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      categoryLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'category',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      categoryBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'category',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      channelEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'channel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      channelGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'channel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      channelLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'channel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      channelBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'channel',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      channelStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'channel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      channelEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'channel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      channelContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'channel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      channelMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'channel',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      channelIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'channel',
        value: '',
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      channelIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'channel',
        value: '',
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      datecreateEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'datecreate',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      datecreateGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'datecreate',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      datecreateLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'datecreate',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      datecreateBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'datecreate',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      dateupdateEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dateupdate',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      dateupdateGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'dateupdate',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      dateupdateLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'dateupdate',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      dateupdateBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'dateupdate',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      eventIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'eventId',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      eventIdGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'eventId',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      eventIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'eventId',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      eventIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'eventId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      getTicketsDetailLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'getTicketsDetail',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      getTicketsDetailIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'getTicketsDetail',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      getTicketsDetailIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'getTicketsDetail',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      getTicketsDetailLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'getTicketsDetail',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      getTicketsDetailLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'getTicketsDetail',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      getTicketsDetailLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'getTicketsDetail',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition> idGreaterThan(
    Id value, {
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

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition> idLessThan(
    Id value, {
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

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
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

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      isChildEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isChild',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      isDeletedEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isDeleted',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      isDeletedGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'isDeleted',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      isDeletedLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'isDeleted',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      isDeletedBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'isDeleted',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition> labelEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'label',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      labelGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'label',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition> labelLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'label',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition> labelBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'label',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      labelCrebyEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'labelCreby',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      labelCrebyGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'labelCreby',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      labelCrebyLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'labelCreby',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      labelCrebyBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'labelCreby',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      priorityEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'priority',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      priorityGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'priority',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      priorityLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'priority',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      priorityBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'priority',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      requesterEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'requester',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      requesterGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'requester',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      requesterLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'requester',
        value: value,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      requesterBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'requester',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      requesterTypeEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'requesterType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      requesterTypeGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'requesterType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      requesterTypeLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'requesterType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      requesterTypeBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'requesterType',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      requesterTypeStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'requesterType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      requesterTypeEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'requesterType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      requesterTypeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'requesterType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      requesterTypeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'requesterType',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      requesterTypeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'requesterType',
        value: '',
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      requesterTypeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'requesterType',
        value: '',
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition> statusEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      statusGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      statusLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition> statusBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'status',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      statusStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      statusEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      statusContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition> statusMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'status',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      statusIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'status',
        value: '',
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      statusIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'status',
        value: '',
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      tagsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'tags',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      tagsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'tags',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      tagsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'tags',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      tagsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'tags',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      tagsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'tags',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      tagsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'tags',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      ticketIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'ticketId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      ticketIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'ticketId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      ticketIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'ticketId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      ticketIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'ticketId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      ticketIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'ticketId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      ticketIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'ticketId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      ticketIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'ticketId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      ticketIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'ticketId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      ticketIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'ticketId',
        value: '',
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      ticketIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'ticketId',
        value: '',
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition> titleEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      titleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition> titleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition> titleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'title',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      titleStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition> titleEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition> titleContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition> titleMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'title',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      titleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'title',
        value: '',
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      titleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'title',
        value: '',
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      typesElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'types',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      typesElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'types',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      typesElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'types',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      typesElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'types',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      typesElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'types',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      typesElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'types',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      typesElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'types',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      typesElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'types',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      typesElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'types',
        value: '',
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      typesElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'types',
        value: '',
      ));
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      typesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'types',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      typesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'types',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      typesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'types',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      typesLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'types',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      typesLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'types',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      typesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'types',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }
}

extension TicketdetailQueryObject
    on QueryBuilder<Ticketdetail, Ticketdetail, QFilterCondition> {
  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      getTicketAssign(FilterQuery<GetTicketAssign> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'getTicketAssign');
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      getTicketCategory(FilterQuery<GetTicketCategory> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'getTicketCategory');
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      getTicketLabel(FilterQuery<Tags> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'getTicketLabel');
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition>
      getTicketsDetailElement(FilterQuery<GetTicketsDetail> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'getTicketsDetail');
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition> requesterInfo(
      FilterQuery<RequesterInfo> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'requesterInfo');
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition> tagsElement(
      FilterQuery<Tags> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'tags');
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterFilterCondition> ticketLink(
      FilterQuery<TicketLink> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'ticketLink');
    });
  }
}

extension TicketdetailQueryLinks
    on QueryBuilder<Ticketdetail, Ticketdetail, QFilterCondition> {}

extension TicketdetailQuerySortBy
    on QueryBuilder<Ticketdetail, Ticketdetail, QSortBy> {
  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByAssignAgent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'assignAgent', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy>
      sortByAssignAgentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'assignAgent', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByAssignTeam() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'assignTeam', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy>
      sortByAssignTeamDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'assignTeam', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByCategory() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByCategoryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByChannel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channel', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByChannelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channel', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByDatecreate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'datecreate', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy>
      sortByDatecreateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'datecreate', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByDateupdate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateupdate', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy>
      sortByDateupdateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateupdate', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByEventId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'eventId', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByEventIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'eventId', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByIsChild() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isChild', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByIsChildDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isChild', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByIsDeleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDeleted', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByIsDeletedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDeleted', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByLabel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'label', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByLabelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'label', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByLabelCreby() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'labelCreby', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy>
      sortByLabelCrebyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'labelCreby', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByPriority() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priority', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByPriorityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priority', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByRequester() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requester', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByRequesterDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requester', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByRequesterType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requesterType', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy>
      sortByRequesterTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requesterType', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByTicketId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ticketId', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByTicketIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ticketId', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> sortByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }
}

extension TicketdetailQuerySortThenBy
    on QueryBuilder<Ticketdetail, Ticketdetail, QSortThenBy> {
  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByAssignAgent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'assignAgent', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy>
      thenByAssignAgentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'assignAgent', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByAssignTeam() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'assignTeam', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy>
      thenByAssignTeamDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'assignTeam', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByCategory() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByCategoryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByChannel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channel', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByChannelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channel', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByDatecreate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'datecreate', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy>
      thenByDatecreateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'datecreate', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByDateupdate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateupdate', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy>
      thenByDateupdateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateupdate', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByEventId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'eventId', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByEventIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'eventId', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByIsChild() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isChild', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByIsChildDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isChild', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByIsDeleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDeleted', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByIsDeletedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDeleted', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByLabel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'label', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByLabelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'label', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByLabelCreby() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'labelCreby', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy>
      thenByLabelCrebyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'labelCreby', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByPriority() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priority', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByPriorityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priority', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByRequester() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requester', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByRequesterDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requester', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByRequesterType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requesterType', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy>
      thenByRequesterTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'requesterType', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByTicketId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ticketId', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByTicketIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ticketId', Sort.desc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QAfterSortBy> thenByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }
}

extension TicketdetailQueryWhereDistinct
    on QueryBuilder<Ticketdetail, Ticketdetail, QDistinct> {
  QueryBuilder<Ticketdetail, Ticketdetail, QDistinct> distinctByAssignAgent() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'assignAgent');
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QDistinct> distinctByAssignTeam() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'assignTeam');
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QDistinct> distinctByCategory() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'category');
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QDistinct> distinctByChannel(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'channel', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QDistinct> distinctByDatecreate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'datecreate');
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QDistinct> distinctByDateupdate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dateupdate');
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QDistinct> distinctByEventId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'eventId');
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QDistinct> distinctByIsChild() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isChild');
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QDistinct> distinctByIsDeleted() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isDeleted');
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QDistinct> distinctByLabel() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'label');
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QDistinct> distinctByLabelCreby() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'labelCreby');
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QDistinct> distinctByPriority() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'priority');
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QDistinct> distinctByRequester() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'requester');
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QDistinct> distinctByRequesterType(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'requesterType',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QDistinct> distinctByStatus(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'status', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QDistinct> distinctByTicketId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ticketId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QDistinct> distinctByTitle(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'title', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Ticketdetail, Ticketdetail, QDistinct> distinctByTypes() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'types');
    });
  }
}

extension TicketdetailQueryProperty
    on QueryBuilder<Ticketdetail, Ticketdetail, QQueryProperty> {
  QueryBuilder<Ticketdetail, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<Ticketdetail, int, QQueryOperations> assignAgentProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'assignAgent');
    });
  }

  QueryBuilder<Ticketdetail, int, QQueryOperations> assignTeamProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'assignTeam');
    });
  }

  QueryBuilder<Ticketdetail, int, QQueryOperations> categoryProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'category');
    });
  }

  QueryBuilder<Ticketdetail, String, QQueryOperations> channelProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'channel');
    });
  }

  QueryBuilder<Ticketdetail, int, QQueryOperations> datecreateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'datecreate');
    });
  }

  QueryBuilder<Ticketdetail, int, QQueryOperations> dateupdateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dateupdate');
    });
  }

  QueryBuilder<Ticketdetail, int, QQueryOperations> eventIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'eventId');
    });
  }

  QueryBuilder<Ticketdetail, GetTicketAssign, QQueryOperations>
      getTicketAssignProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'getTicketAssign');
    });
  }

  QueryBuilder<Ticketdetail, GetTicketCategory, QQueryOperations>
      getTicketCategoryProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'getTicketCategory');
    });
  }

  QueryBuilder<Ticketdetail, Tags, QQueryOperations> getTicketLabelProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'getTicketLabel');
    });
  }

  QueryBuilder<Ticketdetail, List<GetTicketsDetail>, QQueryOperations>
      getTicketsDetailProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'getTicketsDetail');
    });
  }

  QueryBuilder<Ticketdetail, bool, QQueryOperations> isChildProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isChild');
    });
  }

  QueryBuilder<Ticketdetail, int, QQueryOperations> isDeletedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isDeleted');
    });
  }

  QueryBuilder<Ticketdetail, int, QQueryOperations> labelProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'label');
    });
  }

  QueryBuilder<Ticketdetail, int, QQueryOperations> labelCrebyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'labelCreby');
    });
  }

  QueryBuilder<Ticketdetail, int, QQueryOperations> priorityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'priority');
    });
  }

  QueryBuilder<Ticketdetail, int, QQueryOperations> requesterProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'requester');
    });
  }

  QueryBuilder<Ticketdetail, RequesterInfo, QQueryOperations>
      requesterInfoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'requesterInfo');
    });
  }

  QueryBuilder<Ticketdetail, String, QQueryOperations> requesterTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'requesterType');
    });
  }

  QueryBuilder<Ticketdetail, String, QQueryOperations> statusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'status');
    });
  }

  QueryBuilder<Ticketdetail, List<Tags>, QQueryOperations> tagsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tags');
    });
  }

  QueryBuilder<Ticketdetail, String, QQueryOperations> ticketIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ticketId');
    });
  }

  QueryBuilder<Ticketdetail, TicketLink, QQueryOperations>
      ticketLinkProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ticketLink');
    });
  }

  QueryBuilder<Ticketdetail, String, QQueryOperations> titleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'title');
    });
  }

  QueryBuilder<Ticketdetail, List<String>, QQueryOperations> typesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'types');
    });
  }
}

// **************************************************************************
// IsarEmbeddedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const GetTicketCategorySchema = Schema(
  name: r'GetTicketCategory',
  id: -5975491981301674777,
  properties: {
    r'childrenLevel1': PropertySchema(
      id: 0,
      name: r'childrenLevel1',
      type: IsarType.object,
      target: r'ChildrenLevel',
    ),
    r'childrenLevel2': PropertySchema(
      id: 1,
      name: r'childrenLevel2',
      type: IsarType.object,
      target: r'ChildrenLevel',
    ),
    r'childrenLevel3': PropertySchema(
      id: 2,
      name: r'childrenLevel3',
      type: IsarType.object,
      target: r'ChildrenLevel',
    )
  },
  estimateSize: _getTicketCategoryEstimateSize,
  serialize: _getTicketCategorySerialize,
  deserialize: _getTicketCategoryDeserialize,
  deserializeProp: _getTicketCategoryDeserializeProp,
);

int _getTicketCategoryEstimateSize(
  GetTicketCategory object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 +
      ChildrenLevelSchema.estimateSize(
          object.childrenLevel1, allOffsets[ChildrenLevel]!, allOffsets);
  bytesCount += 3 +
      ChildrenLevelSchema.estimateSize(
          object.childrenLevel2, allOffsets[ChildrenLevel]!, allOffsets);
  bytesCount += 3 +
      ChildrenLevelSchema.estimateSize(
          object.childrenLevel3, allOffsets[ChildrenLevel]!, allOffsets);
  return bytesCount;
}

void _getTicketCategorySerialize(
  GetTicketCategory object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeObject<ChildrenLevel>(
    offsets[0],
    allOffsets,
    ChildrenLevelSchema.serialize,
    object.childrenLevel1,
  );
  writer.writeObject<ChildrenLevel>(
    offsets[1],
    allOffsets,
    ChildrenLevelSchema.serialize,
    object.childrenLevel2,
  );
  writer.writeObject<ChildrenLevel>(
    offsets[2],
    allOffsets,
    ChildrenLevelSchema.serialize,
    object.childrenLevel3,
  );
}

GetTicketCategory _getTicketCategoryDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = GetTicketCategory(
    childrenLevel1: reader.readObjectOrNull<ChildrenLevel>(
          offsets[0],
          ChildrenLevelSchema.deserialize,
          allOffsets,
        ) ??
        const ChildrenLevel.empty(),
    childrenLevel2: reader.readObjectOrNull<ChildrenLevel>(
          offsets[1],
          ChildrenLevelSchema.deserialize,
          allOffsets,
        ) ??
        const ChildrenLevel.empty(),
    childrenLevel3: reader.readObjectOrNull<ChildrenLevel>(
          offsets[2],
          ChildrenLevelSchema.deserialize,
          allOffsets,
        ) ??
        const ChildrenLevel.empty(),
  );
  return object;
}

P _getTicketCategoryDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readObjectOrNull<ChildrenLevel>(
            offset,
            ChildrenLevelSchema.deserialize,
            allOffsets,
          ) ??
          const ChildrenLevel.empty()) as P;
    case 1:
      return (reader.readObjectOrNull<ChildrenLevel>(
            offset,
            ChildrenLevelSchema.deserialize,
            allOffsets,
          ) ??
          const ChildrenLevel.empty()) as P;
    case 2:
      return (reader.readObjectOrNull<ChildrenLevel>(
            offset,
            ChildrenLevelSchema.deserialize,
            allOffsets,
          ) ??
          const ChildrenLevel.empty()) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension GetTicketCategoryQueryFilter
    on QueryBuilder<GetTicketCategory, GetTicketCategory, QFilterCondition> {}

extension GetTicketCategoryQueryObject
    on QueryBuilder<GetTicketCategory, GetTicketCategory, QFilterCondition> {
  QueryBuilder<GetTicketCategory, GetTicketCategory, QAfterFilterCondition>
      childrenLevel1(FilterQuery<ChildrenLevel> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'childrenLevel1');
    });
  }

  QueryBuilder<GetTicketCategory, GetTicketCategory, QAfterFilterCondition>
      childrenLevel2(FilterQuery<ChildrenLevel> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'childrenLevel2');
    });
  }

  QueryBuilder<GetTicketCategory, GetTicketCategory, QAfterFilterCondition>
      childrenLevel3(FilterQuery<ChildrenLevel> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'childrenLevel3');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const ChildrenLevelSchema = Schema(
  name: r'ChildrenLevel',
  id: 2335492103783037957,
  properties: {
    r'id': PropertySchema(
      id: 0,
      name: r'id',
      type: IsarType.long,
    ),
    r'name': PropertySchema(
      id: 1,
      name: r'name',
      type: IsarType.string,
    ),
    r'parent': PropertySchema(
      id: 2,
      name: r'parent',
      type: IsarType.long,
    )
  },
  estimateSize: _childrenLevelEstimateSize,
  serialize: _childrenLevelSerialize,
  deserialize: _childrenLevelDeserialize,
  deserializeProp: _childrenLevelDeserializeProp,
);

int _childrenLevelEstimateSize(
  ChildrenLevel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.name.length * 3;
  return bytesCount;
}

void _childrenLevelSerialize(
  ChildrenLevel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.id);
  writer.writeString(offsets[1], object.name);
  writer.writeLong(offsets[2], object.parent);
}

ChildrenLevel _childrenLevelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ChildrenLevel(
    id: reader.readLongOrNull(offsets[0]) ?? -1,
    name: reader.readStringOrNull(offsets[1]) ?? '',
    parent: reader.readLongOrNull(offsets[2]) ?? -1,
  );
  return object;
}

P _childrenLevelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset) ?? -1) as P;
    case 1:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 2:
      return (reader.readLongOrNull(offset) ?? -1) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension ChildrenLevelQueryFilter
    on QueryBuilder<ChildrenLevel, ChildrenLevel, QFilterCondition> {
  QueryBuilder<ChildrenLevel, ChildrenLevel, QAfterFilterCondition> idEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ChildrenLevel, ChildrenLevel, QAfterFilterCondition>
      idGreaterThan(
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

  QueryBuilder<ChildrenLevel, ChildrenLevel, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<ChildrenLevel, ChildrenLevel, QAfterFilterCondition> idBetween(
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

  QueryBuilder<ChildrenLevel, ChildrenLevel, QAfterFilterCondition> nameEqualTo(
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

  QueryBuilder<ChildrenLevel, ChildrenLevel, QAfterFilterCondition>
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

  QueryBuilder<ChildrenLevel, ChildrenLevel, QAfterFilterCondition>
      nameLessThan(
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

  QueryBuilder<ChildrenLevel, ChildrenLevel, QAfterFilterCondition> nameBetween(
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

  QueryBuilder<ChildrenLevel, ChildrenLevel, QAfterFilterCondition>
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

  QueryBuilder<ChildrenLevel, ChildrenLevel, QAfterFilterCondition>
      nameEndsWith(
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

  QueryBuilder<ChildrenLevel, ChildrenLevel, QAfterFilterCondition>
      nameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChildrenLevel, ChildrenLevel, QAfterFilterCondition> nameMatches(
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

  QueryBuilder<ChildrenLevel, ChildrenLevel, QAfterFilterCondition>
      nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<ChildrenLevel, ChildrenLevel, QAfterFilterCondition>
      nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<ChildrenLevel, ChildrenLevel, QAfterFilterCondition>
      parentEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'parent',
        value: value,
      ));
    });
  }

  QueryBuilder<ChildrenLevel, ChildrenLevel, QAfterFilterCondition>
      parentGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'parent',
        value: value,
      ));
    });
  }

  QueryBuilder<ChildrenLevel, ChildrenLevel, QAfterFilterCondition>
      parentLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'parent',
        value: value,
      ));
    });
  }

  QueryBuilder<ChildrenLevel, ChildrenLevel, QAfterFilterCondition>
      parentBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'parent',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension ChildrenLevelQueryObject
    on QueryBuilder<ChildrenLevel, ChildrenLevel, QFilterCondition> {}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const GetTicketsDetailSchema = Schema(
  name: r'GetTicketsDetail',
  id: -1517241005893009773,
  properties: {
    r'attaments': PropertySchema(
      id: 0,
      name: r'attaments',
      type: IsarType.objectList,
      target: r'Attaments',
    ),
    r'audio': PropertySchema(
      id: 1,
      name: r'audio',
      type: IsarType.string,
    ),
    r'content': PropertySchema(
      id: 2,
      name: r'content',
      type: IsarType.string,
    ),
    r'dateCreate': PropertySchema(
      id: 3,
      name: r'dateCreate',
      type: IsarType.long,
    ),
    r'getTicketCreator': PropertySchema(
      id: 4,
      name: r'getTicketCreator',
      type: IsarType.object,
      target: r'GetTicketsCreator',
    ),
    r'id': PropertySchema(
      id: 5,
      name: r'id',
      type: IsarType.long,
    ),
    r'private': PropertySchema(
      id: 6,
      name: r'private',
      type: IsarType.long,
    ),
    r'type': PropertySchema(
      id: 7,
      name: r'type',
      type: IsarType.string,
    )
  },
  estimateSize: _getTicketsDetailEstimateSize,
  serialize: _getTicketsDetailSerialize,
  deserialize: _getTicketsDetailDeserialize,
  deserializeProp: _getTicketsDetailDeserializeProp,
);

int _getTicketsDetailEstimateSize(
  GetTicketsDetail object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.attaments.length * 3;
  {
    final offsets = allOffsets[Attaments]!;
    for (var i = 0; i < object.attaments.length; i++) {
      final value = object.attaments[i];
      bytesCount += AttamentsSchema.estimateSize(value, offsets, allOffsets);
    }
  }
  bytesCount += 3 + object.audio.length * 3;
  bytesCount += 3 + object.content.length * 3;
  bytesCount += 3 +
      GetTicketsCreatorSchema.estimateSize(
          object.getTicketCreator, allOffsets[GetTicketsCreator]!, allOffsets);
  bytesCount += 3 + object.type.length * 3;
  return bytesCount;
}

void _getTicketsDetailSerialize(
  GetTicketsDetail object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeObjectList<Attaments>(
    offsets[0],
    allOffsets,
    AttamentsSchema.serialize,
    object.attaments,
  );
  writer.writeString(offsets[1], object.audio);
  writer.writeString(offsets[2], object.content);
  writer.writeLong(offsets[3], object.dateCreate);
  writer.writeObject<GetTicketsCreator>(
    offsets[4],
    allOffsets,
    GetTicketsCreatorSchema.serialize,
    object.getTicketCreator,
  );
  writer.writeLong(offsets[5], object.id);
  writer.writeLong(offsets[6], object.private);
  writer.writeString(offsets[7], object.type);
}

GetTicketsDetail _getTicketsDetailDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = GetTicketsDetail(
    attaments: reader.readObjectList<Attaments>(
          offsets[0],
          AttamentsSchema.deserialize,
          allOffsets,
          Attaments(),
        ) ??
        const [],
    audio: reader.readStringOrNull(offsets[1]) ?? "",
    content: reader.readStringOrNull(offsets[2]) ?? "",
    dateCreate: reader.readLongOrNull(offsets[3]) ?? -1,
    getTicketCreator: reader.readObjectOrNull<GetTicketsCreator>(
          offsets[4],
          GetTicketsCreatorSchema.deserialize,
          allOffsets,
        ) ??
        const GetTicketsCreator.empty(),
    id: reader.readLongOrNull(offsets[5]) ?? -1,
    private: reader.readLongOrNull(offsets[6]) ?? -1,
    type: reader.readStringOrNull(offsets[7]) ?? "",
  );
  return object;
}

P _getTicketsDetailDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readObjectList<Attaments>(
            offset,
            AttamentsSchema.deserialize,
            allOffsets,
            Attaments(),
          ) ??
          const []) as P;
    case 1:
      return (reader.readStringOrNull(offset) ?? "") as P;
    case 2:
      return (reader.readStringOrNull(offset) ?? "") as P;
    case 3:
      return (reader.readLongOrNull(offset) ?? -1) as P;
    case 4:
      return (reader.readObjectOrNull<GetTicketsCreator>(
            offset,
            GetTicketsCreatorSchema.deserialize,
            allOffsets,
          ) ??
          const GetTicketsCreator.empty()) as P;
    case 5:
      return (reader.readLongOrNull(offset) ?? -1) as P;
    case 6:
      return (reader.readLongOrNull(offset) ?? -1) as P;
    case 7:
      return (reader.readStringOrNull(offset) ?? "") as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension GetTicketsDetailQueryFilter
    on QueryBuilder<GetTicketsDetail, GetTicketsDetail, QFilterCondition> {
  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      attamentsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'attaments',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      attamentsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'attaments',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      attamentsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'attaments',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      attamentsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'attaments',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      attamentsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'attaments',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      attamentsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'attaments',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      audioEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'audio',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      audioGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'audio',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      audioLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'audio',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      audioBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'audio',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      audioStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'audio',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      audioEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'audio',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      audioContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'audio',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      audioMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'audio',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      audioIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'audio',
        value: '',
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      audioIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'audio',
        value: '',
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      contentEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'content',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      contentGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'content',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      contentLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'content',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      contentBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'content',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      contentStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'content',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      contentEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'content',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      contentContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'content',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      contentMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'content',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      contentIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'content',
        value: '',
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      contentIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'content',
        value: '',
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      dateCreateEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dateCreate',
        value: value,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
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

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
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

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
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

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      idEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      idGreaterThan(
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

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      idLessThan(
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

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      idBetween(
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

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      privateEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'private',
        value: value,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      privateGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'private',
        value: value,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      privateLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'private',
        value: value,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      privateBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'private',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      typeEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'type',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      typeGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'type',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      typeLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'type',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      typeBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'type',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      typeStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'type',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      typeEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'type',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      typeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'type',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      typeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'type',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      typeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'type',
        value: '',
      ));
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      typeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'type',
        value: '',
      ));
    });
  }
}

extension GetTicketsDetailQueryObject
    on QueryBuilder<GetTicketsDetail, GetTicketsDetail, QFilterCondition> {
  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      attamentsElement(FilterQuery<Attaments> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'attaments');
    });
  }

  QueryBuilder<GetTicketsDetail, GetTicketsDetail, QAfterFilterCondition>
      getTicketCreator(FilterQuery<GetTicketsCreator> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'getTicketCreator');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const AttamentsSchema = Schema(
  name: r'Attaments',
  id: 7185271737174938790,
  properties: {
    r'fileExtension': PropertySchema(
      id: 0,
      name: r'fileExtension',
      type: IsarType.string,
    ),
    r'fileName': PropertySchema(
      id: 1,
      name: r'fileName',
      type: IsarType.string,
    ),
    r'fileOriginal': PropertySchema(
      id: 2,
      name: r'fileOriginal',
      type: IsarType.string,
    ),
    r'link': PropertySchema(
      id: 3,
      name: r'link',
      type: IsarType.string,
    )
  },
  estimateSize: _attamentsEstimateSize,
  serialize: _attamentsSerialize,
  deserialize: _attamentsDeserialize,
  deserializeProp: _attamentsDeserializeProp,
);

int _attamentsEstimateSize(
  Attaments object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.fileExtension.length * 3;
  bytesCount += 3 + object.fileName.length * 3;
  bytesCount += 3 + object.fileOriginal.length * 3;
  bytesCount += 3 + object.link.length * 3;
  return bytesCount;
}

void _attamentsSerialize(
  Attaments object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.fileExtension);
  writer.writeString(offsets[1], object.fileName);
  writer.writeString(offsets[2], object.fileOriginal);
  writer.writeString(offsets[3], object.link);
}

Attaments _attamentsDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Attaments(
    fileExtension: reader.readStringOrNull(offsets[0]) ?? '',
    fileName: reader.readStringOrNull(offsets[1]) ?? '',
    fileOriginal: reader.readStringOrNull(offsets[2]) ?? '',
    link: reader.readStringOrNull(offsets[3]) ?? '',
  );
  return object;
}

P _attamentsDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 1:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 2:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 3:
      return (reader.readStringOrNull(offset) ?? '') as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension AttamentsQueryFilter
    on QueryBuilder<Attaments, Attaments, QFilterCondition> {
  QueryBuilder<Attaments, Attaments, QAfterFilterCondition>
      fileExtensionEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fileExtension',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition>
      fileExtensionGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fileExtension',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition>
      fileExtensionLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fileExtension',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition>
      fileExtensionBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fileExtension',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition>
      fileExtensionStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'fileExtension',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition>
      fileExtensionEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'fileExtension',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition>
      fileExtensionContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'fileExtension',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition>
      fileExtensionMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'fileExtension',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition>
      fileExtensionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fileExtension',
        value: '',
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition>
      fileExtensionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'fileExtension',
        value: '',
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> fileNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fileName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> fileNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fileName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> fileNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fileName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> fileNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fileName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> fileNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'fileName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> fileNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'fileName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> fileNameContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'fileName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> fileNameMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'fileName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> fileNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fileName',
        value: '',
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition>
      fileNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'fileName',
        value: '',
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> fileOriginalEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fileOriginal',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition>
      fileOriginalGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fileOriginal',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition>
      fileOriginalLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fileOriginal',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> fileOriginalBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fileOriginal',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition>
      fileOriginalStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'fileOriginal',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition>
      fileOriginalEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'fileOriginal',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition>
      fileOriginalContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'fileOriginal',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> fileOriginalMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'fileOriginal',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition>
      fileOriginalIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fileOriginal',
        value: '',
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition>
      fileOriginalIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'fileOriginal',
        value: '',
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> linkEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'link',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> linkGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'link',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> linkLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'link',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> linkBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'link',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> linkStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'link',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> linkEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'link',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> linkContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'link',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> linkMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'link',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> linkIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'link',
        value: '',
      ));
    });
  }

  QueryBuilder<Attaments, Attaments, QAfterFilterCondition> linkIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'link',
        value: '',
      ));
    });
  }
}

extension AttamentsQueryObject
    on QueryBuilder<Attaments, Attaments, QFilterCondition> {}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const GetTicketsCreatorSchema = Schema(
  name: r'GetTicketsCreator',
  id: -1720891319031278399,
  properties: {
    r'fullname': PropertySchema(
      id: 0,
      name: r'fullname',
      type: IsarType.string,
    ),
    r'id': PropertySchema(
      id: 1,
      name: r'id',
      type: IsarType.long,
    ),
    r'level': PropertySchema(
      id: 2,
      name: r'level',
      type: IsarType.string,
    ),
    r'path': PropertySchema(
      id: 3,
      name: r'path',
      type: IsarType.string,
    )
  },
  estimateSize: _getTicketsCreatorEstimateSize,
  serialize: _getTicketsCreatorSerialize,
  deserialize: _getTicketsCreatorDeserialize,
  deserializeProp: _getTicketsCreatorDeserializeProp,
);

int _getTicketsCreatorEstimateSize(
  GetTicketsCreator object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.fullname.length * 3;
  bytesCount += 3 + object.level.length * 3;
  bytesCount += 3 + object.path.length * 3;
  return bytesCount;
}

void _getTicketsCreatorSerialize(
  GetTicketsCreator object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.fullname);
  writer.writeLong(offsets[1], object.id);
  writer.writeString(offsets[2], object.level);
  writer.writeString(offsets[3], object.path);
}

GetTicketsCreator _getTicketsCreatorDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = GetTicketsCreator(
    fullname: reader.readStringOrNull(offsets[0]) ?? 'Unknow',
    id: reader.readLongOrNull(offsets[1]) ?? 0,
    level: reader.readStringOrNull(offsets[2]) ?? '',
    path: reader.readStringOrNull(offsets[3]) ?? '',
  );
  return object;
}

P _getTicketsCreatorDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset) ?? 'Unknow') as P;
    case 1:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 2:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 3:
      return (reader.readStringOrNull(offset) ?? '') as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension GetTicketsCreatorQueryFilter
    on QueryBuilder<GetTicketsCreator, GetTicketsCreator, QFilterCondition> {
  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      fullnameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fullname',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      fullnameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fullname',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      fullnameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fullname',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      fullnameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fullname',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      fullnameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'fullname',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      fullnameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'fullname',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      fullnameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'fullname',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      fullnameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'fullname',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      fullnameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fullname',
        value: '',
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      fullnameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'fullname',
        value: '',
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      idEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      idGreaterThan(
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

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      idLessThan(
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

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      idBetween(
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

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      levelEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'level',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      levelGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'level',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      levelLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'level',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      levelBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'level',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      levelStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'level',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      levelEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'level',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      levelContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'level',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      levelMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'level',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      levelIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'level',
        value: '',
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      levelIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'level',
        value: '',
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      pathEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'path',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      pathGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'path',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      pathLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'path',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      pathBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'path',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      pathStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'path',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      pathEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'path',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      pathContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'path',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      pathMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'path',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      pathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'path',
        value: '',
      ));
    });
  }

  QueryBuilder<GetTicketsCreator, GetTicketsCreator, QAfterFilterCondition>
      pathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'path',
        value: '',
      ));
    });
  }
}

extension GetTicketsCreatorQueryObject
    on QueryBuilder<GetTicketsCreator, GetTicketsCreator, QFilterCondition> {}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const GetTicketAssignSchema = Schema(
  name: r'GetTicketAssign',
  id: 880787042407402011,
  properties: {
    r'fullname': PropertySchema(
      id: 0,
      name: r'fullname',
      type: IsarType.string,
    ),
    r'id': PropertySchema(
      id: 1,
      name: r'id',
      type: IsarType.long,
    )
  },
  estimateSize: _getTicketAssignEstimateSize,
  serialize: _getTicketAssignSerialize,
  deserialize: _getTicketAssignDeserialize,
  deserializeProp: _getTicketAssignDeserializeProp,
);

int _getTicketAssignEstimateSize(
  GetTicketAssign object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.fullname.length * 3;
  return bytesCount;
}

void _getTicketAssignSerialize(
  GetTicketAssign object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.fullname);
  writer.writeLong(offsets[1], object.id);
}

GetTicketAssign _getTicketAssignDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = GetTicketAssign(
    fullname: reader.readStringOrNull(offsets[0]) ?? '',
    id: reader.readLongOrNull(offsets[1]) ?? -1,
  );
  return object;
}

P _getTicketAssignDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 1:
      return (reader.readLongOrNull(offset) ?? -1) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension GetTicketAssignQueryFilter
    on QueryBuilder<GetTicketAssign, GetTicketAssign, QFilterCondition> {
  QueryBuilder<GetTicketAssign, GetTicketAssign, QAfterFilterCondition>
      fullnameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fullname',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketAssign, GetTicketAssign, QAfterFilterCondition>
      fullnameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fullname',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketAssign, GetTicketAssign, QAfterFilterCondition>
      fullnameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fullname',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketAssign, GetTicketAssign, QAfterFilterCondition>
      fullnameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fullname',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketAssign, GetTicketAssign, QAfterFilterCondition>
      fullnameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'fullname',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketAssign, GetTicketAssign, QAfterFilterCondition>
      fullnameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'fullname',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketAssign, GetTicketAssign, QAfterFilterCondition>
      fullnameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'fullname',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketAssign, GetTicketAssign, QAfterFilterCondition>
      fullnameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'fullname',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetTicketAssign, GetTicketAssign, QAfterFilterCondition>
      fullnameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fullname',
        value: '',
      ));
    });
  }

  QueryBuilder<GetTicketAssign, GetTicketAssign, QAfterFilterCondition>
      fullnameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'fullname',
        value: '',
      ));
    });
  }

  QueryBuilder<GetTicketAssign, GetTicketAssign, QAfterFilterCondition>
      idEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<GetTicketAssign, GetTicketAssign, QAfterFilterCondition>
      idGreaterThan(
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

  QueryBuilder<GetTicketAssign, GetTicketAssign, QAfterFilterCondition>
      idLessThan(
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

  QueryBuilder<GetTicketAssign, GetTicketAssign, QAfterFilterCondition>
      idBetween(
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
}

extension GetTicketAssignQueryObject
    on QueryBuilder<GetTicketAssign, GetTicketAssign, QFilterCondition> {}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const TicketLinkSchema = Schema(
  name: r'TicketLink',
  id: -2716124368315484063,
  properties: {
    r'getListTicketLink': PropertySchema(
      id: 0,
      name: r'getListTicketLink',
      type: IsarType.objectList,
      target: r'GetListTicketLink',
    )
  },
  estimateSize: _ticketLinkEstimateSize,
  serialize: _ticketLinkSerialize,
  deserialize: _ticketLinkDeserialize,
  deserializeProp: _ticketLinkDeserializeProp,
);

int _ticketLinkEstimateSize(
  TicketLink object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.getListTicketLink.length * 3;
  {
    final offsets = allOffsets[GetListTicketLink]!;
    for (var i = 0; i < object.getListTicketLink.length; i++) {
      final value = object.getListTicketLink[i];
      bytesCount +=
          GetListTicketLinkSchema.estimateSize(value, offsets, allOffsets);
    }
  }
  return bytesCount;
}

void _ticketLinkSerialize(
  TicketLink object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeObjectList<GetListTicketLink>(
    offsets[0],
    allOffsets,
    GetListTicketLinkSchema.serialize,
    object.getListTicketLink,
  );
}

TicketLink _ticketLinkDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = TicketLink(
    getListTicketLink: reader.readObjectList<GetListTicketLink>(
          offsets[0],
          GetListTicketLinkSchema.deserialize,
          allOffsets,
          GetListTicketLink(),
        ) ??
        const [],
  );
  return object;
}

P _ticketLinkDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readObjectList<GetListTicketLink>(
            offset,
            GetListTicketLinkSchema.deserialize,
            allOffsets,
            GetListTicketLink(),
          ) ??
          const []) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension TicketLinkQueryFilter
    on QueryBuilder<TicketLink, TicketLink, QFilterCondition> {
  QueryBuilder<TicketLink, TicketLink, QAfterFilterCondition>
      getListTicketLinkLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'getListTicketLink',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<TicketLink, TicketLink, QAfterFilterCondition>
      getListTicketLinkIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'getListTicketLink',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<TicketLink, TicketLink, QAfterFilterCondition>
      getListTicketLinkIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'getListTicketLink',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<TicketLink, TicketLink, QAfterFilterCondition>
      getListTicketLinkLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'getListTicketLink',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<TicketLink, TicketLink, QAfterFilterCondition>
      getListTicketLinkLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'getListTicketLink',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<TicketLink, TicketLink, QAfterFilterCondition>
      getListTicketLinkLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'getListTicketLink',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }
}

extension TicketLinkQueryObject
    on QueryBuilder<TicketLink, TicketLink, QFilterCondition> {
  QueryBuilder<TicketLink, TicketLink, QAfterFilterCondition>
      getListTicketLinkElement(FilterQuery<GetListTicketLink> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'getListTicketLink');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const AssigneeSchema = Schema(
  name: r'Assignee',
  id: -864792332117809034,
  properties: {
    r'id': PropertySchema(
      id: 0,
      name: r'id',
      type: IsarType.long,
    ),
    r'nameAssign': PropertySchema(
      id: 1,
      name: r'nameAssign',
      type: IsarType.string,
    )
  },
  estimateSize: _assigneeEstimateSize,
  serialize: _assigneeSerialize,
  deserialize: _assigneeDeserialize,
  deserializeProp: _assigneeDeserializeProp,
);

int _assigneeEstimateSize(
  Assignee object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.nameAssign.length * 3;
  return bytesCount;
}

void _assigneeSerialize(
  Assignee object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.id);
  writer.writeString(offsets[1], object.nameAssign);
}

Assignee _assigneeDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Assignee(
    id: reader.readLongOrNull(offsets[0]) ?? -1,
    nameAssign: reader.readStringOrNull(offsets[1]) ?? '',
  );
  return object;
}

P _assigneeDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset) ?? -1) as P;
    case 1:
      return (reader.readStringOrNull(offset) ?? '') as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension AssigneeQueryFilter
    on QueryBuilder<Assignee, Assignee, QFilterCondition> {
  QueryBuilder<Assignee, Assignee, QAfterFilterCondition> idEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<Assignee, Assignee, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<Assignee, Assignee, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<Assignee, Assignee, QAfterFilterCondition> idBetween(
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

  QueryBuilder<Assignee, Assignee, QAfterFilterCondition> nameAssignEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'nameAssign',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Assignee, Assignee, QAfterFilterCondition> nameAssignGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'nameAssign',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Assignee, Assignee, QAfterFilterCondition> nameAssignLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'nameAssign',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Assignee, Assignee, QAfterFilterCondition> nameAssignBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'nameAssign',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Assignee, Assignee, QAfterFilterCondition> nameAssignStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'nameAssign',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Assignee, Assignee, QAfterFilterCondition> nameAssignEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'nameAssign',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Assignee, Assignee, QAfterFilterCondition> nameAssignContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'nameAssign',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Assignee, Assignee, QAfterFilterCondition> nameAssignMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'nameAssign',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Assignee, Assignee, QAfterFilterCondition> nameAssignIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'nameAssign',
        value: '',
      ));
    });
  }

  QueryBuilder<Assignee, Assignee, QAfterFilterCondition>
      nameAssignIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'nameAssign',
        value: '',
      ));
    });
  }
}

extension AssigneeQueryObject
    on QueryBuilder<Assignee, Assignee, QFilterCondition> {}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const GetListTicketLinkSchema = Schema(
  name: r'GetListTicketLink',
  id: -5804702336924960096,
  properties: {
    r'assignAgent': PropertySchema(
      id: 0,
      name: r'assignAgent',
      type: IsarType.long,
    ),
    r'assignee': PropertySchema(
      id: 1,
      name: r'assignee',
      type: IsarType.object,
      target: r'Assignee',
    ),
    r'channel': PropertySchema(
      id: 2,
      name: r'channel',
      type: IsarType.string,
    ),
    r'datecreate': PropertySchema(
      id: 3,
      name: r'datecreate',
      type: IsarType.long,
    ),
    r'getTicketsComment': PropertySchema(
      id: 4,
      name: r'getTicketsComment',
      type: IsarType.object,
      target: r'GetTicketsComment',
    ),
    r'id': PropertySchema(
      id: 5,
      name: r'id',
      type: IsarType.long,
    ),
    r'priority': PropertySchema(
      id: 6,
      name: r'priority',
      type: IsarType.long,
    ),
    r'requesterInfo': PropertySchema(
      id: 7,
      name: r'requesterInfo',
      type: IsarType.object,
      target: r'RequesterInfo',
    ),
    r'status': PropertySchema(
      id: 8,
      name: r'status',
      type: IsarType.string,
    ),
    r'stringCategory': PropertySchema(
      id: 9,
      name: r'stringCategory',
      type: IsarType.string,
    ),
    r'ticketId': PropertySchema(
      id: 10,
      name: r'ticketId',
      type: IsarType.string,
    ),
    r'title': PropertySchema(
      id: 11,
      name: r'title',
      type: IsarType.string,
    ),
    r'types': PropertySchema(
      id: 12,
      name: r'types',
      type: IsarType.stringList,
    )
  },
  estimateSize: _getListTicketLinkEstimateSize,
  serialize: _getListTicketLinkSerialize,
  deserialize: _getListTicketLinkDeserialize,
  deserializeProp: _getListTicketLinkDeserializeProp,
);

int _getListTicketLinkEstimateSize(
  GetListTicketLink object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 +
      AssigneeSchema.estimateSize(
          object.assignee, allOffsets[Assignee]!, allOffsets);
  bytesCount += 3 + object.channel.length * 3;
  bytesCount += 3 +
      GetTicketsCommentSchema.estimateSize(
          object.getTicketsComment, allOffsets[GetTicketsComment]!, allOffsets);
  bytesCount += 3 +
      RequesterInfoSchema.estimateSize(
          object.requesterInfo, allOffsets[RequesterInfo]!, allOffsets);
  bytesCount += 3 + object.status.length * 3;
  bytesCount += 3 + object.stringCategory.length * 3;
  bytesCount += 3 + object.ticketId.length * 3;
  bytesCount += 3 + object.title.length * 3;
  bytesCount += 3 + object.types.length * 3;
  {
    for (var i = 0; i < object.types.length; i++) {
      final value = object.types[i];
      bytesCount += value.length * 3;
    }
  }
  return bytesCount;
}

void _getListTicketLinkSerialize(
  GetListTicketLink object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.assignAgent);
  writer.writeObject<Assignee>(
    offsets[1],
    allOffsets,
    AssigneeSchema.serialize,
    object.assignee,
  );
  writer.writeString(offsets[2], object.channel);
  writer.writeLong(offsets[3], object.datecreate);
  writer.writeObject<GetTicketsComment>(
    offsets[4],
    allOffsets,
    GetTicketsCommentSchema.serialize,
    object.getTicketsComment,
  );
  writer.writeLong(offsets[5], object.id);
  writer.writeLong(offsets[6], object.priority);
  writer.writeObject<RequesterInfo>(
    offsets[7],
    allOffsets,
    RequesterInfoSchema.serialize,
    object.requesterInfo,
  );
  writer.writeString(offsets[8], object.status);
  writer.writeString(offsets[9], object.stringCategory);
  writer.writeString(offsets[10], object.ticketId);
  writer.writeString(offsets[11], object.title);
  writer.writeStringList(offsets[12], object.types);
}

GetListTicketLink _getListTicketLinkDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = GetListTicketLink(
    assignAgent: reader.readLongOrNull(offsets[0]) ?? 0,
    assignee: reader.readObjectOrNull<Assignee>(
          offsets[1],
          AssigneeSchema.deserialize,
          allOffsets,
        ) ??
        const Assignee.empty(),
    channel: reader.readStringOrNull(offsets[2]) ?? '',
    datecreate: reader.readLongOrNull(offsets[3]) ?? 0,
    getTicketsComment: reader.readObjectOrNull<GetTicketsComment>(
          offsets[4],
          GetTicketsCommentSchema.deserialize,
          allOffsets,
        ) ??
        const GetTicketsComment.empty(),
    id: reader.readLongOrNull(offsets[5]) ?? 0,
    priority: reader.readLongOrNull(offsets[6]) ?? -1,
    requesterInfo: reader.readObjectOrNull<RequesterInfo>(
          offsets[7],
          RequesterInfoSchema.deserialize,
          allOffsets,
        ) ??
        const RequesterInfo.empty(),
    status: reader.readStringOrNull(offsets[8]) ?? '',
    stringCategory: reader.readStringOrNull(offsets[9]) ?? '',
    ticketId: reader.readStringOrNull(offsets[10]) ?? '',
    title: reader.readStringOrNull(offsets[11]) ?? '',
    types: reader.readStringList(offsets[12]) ?? const [],
  );
  return object;
}

P _getListTicketLinkDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 1:
      return (reader.readObjectOrNull<Assignee>(
            offset,
            AssigneeSchema.deserialize,
            allOffsets,
          ) ??
          const Assignee.empty()) as P;
    case 2:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 3:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 4:
      return (reader.readObjectOrNull<GetTicketsComment>(
            offset,
            GetTicketsCommentSchema.deserialize,
            allOffsets,
          ) ??
          const GetTicketsComment.empty()) as P;
    case 5:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 6:
      return (reader.readLongOrNull(offset) ?? -1) as P;
    case 7:
      return (reader.readObjectOrNull<RequesterInfo>(
            offset,
            RequesterInfoSchema.deserialize,
            allOffsets,
          ) ??
          const RequesterInfo.empty()) as P;
    case 8:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 9:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 10:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 11:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 12:
      return (reader.readStringList(offset) ?? const []) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension GetListTicketLinkQueryFilter
    on QueryBuilder<GetListTicketLink, GetListTicketLink, QFilterCondition> {
  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      assignAgentEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'assignAgent',
        value: value,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      assignAgentGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'assignAgent',
        value: value,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      assignAgentLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'assignAgent',
        value: value,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      assignAgentBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'assignAgent',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      channelEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'channel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      channelGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'channel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      channelLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'channel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      channelBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'channel',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      channelStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'channel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      channelEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'channel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      channelContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'channel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      channelMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'channel',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      channelIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'channel',
        value: '',
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      channelIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'channel',
        value: '',
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      datecreateEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'datecreate',
        value: value,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      datecreateGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'datecreate',
        value: value,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      datecreateLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'datecreate',
        value: value,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      datecreateBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'datecreate',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      idEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      idGreaterThan(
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

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      idLessThan(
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

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      idBetween(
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

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      priorityEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'priority',
        value: value,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      priorityGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'priority',
        value: value,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      priorityLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'priority',
        value: value,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      priorityBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'priority',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      statusEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      statusGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      statusLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      statusBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'status',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      statusStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      statusEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      statusContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      statusMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'status',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      statusIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'status',
        value: '',
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      statusIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'status',
        value: '',
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      stringCategoryEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'stringCategory',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      stringCategoryGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'stringCategory',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      stringCategoryLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'stringCategory',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      stringCategoryBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'stringCategory',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      stringCategoryStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'stringCategory',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      stringCategoryEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'stringCategory',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      stringCategoryContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'stringCategory',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      stringCategoryMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'stringCategory',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      stringCategoryIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'stringCategory',
        value: '',
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      stringCategoryIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'stringCategory',
        value: '',
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      ticketIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'ticketId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      ticketIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'ticketId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      ticketIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'ticketId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      ticketIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'ticketId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      ticketIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'ticketId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      ticketIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'ticketId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      ticketIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'ticketId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      ticketIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'ticketId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      ticketIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'ticketId',
        value: '',
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      ticketIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'ticketId',
        value: '',
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      titleEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      titleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      titleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      titleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'title',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      titleStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      titleEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      titleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      titleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'title',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      titleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'title',
        value: '',
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      titleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'title',
        value: '',
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      typesElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'types',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      typesElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'types',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      typesElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'types',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      typesElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'types',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      typesElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'types',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      typesElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'types',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      typesElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'types',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      typesElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'types',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      typesElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'types',
        value: '',
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      typesElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'types',
        value: '',
      ));
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      typesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'types',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      typesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'types',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      typesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'types',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      typesLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'types',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      typesLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'types',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      typesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'types',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }
}

extension GetListTicketLinkQueryObject
    on QueryBuilder<GetListTicketLink, GetListTicketLink, QFilterCondition> {
  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      assignee(FilterQuery<Assignee> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'assignee');
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      getTicketsComment(FilterQuery<GetTicketsComment> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'getTicketsComment');
    });
  }

  QueryBuilder<GetListTicketLink, GetListTicketLink, QAfterFilterCondition>
      requesterInfo(FilterQuery<RequesterInfo> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'requesterInfo');
    });
  }
}
