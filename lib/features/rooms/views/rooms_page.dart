import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tes/features/rooms/viewmodels/rooms_view_model.dart';
import 'package:tes/shared/services/locator.dart';

class RoomsPage extends StatelessWidget {
  const RoomsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RoomsViewModel(getIt())..loadRooms(),
      child: const _RoomsView(),
    );
  }
}

class _RoomsView extends StatelessWidget {
  const _RoomsView();

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<RoomsViewModel>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Kamar')),
      body: Builder(
        builder: (context) {
          if (vm.loading)
            return const Center(child: CircularProgressIndicator());

          if (vm.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Terjadi kesalahan: ${vm.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: vm.loadRooms,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (vm.rooms.isEmpty)
            return const Center(child: Text('Belum ada kamar.'));

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: vm.rooms.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final room = vm.rooms[index];
              return Card(
                child: ListTile(
                  leading: SizedBox(
                    width: 64,
                    child: Image.asset(room.image, fit: BoxFit.cover),
                  ),
                  title: Text(room.title),
                  subtitle: Text(room.description),
                  trailing: Text('Rp ${room.price.toStringAsFixed(0)}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
