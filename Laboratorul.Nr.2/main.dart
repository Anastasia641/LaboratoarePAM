import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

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
      home: const HomeScreen(),
    );
  }
}

class Doctor {
  final String id;
  final String name;
  final String specialty;
  final String address;
  final String distance;
  final String description;
  final IconData icon;
  final String imageUrl;
  final int price;

  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.address,
    required this.distance,
    required this.description,
    required this.icon,
    required this.imageUrl,
    this.price = 120,
  });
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

const List<Doctor> doctors = [
  Doctor(
    id: 'doctor-001',
    name: 'Dr. Andrei Popescu',
    specialty: 'Medic generalist',
    address: 'Bulevardul Ștefan cel Mare',
    distance: '500 m de tine',
    description:
    'Consultații generale, evaluarea stării de sănătate și recomandări pentru îngrijirea preventivă.',
    icon: Icons.medical_services_outlined,
    imageUrl:
    'https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?auto=format&fit=crop&w=300&q=80',
  ),
  Doctor(
    id: 'doctor-002',
    name: 'Dr. Maria Ionescu',
    specialty: 'Medic stomatolog',
    address: 'Strada București',
    distance: '750 m de tine',
    description:
    'Consultații stomatologice, evaluarea sănătății orale și recomandări pentru igiena dentară.',
    icon: Icons.health_and_safety_outlined,
    imageUrl:
    'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?auto=format&fit=crop&w=300&q=80',
  ),
  Doctor(
    id: 'doctor-003',
    name: 'Dr. Elena Rusu',
    specialty: 'Medic oftalmolog',
    address: 'Strada Alexei Mateevici',
    distance: '1,2 km de tine',
    description: 'Consultații oftalmologice și evaluarea sănătății ochilor.',
    icon: Icons.visibility_outlined,
    imageUrl:
    'https://images.unsplash.com/photo-1594824476967-48c8b964273f?auto=format&fit=crop&w=300&q=80',
  ),
  Doctor(
    id: 'doctor-004',
    name: 'Dr. Mihai Lupu',
    specialty: 'Medic pneumolog',
    address: 'Strada Ismail',
    distance: '1,5 km de tine',
    description:
    'Consultații de pneumologie și evaluarea problemelor sistemului respirator.',
    icon: Icons.air_rounded,
    imageUrl:
    'https://images.unsplash.com/photo-1622253692010-333f2da6031d?auto=format&fit=crop&w=300&q=80',
  ),
  Doctor(
    id: 'doctor-005',
    name: 'Dr. Irina Munteanu',
    specialty: 'Medic ORL',
    address: 'Strada Vasile Alecsandri',
    distance: '1,8 km de tine',
    description:
    'Consultații ORL pentru evaluarea afecțiunilor urechilor, nasului și gâtului.',
    icon: Icons.hearing_outlined,
    imageUrl:
    'https://images.unsplash.com/photo-1551601651-2a8555f1a136?auto=format&fit=crop&w=300&q=80',
  ),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchText = '';
  String _selectedService = 'Toate';
  final Set<String> _favorites = {};

  Appointment? _appointment = Appointment(
    doctor: doctors.first,
    date: DateTime(2026, 10, 22),
    time: '08:00 – 10:30',
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Doctor> get _filteredDoctors {
    final query = _searchText.trim().toLowerCase();

    return doctors.where((doctor) {
      final matchesSearch = query.isEmpty ||
          doctor.name.toLowerCase().contains(query) ||
          doctor.specialty.toLowerCase().contains(query) ||
          doctor.address.toLowerCase().contains(query);

      final matchesService = switch (_selectedService) {
        'Dinți' => doctor.specialty == 'Medic stomatolog',
        'Ochi' => doctor.specialty == 'Medic oftalmolog',
        'Plămâni' => doctor.specialty == 'Medic pneumolog',
        'Urechi' => doctor.specialty == 'Medic ORL',
        _ => true,
      };

      return matchesSearch && matchesService;
    }).toList();
  }

  Future<void> _openDoctor(Doctor doctor) async {
    final result = await Navigator.of(context).push<Appointment>(
      MaterialPageRoute<Appointment>(
        builder: (_) => AppointmentDetailsScreen(doctor: doctor),
      ),
    );

    if (!mounted || result == null) return;

    setState(() => _appointment = result);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Programarea a fost adăugată.')),
    );
  }

  void _showNotifications() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nu ai notificări noi.')),
    );
  }

  void _selectService(String service) {
    setState(() {
      _selectedService = _selectedService == service ? 'Toate' : service;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          primary: true,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: paleTeal,
                  backgroundImage: const NetworkImage(
                    'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=160&q=80',
                  ),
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
              onChanged: (value) {
                setState(() => _searchText = value);
              },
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
                    setState(() => _searchText = '');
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
              appointment: _appointment,
              onTap: () => _openDoctor(_appointment?.doctor ?? doctors.first),
            ),
            const SizedBox(height: 28),
            _SectionHeading(
              title: 'Servicii medicale',
              action: 'Vezi toate',
              onAction: () {
                setState(() => _selectedService = 'Toate');
              },
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                _ServiceTile(
                  label: 'Dinți',
                  icon: Icons.health_and_safety_outlined,
                  selected: _selectedService == 'Dinți',
                  onTap: () => _selectService('Dinți'),
                ),
                _ServiceTile(
                  label: 'Ochi',
                  icon: Icons.visibility_outlined,
                  selected: _selectedService == 'Ochi',
                  onTap: () => _selectService('Ochi'),
                ),
                _ServiceTile(
                  label: 'Plămâni',
                  icon: Icons.air_rounded,
                  selected: _selectedService == 'Plămâni',
                  onTap: () => _selectService('Plămâni'),
                ),
                _ServiceTile(
                  label: 'Urechi',
                  icon: Icons.hearing_outlined,
                  selected: _selectedService == 'Urechi',
                  onTap: () => _selectService('Urechi'),
                ),
              ],
            ),
            const SizedBox(height: 28),
            _SectionHeading(
              title: 'Medici disponibili',
              action: 'Resetează',
              onAction: () {
                _searchController.clear();
                setState(() {
                  _searchText = '';
                  _selectedService = 'Toate';
                });
              },
            ),
            const SizedBox(height: 12),
            if (_filteredDoctors.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'Nu am găsit medici pentru această căutare.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: textMuted),
                  ),
                ),
              )
            else
              ..._filteredDoctors.map(
                    (doctor) => _DoctorListTile(
                  doctor: doctor,
                  isFavorite: _favorites.contains(doctor.id),
                  onFavorite: () {
                    setState(() {
                      if (!_favorites.add(doctor.id)) {
                        _favorites.remove(doctor.id);
                      }
                    });
                  },
                  onTap: () => _openDoctor(doctor),
                ),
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

  const AppointmentDetailsScreen({
    super.key,
    required this.doctor,
  });

  @override
  State<AppointmentDetailsScreen> createState() =>
      _AppointmentDetailsScreenState();
}

class _AppointmentDetailsScreenState extends State<AppointmentDetailsScreen> {
  final List<String> _times = ['10:00', '11:00', '12:00'];

  late DateTime _selectedDate;
  String _selectedTime = '11:00';

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now().add(const Duration(days: 4));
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
                    setState(() => _selectedTime = '11:00');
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
              children: _times.map((time) {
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