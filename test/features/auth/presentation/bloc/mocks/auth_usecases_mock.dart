import 'package:mocktail/mocktail.dart';
import 'package:new_block/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:new_block/features/auth/domain/usecases/sign_up_usecase.dart';
import 'package:new_block/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:new_block/features/auth/domain/usecases/watch_auth_state_usecase.dart';

class SignInUseCaseMock extends Mock implements SignInUseCase {}

class SignUpUseCaseMock extends Mock implements SignUpUseCase {}

class SignOutUseCaseMock extends Mock implements SignOutUseCase {}

class WatchAuthStateUseCaseMock extends Mock implements WatchAuthStateUseCase {}
