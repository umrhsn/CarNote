import 'package:car_note/src/core/errors/failures.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

abstract class UseCase<TypeParam, Params> {
  Future<Either<Failure, TypeParam>> call(Params params);
}

class NoParams extends Equatable {
  @override
  List<Object?> get props => [];
}
