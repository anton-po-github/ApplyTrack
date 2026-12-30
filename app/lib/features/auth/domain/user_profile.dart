import 'package:apply_track/core/api/json_fields.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_profile.freezed.dart';

/// freezed writes `copyWith`, `==` and `hashCode`.
/// JSON is read by hand: a bad shape must throw FormatException.
@Freezed(fromJson: false, toJson: false)
@immutable
final class UserProfile with _$UserProfile {
  const new({required this.id, required this.email, required this.displayName});

  factory fromJson(Map<String, Object?> json) => UserProfile(
    id: json.requireString('id'),
    email: json.requireString('email'),
    displayName: json.requireString('displayName'),
  );

  final String id;
  final String email;
  final String displayName;

  /// Never print the email or the name: they are personal data.
  @override
  String toString() => 'UserProfile(id: $id)';
}
