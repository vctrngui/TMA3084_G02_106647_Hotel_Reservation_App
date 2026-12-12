import 'package:material_ui/material_ui.dart';
import 'main.dart' show AppColors;
import 'room_type.dart';

class RoomListPage extends StatefulWidget {
  const RoomListPage({
    super.key,
    required this.preferred,
    required this.guests,
    required this.checkIn,
  });

  final RoomPreference preferred;
  final int guests;
  final String checkIn;

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage> {
  late final List<RoomType> _rooms;

  @override
  void initState() {
    super.initState();
    _rooms = buildRooms(widget.preferred);
  }

  String? _capacityWarning() {
    final int capacity;
    final String roomLabel;
    switch (widget.preferred) {
      case RoomPreference.single:
        capacity = 1;
        roomLabel = 'Single Room';
      case RoomPreference.double:
        capacity = 2;
        roomLabel = 'Double Room';
      case RoomPreference.family:
        capacity = 4;
        roomLabel = 'Family Room';
    }
    if (widget.guests <= capacity) {
      return null;
    }
    final guestWord = capacity == 1 ? 'guest' : 'guests';
    return '$roomLabel fits $capacity $guestWord';
  }

  @override
  Widget build(BuildContext context) {
    final warning = _capacityWarning();
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Your Room')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        // ANIMATION (room list): the content fades in and slides up.
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOut,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 24 * (1 - value)),
                child: child,
              ),
            );
          },
          child: Column(
            children: [
              // VISUAL: flat pink summary card.
              Card(
                color: AppColors.pink,
                elevation: 0,
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.calendar_month),
                      title: Text('Check-in ${widget.checkIn}'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.people),
                      title: Text('${widget.guests} guests'),
                    ),
                  ],
                ),
              ),
              if (warning != null) ...[
                const SizedBox(height: 8),
                Text(warning),
              ],
              const SizedBox(height: 16),
              ExpansionPanelList(
                elevation: 0,
                materialGapSize: 12,
                dividerColor: Colors.transparent,
                expansionCallback: (int index, bool isExpanded) {
                  setState(
                    () => _rooms[index].isExpanded = !_rooms[index].isExpanded,
                  );
                },
                children: _rooms.map<ExpansionPanel>((RoomType room) {
                  final isPick = room.preference == widget.preferred;
                  return ExpansionPanel(
                    isExpanded: room.isExpanded,
                    canTapOnHeader: true,
                    backgroundColor:
                        isPick ? AppColors.sageLight : Colors.white,
                    headerBuilder: (BuildContext context, bool isExpanded) {
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.sage,
                          foregroundColor: Colors.white,
                          child: Icon(room.icon),
                        ),
                        title: Text(room.name),
                        trailing: isPick
                            ? const Chip(
                                label: Text('Your pick'),
                                backgroundColor: AppColors.pink,
                                side: BorderSide.none,
                                visualDensity: VisualDensity.compact,
                              )
                            : null,
                      );
                    },
                    body: ListTile(title: Text(room.description)),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}