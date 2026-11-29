import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_bloc/flutter_bloc.dart';

void main() {
  runApp(const MedicalAppointmentApp());
}

const Color teal = Color(0xFF159EAF);
const Color darkTeal = Color(0xFF10899B);
const Color paleTeal = Color(0xFFE4F5F6);
const Color pageBackground = Color(0xFFF7F8FA);
const Color textDark = Color(0xFF20232B);
const Color textMuted = Color(0xFF777F89);

class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    ...super.dragDevices,
    PointerDeviceKind.mouse,
  };
}


class MedicalAppointmentApp extends StatelessWidget {
  const MedicalAppointmentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Programări medicale',
      debugShowCheckedModeBanner: false,
      scrollBehavior: AppScrollBehavior(),
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: pageBackground,
        colorScheme: ColorScheme.fromSeed(seedColor: teal),
        appBarTheme: const AppBarTheme(
          backgroundColor: pageBackground,
          foregroundColor: textDark,
          elevation: 0,
          centerTitle: true,
        ),
      ),
      home: BlocProvider(
        create: (_) => HomeCubit(AppRepository())..load(),
        child: const HomeScreen(),
      ),
    );
  }
}

// ============================================================
// MODELE (încărcate din JSON)
// ============================================================

const Map<String, IconData> _iconMap = {
  'medical': Icons.medical_services_outlined,
  'health': Icons.health_and_safety_outlined,
  'eye': Icons.visibility_outlined,
  'air': Icons.air_rounded,
  'hearing': Icons.hearing_outlined,
};

class Doctor {
  final String id;
  final String name;
  final String specialty;
  final String address;
  final int distanceMeters;
  final String description;
  final IconData icon;
  final String imageUrl;
  final int price;

  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.address,
    required this.distanceMeters,
    required this.description,
    required this.icon,
    required this.imageUrl,
    this.price = 120,
  });

  factory Doctor.fromJson(Map<String, dynamic> j) => Doctor(
    id: j['id'] as String,
    name: j['name'] as String,
    specialty: j['specialty'] as String,
    address: j['address'] as String,
    distanceMeters: (j['distanceMeters'] ?? 0) as int,
    description: (j['description'] ?? '') as String,
    icon: _iconMap[j['icon']] ?? Icons.medical_services_outlined,
    imageUrl: (j['imageUrl'] ?? '') as String,
    price: (j['price'] ?? 120) as int,
  );

  String get distance => distanceMeters < 1000
      ? '$distanceMeters m de tine'
      : '${(distanceMeters / 1000).toStringAsFixed(1).replaceAll('.', ',')} km de tine';
}

class ServiceItem {
  final String label;
  final IconData icon;
  final String specialty;

  const ServiceItem({
    required this.label,
    required this.icon,
    required this.specialty,
  });

  factory ServiceItem.fromJson(Map<String, dynamic> j) => ServiceItem(
    label: j['label'] as String,
    icon: _iconMap[j['icon']] ?? Icons.medical_services_outlined,
    specialty: j['specialty'] as String,
  );
}

const List<String> _months = [
  'ianuarie',
  'februarie',
  'martie',
  'aprilie',
  'mai',
  'iunie',
  'iulie',
  'august',
  'septembrie',
  'octombrie',
  'noiembrie',
  'decembrie',
];

class Appointment {
  final Doctor doctor;
  final DateTime date;
  final String time;

  const Appointment({
    required this.doctor,
    required this.date,
    required this.time,
  });

  String get formattedDate =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';
}


class AppData {
  final String userAvatarUrl;
  final List<Doctor> doctors;
  final List<ServiceItem> services;
  final List<String> timeSlots;
  final Appointment? appointment;

  const AppData({
    required this.userAvatarUrl,
    required this.doctors,
    required this.services,
    required this.timeSlots,
    required this.appointment,
  });

  factory AppData.fromJson(Map<String, dynamic> j) {
    final doctors = (j['doctors'] as List)
        .map((e) => Doctor.fromJson(e as Map<String, dynamic>))
        .toList();

    Appointment? appointment;
    final a = j['appointment'] as Map<String, dynamic>?;
    if (a != null) {
      final matches = doctors.where((d) => d.id == a['doctorId']);
      if (matches.isNotEmpty) {
        appointment = Appointment(
          doctor: matches.first,
          date: DateTime.parse(a['date'] as String),
          time: a['time'] as String,
        );
      }
    }

    return AppData(
      userAvatarUrl: (j['user'] as Map<String, dynamic>)['avatarUrl'] as String,
      doctors: doctors,
      services: (j['services'] as List)
          .map((e) => ServiceItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      timeSlots: (j['timeSlots'] as List).map((e) => e as String).toList(),
      appointment: appointment,
    );
  }
}

// ============================================================
// REPOSITORY – încărcare asincronă din fișierul JSON
// ============================================================

class AppRepository {
  static const String _path = 'assets/data/app_data.json';

  Future<AppData> load() async {
    // simulează întârzierea rețelei, ca să se vadă starea Loading
    await Future.delayed(const Duration(milliseconds: 900));
    final raw = await rootBundle.loadString(_path);
    return AppData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}

// ============================================================
// STATE MANAGEMENT – HomeCubit (flutter_bloc)
// ============================================================

enum HomeStatus { loading, success, empty, error }

enum DoctorSort { none, nameAsc, distance, price }

extension DoctorSortLabel on DoctorSort {
  String get label => switch (this) {
    DoctorSort.none => 'Implicit',
    DoctorSort.nameAsc => 'Nume A–Z',
    DoctorSort.distance => 'Distanță',
    DoctorSort.price => 'Preț',
  };
}

class HomeState extends Equatable {
  final HomeStatus status;
  final String userAvatarUrl;
  final List<Doctor> doctors;
  final List<ServiceItem> services;
  final List<String> timeSlots;
  final Appointment? appointment;
  final String searchText;
  final String selectedService;
  final Set<String> favorites;
  final bool favoritesOnly;
  final DoctorSort sort;
  final String? error;

  const HomeState({
    this.status = HomeStatus.loading,
    this.userAvatarUrl = '',
    this.doctors = const [],
    this.services = const [],
    this.timeSlots = const [],
    this.appointment,
    this.searchText = '',
    this.selectedService = 'Toate',
    this.favorites = const {},
    this.favoritesOnly = false,
    this.sort = DoctorSort.none,
    this.error,
  });

  /// Căutare + filtrare (serviciu, favorite) + sortare.
  List<Doctor> get visibleDoctors {
    final query = searchText.trim().toLowerCase();
    final serviceSpecialty = services
        .where((s) => s.label == selectedService)
        .map((s) => s.specialty)
        .firstOrNull;

    final list = doctors.where((doctor) {
      final matchesSearch = query.isEmpty ||
          doctor.name.toLowerCase().contains(query) ||
          doctor.specialty.toLowerCase().contains(query) ||
          doctor.address.toLowerCase().contains(query);
      final matchesService =
          serviceSpecialty == null || doctor.specialty == serviceSpecialty;
      final matchesFavorite = !favoritesOnly || favorites.contains(doctor.id);
      return matchesSearch && matchesService && matchesFavorite;
    }).toList();

    switch (sort) {
      case DoctorSort.nameAsc:
        list.sort((a, b) => a.name.compareTo(b.name));
        break;
      case DoctorSort.distance:
        list.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
        break;
      case DoctorSort.price:
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case DoctorSort.none:
        break;
    }
    return list;
  }

  HomeState copyWith({
    HomeStatus? status,
    String? userAvatarUrl,
    List<Doctor>? doctors,
    List<ServiceItem>? services,
    List<String>? timeSlots,
    Appointment? appointment,
    bool clearAppointment = false,
    String? searchText,
    String? selectedService,
    Set<String>? favorites,
    bool? favoritesOnly,
    DoctorSort? sort,
    String? error,
  }) {
    return HomeState(
      status: status ?? this.status,
      userAvatarUrl: userAvatarUrl ?? this.userAvatarUrl,
      doctors: doctors ?? this.doctors,
      services: services ?? this.services,
      timeSlots: timeSlots ?? this.timeSlots,
      appointment: clearAppointment ? null : (appointment ?? this.appointment),
      searchText: searchText ?? this.searchText,
      selectedService: selectedService ?? this.selectedService,
      favorites: favorites ?? this.favorites,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
      sort: sort ?? this.sort,
      error: error,
    );
  }

  @override
  List<Object?> get props => [
    status,
    userAvatarUrl,
    doctors,
    services,
    timeSlots,
    appointment,
    searchText,
    selectedService,
    favorites,
    favoritesOnly,
    sort,
    error,
  ];
}

class HomeCubit extends Cubit<HomeState> {
  final AppRepository _repository;

  HomeCubit(this._repository) : super(const HomeState());

  Future<void> load() async {
    emit(state.copyWith(status: HomeStatus.loading));
    try {
      final data = await _repository.load();
      emit(state.copyWith(
        status: data.doctors.isEmpty ? HomeStatus.empty : HomeStatus.success,
        userAvatarUrl: data.userAvatarUrl,
        doctors: data.doctors,
        services: data.services,
        timeSlots: data.timeSlots,
        appointment: data.appointment,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HomeStatus.error,
        error: 'Nu s-au putut încărca datele.\n$e',
      ));
    }
  }

  void search(String text) => emit(state.copyWith(searchText: text));

  void selectService(String label) {
    emit(state.copyWith(
      selectedService: state.selectedService == label ? 'Toate' : label,
    ));
  }

  void resetService() => emit(state.copyWith(selectedService: 'Toate'));

  void resetFilters() => emit(state.copyWith(
    searchText: '',
    selectedService: 'Toate',
    favoritesOnly: false,
    sort: DoctorSort.none,
  ));

  void toggleFavorite(String id) {
    final updated = Set<String>.from(state.favorites);
    if (!updated.add(id)) updated.remove(id);
    emit(state.copyWith(favorites: updated));
  }

  void toggleFavoritesOnly() =>
      emit(state.copyWith(favoritesOnly: !state.favoritesOnly));

  void setSort(DoctorSort sort) => emit(state.copyWith(sort: sort));

  void setAppointment(Appointment appointment) =>
      emit(state.copyWith(appointment: appointment));
}

// ============================================================
// ECRANUL PRINCIPAL
// ============================================================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openDoctor(Doctor doctor) async {
    final cubit = context.read<HomeCubit>();
    final result = await Navigator.of(context).push<Appointment>(
      MaterialPageRoute<Appointment>(
        builder: (_) => AppointmentDetailsScreen(
          doctor: doctor,
          timeSlots: cubit.state.timeSlots,
        ),
      ),
    );

    if (!mounted || result == null) return;

    cubit.setAppointment(result);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Programarea a fost adăugată.')),
    );
  }

  void _showNotifications() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nu ai notificări noi.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            switch (state.status) {
              case HomeStatus.loading:
                return const Center(
                  child: CircularProgressIndicator(color: teal),
                );
              case HomeStatus.error:
                return _StateMessage(
                  icon: Icons.error_outline_rounded,
                  text: state.error ?? 'A apărut o eroare.',
                  actionLabel: 'Încearcă din nou',
                  onAction: () => context.read<HomeCubit>().load(),
                );
              case HomeStatus.empty:
                return _StateMessage(
                  icon: Icons.medical_services_outlined,
                  text: 'Nu există medici disponibili momentan.',
                  actionLabel: 'Reîncarcă',
                  onAction: () => context.read<HomeCubit>().load(),
                );
              case HomeStatus.success:
                return _buildContent(context, state);
            }
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, HomeState state) {
    final cubit = context.read<HomeCubit>();
    final filteredDoctors = state.visibleDoctors;

    return ListView(
      primary: true,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: paleTeal,
              backgroundImage: NetworkImage(state.userAvatarUrl),
              onBackgroundImageError: (_, __) {},
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Salut, Jonathan!',
                    style: TextStyle(
                      color: textDark,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Îți dorim multă sănătate!',
                    style: TextStyle(
                      color: textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Notificări',
              onPressed: _showNotifications,
              icon: const Icon(
                Icons.notifications_none_rounded,
                size: 27,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _searchController,
          onChanged: cubit.search,
          decoration: InputDecoration(
            hintText: 'Caută un medic sau o specialitate',
            hintStyle: const TextStyle(
              color: textMuted,
              fontSize: 13,
            ),
            prefixIcon: const Icon(
              Icons.search,
              color: textMuted,
            ),
            suffixIcon: IconButton(
              tooltip: 'Șterge căutarea',
              onPressed: () {
                _searchController.clear();
                cubit.search('');
              },
              icon: const Icon(
                Icons.close_rounded,
                color: textMuted,
              ),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(17),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 22),
        _UpcomingAppointmentCard(
          appointment: state.appointment,
          onTap: () => _openDoctor(
            state.appointment?.doctor ?? state.doctors.first,
          ),
        ),
        const SizedBox(height: 28),
        _SectionHeading(
          title: 'Servicii medicale',
          action: 'Vezi toate',
          onAction: cubit.resetService,
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            for (final service in state.services)
              _ServiceTile(
                label: service.label,
                icon: service.icon,
                selected: state.selectedService == service.label,
                onTap: () => cubit.selectService(service.label),
              ),
          ],
        ),
        const SizedBox(height: 28),
        _SectionHeading(
          title: 'Medici disponibili',
          action: 'Resetează',
          onAction: () {
            _searchController.clear();
            cubit.resetFilters();
          },
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            FilterChip(
              label: const Text('Favorite'),
              avatar: Icon(
                state.favoritesOnly ? Icons.favorite : Icons.favorite_border,
                size: 16,
                color: state.favoritesOnly ? Colors.white : teal,
              ),
              selected: state.favoritesOnly,
              onSelected: (_) => cubit.toggleFavoritesOnly(),
              showCheckmark: false,
              selectedColor: teal,
              backgroundColor: Colors.white,
              side: BorderSide.none,
              labelStyle: TextStyle(
                color: state.favoritesOnly ? Colors.white : textDark,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<DoctorSort>(
              tooltip: 'Sortare',
              initialValue: state.sort,
              onSelected: cubit.setSort,
              itemBuilder: (_) => [
                for (final s in DoctorSort.values)
                  PopupMenuItem(value: s, child: Text(s.label)),
              ],
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: state.sort == DoctorSort.none ? Colors.white : paleTeal,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.sort_rounded, size: 16, color: teal),
                    const SizedBox(width: 6),
                    Text(
                      'Sortare: ${state.sort.label}',
                      style: const TextStyle(color: textDark, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (filteredDoctors.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                state.favoritesOnly && state.favorites.isEmpty
                    ? 'Nu ai încă medici favoriți.\nApasă pe inimă lângă un medic ca să-l adaugi.'
                    : 'Nu am găsit medici pentru această căutare.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: textMuted),
              ),
            ),
          )
        else
          ...filteredDoctors.map(
                (doctor) => _DoctorListTile(
              doctor: doctor,
              isFavorite: state.favorites.contains(doctor.id),
              onFavorite: () => cubit.toggleFavorite(doctor.id),
              onTap: () => _openDoctor(doctor),
            ),
          ),
      ],
    );
  }
}

class _StateMessage extends StatelessWidget {
  final IconData icon;
  final String text;
  final String actionLabel;
  final VoidCallback onAction;

  const _StateMessage({
    required this.icon,
    required this.text,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: teal, size: 56),
            const SizedBox(height: 14),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: textMuted, fontSize: 14),
            ),
            const SizedBox(height: 18),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: teal),
              onPressed: onAction,
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingAppointmentCard extends StatelessWidget {
  final Appointment? appointment;
  final VoidCallback onTap;

  const _UpcomingAppointmentCard({
    required this.appointment,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final a = appointment;

    if (a == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(19),
        ),
        child: const Row(
          children: [
            Icon(Icons.event_available_outlined, color: teal, size: 28),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Nu ai nicio programare. Alege un medic din listă.',
                style: TextStyle(color: textMuted, fontSize: 13),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 17, 18, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [teal, darkTeal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: teal.withOpacity(0.18),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Următoarea programare',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                onPressed: onTap,
                tooltip: 'Vezi programarea',
                icon: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.white,
                  size: 17,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          _AppointmentInfoRow(
            icon: Icons.calendar_month_outlined,
            text: a.formattedDate,
          ),
          const SizedBox(height: 9),
          _AppointmentInfoRow(
            icon: Icons.access_time_rounded,
            text: a.time,
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    a.doctor.imageUrl,
                    width: 54,
                    height: 58,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 54,
                      height: 58,
                      color: paleTeal,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.person,
                        color: teal,
                        size: 30,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.doctor.name,
                        style: const TextStyle(
                          color: textDark,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        a.doctor.specialty,
                        style: const TextStyle(
                          color: textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(a.doctor.icon, color: textMuted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AppointmentInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _AppointmentInfoRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 19),
        const SizedBox(width: 9),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final String action;
  final VoidCallback onAction;

  const _SectionHeading({
    required this.title,
    required this.action,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: textDark,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        TextButton(
          onPressed: onAction,
          child: Text(
            action,
            style: const TextStyle(color: teal, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _ServiceTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ServiceTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: selected ? teal : Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: selected
                      ? Border.all(color: darkTeal, width: 1.5)
                      : null,
                ),
                child: Icon(
                  icon,
                  color: selected ? Colors.white : teal,
                  size: 29,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? darkTeal : textMuted,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DoctorListTile extends StatelessWidget {
  final Doctor doctor;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onTap;

  const _DoctorListTile({
    required this.doctor,
    required this.isFavorite,
    required this.onFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  doctor.imageUrl,
                  width: 65,
                  height: 75,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 65,
                    height: 75,
                    color: paleTeal,
                    alignment: Alignment.center,
                    child: Icon(
                      doctor.icon,
                      color: teal,
                      size: 35,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctor.name,
                      style: const TextStyle(
                        color: textDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      doctor.specialty,
                      style: const TextStyle(
                        color: textMuted,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: teal,
                          size: 14,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            '${doctor.address} · ${doctor.distance}',
                            style: const TextStyle(
                              color: textMuted,
                              fontSize: 10,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: isFavorite
                    ? 'Elimină de la favorite'
                    : 'Adaugă la favorite',
                onPressed: onFavorite,
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.redAccent : textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class AppointmentDetailsScreen extends StatefulWidget {
  final Doctor doctor;
  final List<String> timeSlots;

  const AppointmentDetailsScreen({
    super.key,
    required this.doctor,
    required this.timeSlots,
  });

  @override
  State<AppointmentDetailsScreen> createState() =>
      _AppointmentDetailsScreenState();
}

class _AppointmentDetailsScreenState extends State<AppointmentDetailsScreen> {
  late DateTime _selectedDate;
  late String _selectedTime;

  String get _defaultTime =>
      widget.timeSlots.contains('11:00') ? '11:00' : widget.timeSlots.first;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now().add(const Duration(days: 4));
    _selectedTime = _defaultTime;
  }

  String get _formattedDate =>
      '${_selectedDate.day.toString().padLeft(2, '0')}.'
          '${_selectedDate.month.toString().padLeft(2, '0')}.'
          '${_selectedDate.year}';

  Future<void> _chooseDate() async {
    final today = DateTime.now();
    final firstAllowedDate = DateTime(today.year, today.month, today.day);

    final currentSelection = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );

    final picked = await showDatePicker(
      context: context,
      initialDate: currentSelection.isBefore(firstAllowedDate)
          ? firstAllowedDate
          : currentSelection,
      firstDate: firstAllowedDate,
      lastDate: DateTime(today.year + 2, 12, 31),
      helpText: 'Alege data consultației',
      cancelText: 'Anulează',
      confirmText: 'Selectează',
    );

    if (!mounted || picked == null) return;

    setState(() => _selectedDate = picked);
  }

  Future<void> _bookAppointment() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        icon: const Icon(
          Icons.check_circle,
          color: teal,
          size: 48,
        ),
        title: const Text('Programare confirmată'),
        content: Text(
          'Medic: ${widget.doctor.name}\n'
              'Specialitate: ${widget.doctor.specialty}\n'
              'Data: $_formattedDate\n'
              'Ora: $_selectedTime\n'
              'Preț: ${widget.doctor.price} MDL',
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: teal),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );

    if (!mounted) return;

    Navigator.of(context).pop(
      Appointment(
        doctor: widget.doctor,
        date: _selectedDate,
        time: _selectedTime,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        title: const Text(
          'Programare',
          style: TextStyle(
            color: darkTeal,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          primary: true,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    widget.doctor.imageUrl,
                    width: 100,
                    height: 112,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 100,
                      height: 112,
                      color: paleTeal,
                      alignment: Alignment.center,
                      child: Icon(
                        widget.doctor.icon,
                        color: teal,
                        size: 54,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.doctor.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.doctor.specialty,
                        style: const TextStyle(
                          color: teal,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Preț consultație',
                        style: TextStyle(
                          color: textDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.doctor.price} MDL',
                        style: const TextStyle(
                          color: teal,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            const Text(
              'Detalii',
              style: TextStyle(
                color: textDark,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              widget.doctor.description,
              style: const TextStyle(
                color: textMuted,
                fontSize: 13,
                height: 1.55,
              ),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Ore disponibile',
                    style: TextStyle(
                      color: textDark,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => _selectedTime = _defaultTime);
                  },
                  child: const Text(
                    'Resetează',
                    style: TextStyle(color: teal),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: widget.timeSlots.map((time) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _TimeOption(
                      time: time,
                      selected: _selectedTime == time,
                      onTap: () {
                        setState(() => _selectedTime = time);
                      },
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 27),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Data consultației',
                    style: TextStyle(
                      color: textDark,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _chooseDate,
                  icon: const Icon(
                    Icons.calendar_month,
                    size: 18,
                  ),
                  label: const Text('Calendar'),
                  style: TextButton.styleFrom(
                    foregroundColor: teal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _chooseDate,
              borderRadius: BorderRadius.circular(15),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: const Color(0xFFE7EAEE),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: teal,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _formattedDate,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: textDark,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      color: textMuted,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: _bookAppointment,
                style: FilledButton.styleFrom(
                  backgroundColor: teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: const Text(
                  'Programează consultația',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class _TimeOption extends StatelessWidget {
  final String time;
  final bool selected;
  final VoidCallback onTap;

  const _TimeOption({
    required this.time,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(
          vertical: 15,
          horizontal: 4,
        ),
        decoration: BoxDecoration(
          color: selected ? teal : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? teal : const Color(0xFFE9ECEF),
          ),
        ),
        child: Center(
          child: Text(
            time,
            style: TextStyle(
              color: selected ? Colors.white : textDark,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}