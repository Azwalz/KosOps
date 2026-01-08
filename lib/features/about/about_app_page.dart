import 'package:flutter/material.dart';

class TeamMember {
  final String name;
  final String role;
  final String nim;
  final String imageAsset;

  const TeamMember({
    required this.name,
    required this.role,
    required this.nim,
    required this.imageAsset,
  });
}

class AboutAppPage extends StatelessWidget {
  AboutAppPage({super.key});

  final List<TeamMember> teamMembers = [
    const TeamMember(
      name: 'Muhammad Dava Kayla Kalam Perdana',
      role: 'Project Lead & Frontend',
      nim: 'NPM: 065123002',
      imageAsset: 'assets/profile/davfa.png',
    ),
    const TeamMember(
      name: 'Rizha Adytia',
      role: 'Mobile Developer',
      nim: 'NPM: 065123004',
      imageAsset: 'assets/profile/Rizha Adytia.jpg',
    ),
    const TeamMember(
      name: 'Sri Handayani',
      role: 'Backend Engineer',
      nim: 'NPM: 065123024',
      imageAsset: 'assets/profile/Sri handayani.jpg',
    ),
    const TeamMember(
      name: 'Revieta Ramadhani K.',
      role: 'UI/UX Designer',
      nim: 'NPM: 065123026',
      imageAsset: 'assets/profile/Rere.jpg',
    ),
    const TeamMember(
      name: 'Assiyva Awalya Zulfa',
      role: 'DevOps & Database',
      nim: 'NPM: 065123045',
      imageAsset: 'assets/profile/azwal.jpg',
    ),
    const TeamMember(
      name: 'Shiela Eka Artamefia',
      role: 'QA & Documentation',
      nim: 'NPM: 065123053',
      imageAsset: 'assets/profile/shiela.jpg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Tentang Tim',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: colorScheme.primary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              height: 140,
              width: double.infinity,
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'KosOps',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Aplikasi Pengelolaan Kost — Proyek Kelompok (6 orang)',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withAlpha((0.95 * 255).round()),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    'Tim Pengembang',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.85,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemCount: teamMembers.length,
                    itemBuilder: (context, index) {
                      final member = teamMembers[index];
                      return _buildTeamMemberCard(context, member);
                    },
                  ),

                  const SizedBox(height: 20),

                  _buildAboutCard(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamMemberCard(BuildContext context, TeamMember member) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.04 * 255).round()),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: colorScheme.primary.withAlpha(
              (0.12 * 255).round(),
            ),
            backgroundImage: AssetImage(member.imageAsset),
          ),
          const SizedBox(height: 10),
          Text(
            member.name,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            member.role,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(member.nim, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _buildAboutCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.04 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tentang Aplikasi',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'KosOps adalah aplikasi pengelolaan kamar kos yang kami kembangkan sebagai proyek kelompok beranggotakan 6 mahasiswa. Aplikasi ini membantu pemilik dan penyewa mengelola tagihan, pengumuman, dan laporan masalah secara terpusat.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
            textAlign: TextAlign.justify,
          ),
          const SizedBox(height: 12),
          Text(
            'Peran Tim:',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          _buildBullet(context, 'Perancangan UI/UX dan prototyping'),
          _buildBullet(context, 'Pengembangan frontend Flutter'),
          _buildBullet(context, 'Pengembangan backend dan API'),
          _buildBullet(context, 'Pengujian dan dokumentasi'),
          _buildBullet(context, 'Deployment dan manajemen database'),
        ],
      ),
    );
  }

  Widget _buildBullet(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            Icons.check_circle,
            color: Theme.of(context).colorScheme.primary,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
