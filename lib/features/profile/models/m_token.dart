class TokenModel {
  final String token;
  final String refreshToken;

  TokenModel({required this.token, required this.refreshToken});

  factory TokenModel.fromJson(Map<String, dynamic> json) {
    final access = json['accessToken'] ??
        json['token'] ??
        json['access_token'] ??
        '';
    final refresh = json['refreshToken'] ??
        json['refresh_token'] ??
        '';
    return TokenModel(token: access, refreshToken: refresh);
  }
}
