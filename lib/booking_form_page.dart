import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'main.dart' show AppColors;
import 'room_list_page.dart';
import 'room_type.dart';
import 'validators.dart';
import 'reservation_service.dart';
import 'ask_page.dart';
import 'ai_service.dart';
import 'map_config.dart';
import 'map_page.dart';
import 'hotel_service.dart';
import 'location_service.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key, this.reservations, this.aiService});

  final ReservationService? reservations;
  final AiService? aiService;

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkIn;
  double _guests = 2;
  RoomPreference _room = RoomPreference.double;
  bool _breakfast = false;
  bool _accepted = false;
  String? _dateError;
  String? _policyError;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkIn ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _checkIn = picked;
      _dateError = null;
    });
  }

    Future<void> _submit() async {
    final formIsValid = _formKey.currentState!.validate();
    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);
    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });
    if (!formIsValid || dateError != null || policyError != null) return;

    final guest = _nameController.text.trim();
    final checkInText =
        MaterialLocalizations.of(context).formatShortDate(_checkIn!);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final service = widget.reservations;

    if (service != null) {
      try {
        await service.save(
          guestName: guest,
          phone: _phoneController.text.trim(),
          checkIn: _checkIn!,
          guests: _guests.round(),
          roomType: _room.name,
          breakfast: _breakfast,
        );
      } catch (_) {
        messenger.showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.charcoal,
            content: const Text('Could not save the booking. Try again.'),
          ),
        );
        return;
      }
    }

    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.charcoal,
        content: Text('Booking saved for $guest'),
      ),
    );
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => RoomListPage(
          preferred: _room,
          guests: _guests.round(),
          checkIn: checkInText,
        ),
      ),
    );
  }

  /// Soft tint behind the room selector that follows the selection.
  Color _roomTint() {
    switch (_room) {
      case RoomPreference.single:
        return AppColors.blush;
      case RoomPreference.double:
        return AppColors.sageLight;
      case RoomPreference.family:
        return const Color(0xFFF3EEE6); // warm sand
    }
  }

  /// VISUAL CHANGE 2: flat pink header strip (no gradient, no shadow).
  /// ANIMATION 1: fades and slides in when the page opens.
  Widget _banner() {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: AppColors.pink,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.sage,
              child: Icon(Icons.spa_outlined, color: Colors.white),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your stay, your way',
                    style: TextStyle(
                      color: AppColors.charcoal,
                      fontSize: 20,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 0.4,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Reserve in under a minute',
                    style: TextStyle(color: AppColors.charcoal, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final checkIn = _checkIn;
    final errorStyle = TextStyle(
      color: Theme.of(context).colorScheme.error,
      fontSize: 12,
    );

    return Scaffold(
            appBar: AppBar(
        title: const Text('Book a Room'),
        actions: [
                    IconButton(
            tooltip: 'Hotel map',
            icon: const Icon(Icons.map_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => MapPage(
                  tileUrl: kTileUrl,
                  hotels: HotelService().watchHotels(),
                  location: GeolocatorService(),
                ),
              ),
            ),
          ),

          if (widget.aiService != null)
            IconButton(
              tooltip: 'Ask the concierge',
              icon: const Icon(Icons.support_agent),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => AskPage(service: widget.aiService!),
                ),
              ),
            ),
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _banner(),
            const SizedBox(height: 16),
            // VISUAL CHANGE 3: flat white card, thin border, no elevation.
            Card(
              color: Colors.white,
              elevation: 0,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.pink),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Guest name',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: validateName,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone number',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: validatePhone,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _pickDate,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.charcoal,
                          side: const BorderSide(color: AppColors.pink),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.calendar_month),
                        label: Text(
                          checkIn == null
                              ? 'Choose check-in date'
                              : MaterialLocalizations.of(context)
                                  .formatShortDate(checkIn),
                        ),
                      ),
                      // ANIMATION 2: the date error slides open and closed.
                      AnimatedSize(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        alignment: Alignment.topLeft,
                        child: _dateError == null
                            ? const SizedBox(width: double.infinity)
                            : Padding(
                                padding:
                                    const EdgeInsets.only(top: 6, left: 12),
                                child: Text(_dateError!, style: errorStyle),
                              ),
                      ),
                      const SizedBox(height: 16),
                      Text('Guests: ${_guests.round()}'),
                      Slider(
                        value: _guests,
                        min: 1,
                        max: 6,
                        divisions: 5,
                        label: _guests.round().toString(),
                        onChanged: (double value) =>
                            setState(() => _guests = value),
                      ),
                      // ANIMATION 3: tint behind the selector morphs with
                      // the chosen room type.
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeInOut,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _roomTint(),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: SegmentedButton<RoomPreference>(
                          segments: const [
                            ButtonSegment(
                              value: RoomPreference.single,
                              label: Text('Single'),
                              icon: Icon(Icons.single_bed),
                            ),
                            ButtonSegment(
                              value: RoomPreference.double,
                              label: Text('Double'),
                              icon: Icon(Icons.bed),
                            ),
                            ButtonSegment(
                              value: RoomPreference.family,
                              label: Text('Family'),
                              icon: Icon(Icons.family_restroom),
                            ),
                          ],
                          selected: {_room},
                          onSelectionChanged: (Set<RoomPreference> next) =>
                              setState(() => _room = next.first),
                        ),
                      ),
                      SwitchListTile(
                        title: const Text('Include breakfast'),
                        value: _breakfast,
                        onChanged: (bool value) =>
                            setState(() => _breakfast = value),
                      ),
                      CheckboxListTile(
                        title: const Text('I accept the hotel policy'),
                        value: _accepted,
                        controlAffinity: ListTileControlAffinity.leading,
                        onChanged: (bool? value) {
                          setState(() {
                            _accepted = value ?? false;
                            _policyError = null;
                          });
                        },
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        alignment: Alignment.topLeft,
                        child: _policyError == null
                            ? const SizedBox(width: double.infinity)
                            : Padding(
                                padding: const EdgeInsets.only(left: 12),
                                child: Text(_policyError!, style: errorStyle),
                              ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.charcoal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Reserve'),
                      ),
                    ],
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
