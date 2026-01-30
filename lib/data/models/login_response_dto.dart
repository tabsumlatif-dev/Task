import 'user_dto.dart';
import 'package:json_annotation/json_annotation.dart';

part 'login_response_dto.g.dart';

@JsonSerializable()
class LoginResponseDto {
  const LoginResponseDto({
    required this.id,
    required this.username,
    required this.accessToken,
    this.refreshToken,
    this.email,
    this.firstName,
    this.lastName,
    this.gender,
    this.image,
  });

  final int id;
  final String username;
  @JsonKey(name: 'accessToken')
  final String accessToken;
  @JsonKey(name: 'refreshToken')
  final String? refreshToken;
  final String? email;
  @JsonKey(name: 'firstName')
  final String? firstName;
  @JsonKey(name: 'lastName')
  final String? lastName;
  final String? gender;
  final String? image;

  factory LoginResponseDto.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseDtoFromJson(json);
  Map<String, dynamic> toJson() => _$LoginResponseDtoToJson(this);

  // Convert to UserDto for domain layer
  UserDto toUserDto() {
    return UserDto(
      id: id,
      username: username,
      email: email,
      firstName: firstName,
      lastName: lastName,
      image: image,
    );
  }

  // Get token (accessToken)
  String get token => accessToken;
}
