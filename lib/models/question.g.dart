// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'question.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuestionOption _$QuestionOptionFromJson(Map<String, dynamic> json) =>
    QuestionOption(
      name: json['name'] as String,
      text: json['text'] as String,
      correct: json['correct'] as bool,
    );

Map<String, dynamic> _$QuestionOptionToJson(QuestionOption instance) =>
    <String, dynamic>{
      'name': instance.name,
      'text': instance.text,
      'correct': instance.correct,
    };

Question _$QuestionFromJson(Map<String, dynamic> json) => Question(
  id: json['_id'] as String,
  number: json['number'] as String,
  text: json['text'] as String,
  image: json['image'] as String?,
  video: json['video'] as String?,
  comment: json['comment'] as String?,
  options:
      (json['options'] as List<dynamic>?)
          ?.map((e) => QuestionOption.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  categories:
      (json['categories'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      [],
  points: (json['points'] as num).toInt(),
);

Map<String, dynamic> _$QuestionToJson(Question instance) => <String, dynamic>{
  '_id': instance.id,
  'number': instance.number,
  'text': instance.text,
  'image': instance.image,
  'video': instance.video,
  'comment': instance.comment,
  'options': instance.options,
  'categories': instance.categories,
  'points': instance.points,
};
