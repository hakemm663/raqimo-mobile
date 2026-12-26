import '../../../../core/presentation/form_submission_state.dart';
import '../../domain/entities/product.dart';

sealed class ProductsState {
  const ProductsState();
}

class ProductsInitial extends ProductsState {
  const ProductsInitial();
}

class ProductsLoading extends ProductsState {
  const ProductsLoading();
}

class ProductsLoaded extends ProductsState {
  const ProductsLoaded({
    required this.products,
    required this.insights,
    required this.totalCount,
    this.submission = const FormIdle(),
  });

  final List<Product> products;
  final ProductInsights insights;

  /// True total from the server pagination header — may exceed [products.length]
  /// when there are more pages. Use this for the "All (N)" chip label.
  final int totalCount;

  /// Tracks an in-flight create / update / delete so the UI can show a
  /// spinner without replacing the whole list with a loading skeleton.
  final FormSubmissionState submission;

  ProductsLoaded copyWith({
    List<Product>? products,
    ProductInsights? insights,
    int? totalCount,
    FormSubmissionState? submission,
  }) =>
      ProductsLoaded(
        products: products ?? this.products,
        insights: insights ?? this.insights,
        totalCount: totalCount ?? this.totalCount,
        submission: submission ?? this.submission,
      );
}

/// No products found (empty list from backend).
class ProductsEmpty extends ProductsState {
  const ProductsEmpty();
}

/// Network was unavailable during load.
class ProductsOffline extends ProductsState {
  const ProductsOffline();
}

class ProductsError extends ProductsState {
  const ProductsError(this.message);
  final String message;
}
