class PaginatedResult<T> {
  final List<T> items;
  final int pageNumber;
  final int totalPage;
  final int totalCount;

  PaginatedResult({
    required this.items,
    required this.pageNumber,
    required this.totalPage,
    required this.totalCount,
  });

  factory PaginatedResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    return PaginatedResult<T>(
      items: (json['items'] as List<dynamic>?)
              ?.map((item) => fromJsonT(item as Map<String, dynamic>))
              .toList() ??
          [],
      pageNumber: json['pageNumber'] as int? ?? 1,
      totalPage: json['totalPage'] as int? ?? 1,
      totalCount: json['totalCount'] as int? ?? 0,
    );
  }
}
