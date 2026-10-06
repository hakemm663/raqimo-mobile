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
    this.submission = const FormIdle(),
  });

  final List<Product> products;
  final ProductInsights insights;

  /// Tracks an in-flight create / update / delete so the UI can show a
  /// spinner without replacing the whole list with a loading skeleton.
  final FormSubmissionState submission;

  ProductsLoaded copyWith({
    List<Product>? products,
    ProductInsights? insights,
    FormSubmissionState? submission,
  }) =>
      ProductsLoaded(
        products: products ?? this.products,
        insights: insights ?? this.insights,
        submission: submission ?? this.submission,
      );
}

class ProductsError extends ProductsState {
  const ProductsError(this.message);
  final String message;
}
