class ErrorModel {
  final String? error;
  final dynamic data;
  ErrorModel({
    this.error='Something Unexpected Happened.',
    required this.data,
  });
}
