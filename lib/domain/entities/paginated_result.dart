import 'package:equatable/equatable.dart';

class PaginatedResult<T> extends Equatable {
  const PaginatedResult({
    required this.items,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<T> items;
  final int total;
  final int skip;
  final int limit;

  bool get hasMore => (skip + limit) < total;
  int get currentPage => (skip / limit).floor();
  int get totalPages => (total / limit).ceil();

  @override
  List<Object?> get props => [items, total, skip, limit];
}
