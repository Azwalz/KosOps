import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tes/data/repositories/room_repository.dart';
import 'package:tes/features/rooms/models/room.dart';
import 'package:tes/features/rooms/viewmodels/rooms_view_model.dart';

class MockRoomRepository extends Mock implements RoomRepository {}

void main() {
  late MockRoomRepository mockRepository;
  late RoomsViewModel viewModel;

  final sampleRooms = [
    Room(
      id: 'r1',
      title: 'Kamar Test',
      description: 'Deskripsi',
      image: 'assets/kamar_kost/room1.jpg',
      price: 100000,
    ),
  ];

  setUp(() {
    mockRepository = MockRoomRepository();
    viewModel = RoomsViewModel(mockRepository);
  });

  test(
    'loadRooms success: sets loading, updates rooms and clears error',
    () async {
      when(
        () => mockRepository.getRooms(),
      ).thenAnswer((_) async => sampleRooms);

      final future = viewModel.loadRooms();

      expect(viewModel.loading, isTrue);

      await future;

      expect(viewModel.loading, isFalse);
      expect(viewModel.error, isNull);
      expect(viewModel.rooms, equals(sampleRooms));

      verify(() => mockRepository.getRooms()).called(1);
    },
  );

  test('loadRooms failure: sets error and leaves rooms empty', () async {
    when(
      () => mockRepository.getRooms(),
    ).thenAnswer((_) async => throw Exception('Network error'));

    await viewModel.loadRooms();

    expect(viewModel.loading, isFalse);
    expect(viewModel.rooms, isEmpty);
    expect(viewModel.error, isNotNull);

    verify(() => mockRepository.getRooms()).called(1);
  });
}
