// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pagination.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Meta _$MetaFromJson(Map<String, dynamic> json) => _Meta(
  currentPage: (json['current_page'] as num?)?.toInt(),
  from: (json['from'] as num?)?.toInt(),
  lastPage: (json['last_page'] as num?)?.toInt(),
  perPage: (json['per_page'] as num?)?.toInt(),
  to: (json['to'] as num?)?.toInt(),
  total: (json['total'] as num?)?.toInt(),
);

Map<String, dynamic> _$MetaToJson(_Meta instance) => <String, dynamic>{
  'current_page': ?instance.currentPage,
  'from': ?instance.from,
  'last_page': ?instance.lastPage,
  'per_page': ?instance.perPage,
  'to': ?instance.to,
  'total': ?instance.total,
};

_Links _$LinksFromJson(Map<String, dynamic> json) => _Links(
  first: json['first'] as String?,
  last: json['last'] as String?,
  next: json['next'] as String?,
  prev: json['prev'] as String?,
);

Map<String, dynamic> _$LinksToJson(_Links instance) => <String, dynamic>{
  'first': ?instance.first,
  'last': ?instance.last,
  'next': ?instance.next,
  'prev': ?instance.prev,
};
