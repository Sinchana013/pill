import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashboardPage extends StatefulWidget {
  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _tabletController = TextEditingController();
  TimeOfDay? _selectedTime;
  DateTime? _startDate;
  DateTime? _endDate;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userId = prefs.getString('user_id');
    });
  }

  Future<void> _addTablet() async {
    if (_userId == null || _tabletController.text.isEmpty || _selectedTime == null) return;

    final tabletsRef = FirebaseFirestore.instance
        .collection('users')
        .doc(_userId)
        .collection('tablets');

    await tabletsRef.add({
      'name': _tabletController.text.trim(),
      'time': _selectedTime!.format(context),
      'startDate': _startDate?.toIso8601String(),
      'endDate': _endDate?.toIso8601String(),
      'status': 'pending',
    });

    _tabletController.clear();
    setState(() {
      _selectedTime = null;
      _startDate = null;
      _endDate = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_userId == null) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final tabletsRef = FirebaseFirestore.instance
        .collection('users')
        .doc(_userId)
        .collection('tablets');

    return Scaffold(
      appBar: AppBar(title: Text('Tablet Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: _tabletController,
              decoration: InputDecoration(labelText: "Tablet Name"),
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () async {
                    final picked = await showTimePicker(
                        context: context, initialTime: TimeOfDay.now());
                    if (picked != null) setState(() => _selectedTime = picked);
                  },
                  child: Text(_selectedTime == null
                      ? "Pick Time"
                      : _selectedTime!.format(context)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                      initialDate: DateTime.now(),
                    );
                    if (picked != null) setState(() => _startDate = picked);
                  },
                  child: Text(_startDate == null
                      ? "Start Date"
                      : _startDate!.toString().split(' ')[0]),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                      initialDate: DateTime.now(),
                    );
                    if (picked != null) setState(() => _endDate = picked);
                  },
                  child: Text(_endDate == null
                      ? "End Date"
                      : _endDate!.toString().split(' ')[0]),
                ),
              ],
            ),
            SizedBox(height: 15),
            ElevatedButton(onPressed: _addTablet, child: Text("Add Tablet")),
            SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: tabletsRef.snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData)
                    return Center(child: CircularProgressIndicator());

                  final tablets = snapshot.data!.docs;
                  return ListView.builder(
                    itemCount: tablets.length,
                    itemBuilder: (context, index) {
                      final data = tablets[index].data() as Map<String, dynamic>;
                      final status = data['status'] ?? 'pending';
                      final color = status == 'taken'
                          ? Colors.green
                          : status == 'missed'
                          ? Colors.red
                          : Colors.grey;

                      return Card(
                        color: color.withOpacity(0.2),
                        child: ListTile(
                          title: Text(data['name'] ?? ''),
                          subtitle: Text(
                              "${data['time'] ?? ''} | ${data['startDate']?.toString().split('T')[0]}"),
                          trailing: ElevatedButton(
                            onPressed: () {
                              Navigator.pushNamed(context, '/takeTablet', arguments: tablets[index].id);
                            },
                            child: Text("Take Tablet"),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
