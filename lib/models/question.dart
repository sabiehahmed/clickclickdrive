import 'package:json_annotation/json_annotation.dart';

part 'question.g.dart';

@JsonSerializable()
class QuestionOption {
  final String name;
  final String text;
  final bool correct;

  QuestionOption({
    required this.name,
    required this.text,
    required this.correct,
  });

  factory QuestionOption.fromJson(Map<String, dynamic> json) =>
      _$QuestionOptionFromJson(json);
  Map<String, dynamic> toJson() => _$QuestionOptionToJson(this);
}

@JsonSerializable()
class Question {
  @JsonKey(name: '_id')
  final String id;
  final String number;
  final String text;
  final String? image;
  final String? video;
  final String? comment;
  @JsonKey(defaultValue: [])
  final List<QuestionOption> options;
  @JsonKey(defaultValue: [])
  final List<String> categories;
  final int points;

  Question({
    required this.id,
    required this.number,
    required this.text,
    this.image,
    this.video,
    this.comment,
    required this.options,
    required this.categories,
    required this.points,
  });

  factory Question.fromJson(Map<String, dynamic> json) =>
      _$QuestionFromJson(json);
  Map<String, dynamic> toJson() => _$QuestionToJson(this);
}
