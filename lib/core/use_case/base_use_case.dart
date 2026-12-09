/// Contract for use cases that take no input.
///
/// [Output] is the method's *full* return type, not the value inside it — an
/// async use case mixes in `BaseUseCase<Future<Foo>>`, a streaming one
/// `BaseUseCase<Stream<Foo>>`, a synchronous one `BaseUseCase<Foo>`.
mixin BaseUseCase<Output> {
  /// Execute the use case.
  Output execute();
}

/// Contract for use cases that require an input parameter.
///
/// [Output] is the method's *full* return type — see [BaseUseCase].
mixin BaseUseCaseWithParams<Output, Params> {
  /// Execute the use case with the given [params].
  Output execute(Params params);
}
