import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    required this.title,
    required this.description,
    required this.category,
    required this.startedAt,
    this.endedAt,
    this.id,
    this.categoryDisplay = '',
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String description;

  final String category;
  @JsonKey(defaultValue: '', includeToJson: false)
  final String categoryDisplay;
  final int startedAt;

  final int? endedAt;
  @JsonKey(defaultValue: 0, includeToJson: false)
  final int starCount;
  @JsonKey(defaultValue: false, includeToJson: false)
  final bool isStarred;
  @JsonKey(defaultValue: '', includeToJson: false)
  final String starredByNames;

  String get period => '$startedAt - ${endedAt ?? 'Present'}';

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
