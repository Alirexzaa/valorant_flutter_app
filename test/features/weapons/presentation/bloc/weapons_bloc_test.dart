import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// ... سایر importها

class MockWeaponsRepository extends Mock implements WeaponsRepository {}

void main() {
  late WeaponsBloc weaponsBloc;
  late MockWeaponsRepository mockRepository;

  setUp(() {
    mockRepository = MockWeaponsRepository();
    weaponsBloc = WeaponsBloc(repository: mockRepository);
  });

  blocTest<WeaponsBloc, WeaponsState>(
    'emit [Loading, Loaded] when data is fetched successfully',
    build: () {
      when(() => mockRepository.getWeapons())
          .thenAnswer((_) async => [/* داده‌های تست */]);
      return weaponsBloc;
    },
    act: (bloc) => bloc.add(LoadWeaponsEvent()),
    expect: () => [
      WeaponsLoading(),
      WeaponsLoaded(weapons: [/* داده‌های مورد انتظار */]),
    ],
  );
}
