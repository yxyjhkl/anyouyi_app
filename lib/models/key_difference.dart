class KeyDifference {
  final String dimension;
  final String detail;

  KeyDifference({required this.dimension, required this.detail});

  factory KeyDifference.fromJson(Map<String, dynamic> json) {
    return KeyDifference(
      dimension: (json['dimension'] as String?) ?? '',
      detail: (json['detail'] as String?) ?? '',
    );
  }
}
