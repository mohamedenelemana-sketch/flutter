import 'package:equatable/equatable.dart';

import '../../domain/entities/app_user.dart';

class HomeState extends Equatable {
  const HomeState({this.user, this.errorMessage});

  final AppUser? user;
  final String? errorMessage;

  @override
  List<Object?> get props => [user, errorMessage];
}
