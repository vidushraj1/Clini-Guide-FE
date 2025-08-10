class ApiResponseModel<T> {
  final bool success;
  final String message;
  final T? data;

  ApiResponseModel({required this.success, required this.message, this.data});

  factory ApiResponseModel.fromJson(Map<String, dynamic> json, T Function(dynamic json)? fromJsonT) {
    final bool successStatus = json['success'] as bool? ?? false;
    final String responseMessage = json['message'] as String? ?? (successStatus ? 'Operation successful' : 'An unknown error occurred');
    T? responseData;

    if (json.containsKey('data') && json['data'] != null) {
      if (fromJsonT != null) {
        try {
          responseData = fromJsonT(json['data']);
        } catch (e) {
          print("Error parsing nested data using fromJsonT in ApiResponseModel: $e");
          responseData = null;
        }
      } else {
        try {
          responseData = json['data'] as T?;
        } catch (e) {
          print("Warning: Direct cast failed for 'data' field in ApiResponseModel. Expected type $T, got ${json['data'].runtimeType}. Data: ${json['data']}");
          responseData = null;
        }
      }
    } else {
      responseData = null;
    }

    return ApiResponseModel(
      success: successStatus,
      message: responseMessage,
      data: responseData,
    );
  }
}