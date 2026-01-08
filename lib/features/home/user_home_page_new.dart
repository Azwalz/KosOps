import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tes/app/app_routes.dart';
import 'package:tes/features/home/bloc/user_home_bloc.dart';
import 'package:tes/features/home/widgets/announcement_widget_new.dart';
import 'package:tes/features/home/widgets/bill_summary_card_new.dart';
import 'package:tes/features/home/widgets/room_card_new.dart';
import 'package:tes/shared/models/bill.dart';
import 'package:tes/shared/models/room.dart';
import 'package:tes/shared/services/auth_service.dart';
import 'package:tes/shared/services/locator.dart';
import 'package:tes/shared/widgets/app_drawer.dart';

class UserHomePage extends StatelessWidget {
  const UserHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<UserHomeBloc>()..add(const UserHomeEvent.loadData()),
      child: const UserHomeView(),
    );
  }
}

class UserHomeView extends StatefulWidget {
  const UserHomeView({super.key});

  @override
  State<UserHomeView> createState() => _UserHomeViewState();
}

class _UserHomeViewState extends State<UserHomeView> {
  String _selectedStatus = 'Semua';

  @override
  Widget build(BuildContext context) {
    final authService = getIt<AuthService>();
    final userName =
        authService.currentUser?.fullName ??
        authService.currentUser?.username ??
        'User';
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        toolbarHeight: 100,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.primary,
                colorScheme.primary.withOpacity(0.8),
              ],
            ),
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(30),
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Selamat Datang,',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onPrimary.withOpacity(0.8),
              ),
            ),
            Text(
              userName,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.notification),
            icon: const Icon(Icons.notifications_outlined),
            color: colorScheme.onPrimary,
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: BlocBuilder<UserHomeBloc, UserHomeState>(
        builder: (context, state) {
          return state.when(
            initial: () => const Center(child: CircularProgressIndicator()),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (message) => Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 48,
                      color: colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Terjadi Kesalahan',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: colorScheme.error,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        context.read<UserHomeBloc>().add(
                          const UserHomeEvent.loadData(),
                        );
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            ),
            loaded:
                (isTenant, latestAnnouncement, userRoom, latestBill, allRooms) {
                  return RefreshIndicator(
                    onRefresh: () async {
                      context.read<UserHomeBloc>().add(
                        const UserHomeEvent.loadData(),
                      );
                    },
                    child: Stack(
                      children: [
                        ListView(
                          padding: const EdgeInsets.all(16.0),
                          children: [
                            if (latestAnnouncement != null)
                              AnnouncementWidget(
                                latestAnnouncement: latestAnnouncement,
                              ),
                            if (isTenant)
                              _buildTenantContent(context, userRoom, latestBill)
                            else
                              _buildGuestContent(allRooms),
                            const SizedBox(height: 80),
                          ],
                        ),
                        if (isTenant)
                          Positioned(
                            bottom: 16,
                            right: 16,
                            child: FloatingActionButton.extended(
                              onPressed: () {
                                const adminId = '_THE_ADMIN_UID_';
                                context.go(
                                  '${AppRoutes.chat}/$adminId',
                                  extra: {'username': 'Admin'},
                                );
                              },
                              backgroundColor: colorScheme.primary,
                              icon: const Icon(Icons.chat_bubble_outline),
                              label: const Text('Hubungi Admin'),
                            ),
                          ),
                      ],
                    ),
                  );
                },
          );
        },
      ),
    );
  }

  Widget _buildTenantContent(
    BuildContext context,
    Room? userRoom,
    Bill? latestBill,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    if (userRoom == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.home_outlined, size: 48, color: colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                'Kamar tidak ditemukan',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Silakan hubungi admin untuk informasi lebih lanjut',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }

    final bool canPay =
        latestBill != null && latestBill.status == 'Belum Dibayar';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildQuickAction(
                context,
                icon: Icons.qr_code_scanner,
                label: 'Scan Hadir',
                onTap: () => context.push(AppRoutes.scanActivity),
              ),
              _buildQuickAction(
                context,
                icon: Icons.payment,
                label: 'Bayar Tagihan',
                onTap: canPay ? () => context.push(AppRoutes.userBills) : null,
              ),
              _buildQuickAction(
                context,
                icon: Icons.report_problem_outlined,
                label: 'Lapor Masalah',
                onTap: () => context.push(AppRoutes.reportIssue),
              ),
            ],
          ),
        ),
        const Divider(height: 32),
        Text(
          'Kamar Anda',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ).animate().fade().slideX(begin: -0.2, end: 0),
        const SizedBox(height: 8),
        RoomCard(room: userRoom),
        const SizedBox(height: 24),
        Text(
          'Tagihan Terakhir',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ).animate().fade().slideX(begin: -0.2, end: 0),
        const SizedBox(height: 8),
        BillSummaryCard(latestBill: latestBill),
      ],
    );
  }

  Widget _buildQuickAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    VoidCallback? onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final bool isEnabled = onTap != null;

    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: isEnabled ? colorScheme.surface : Colors.grey[200],
            borderRadius: BorderRadius.circular(16),
            elevation: isEnabled ? 2 : 0,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onTap,
              child: Container(
                width: 64,
                height: 64,
                padding: const EdgeInsets.all(16),
                child: Icon(
                  icon,
                  color: isEnabled ? colorScheme.primary : Colors.grey,
                  size: 32,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: isEnabled ? colorScheme.onBackground : Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildGuestContent(List<Room> allRooms) {
    final filteredRooms = _selectedStatus == 'Semua'
        ? allRooms
        : allRooms.where((r) => r.status == _selectedStatus).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Daftar Kamar Tersedia',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ).animate().fade().slideX(begin: -0.2, end: 0),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            children: ['Semua', 'Kosong', 'Booked', 'Dihuni'].map((status) {
              final isSelected = _selectedStatus == status;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(status),
                  selected: isSelected,
                  onSelected: (isSelected) {
                    if (isSelected) setState(() => _selectedStatus = status);
                  },
                  backgroundColor: Colors.transparent,
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(
                              context,
                            ).colorScheme.outline.withOpacity(0.5),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ).animate().fade(delay: 200.ms).slideX(begin: -0.2, end: 0),
        if (filteredRooms.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tidak ada kamar yang tersedia',
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        LayoutBuilder(
          builder: (context, constraints) {
            const double tabletBreakpoint = 600.0;

            if (constraints.maxWidth < tabletBreakpoint) {
              return Column(
                children: filteredRooms.asMap().entries.map((entry) {
                  final index = entry.key;
                  final room = entry.value;
                  return RoomCard(room: room)
                      .animate()
                      .fade(delay: (100 * index).ms)
                      .slideY(begin: 0.2, end: 0);
                }).toList(),
              );
            } else {
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 400,
                  childAspectRatio: 0.85,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: filteredRooms.length,
                itemBuilder: (context, index) {
                  final room = filteredRooms[index];
                  return RoomCard(room: room)
                      .animate()
                      .fade(delay: (100 * index).ms)
                      .slideY(begin: 0.2, end: 0);
                },
              );
            }
          },
        ),
      ],
    );
  }
}
