import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';

class AddActivityScreen extends StatefulWidget {
  const AddActivityScreen({super.key});

  @override
  State<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends State<AddActivityScreen> {
  final _form = GlobalKey<FormState>();
  final _steps = TextEditingController();
  final _calories = TextEditingController();
  final _duration = TextEditingController();
  DateTime _date = DateTime.now();
  String _type = 'Running';
  bool _saving = false;

  final types = const ['Running', 'Walking', 'Gym', 'Cycling', 'Yoga'];

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final svc = FirestoreService();
      await svc.addActivity(
        type: _type,
        steps: int.parse(_steps.text.trim()),
        calories: int.parse(_calories.text.trim()),
        durationMinutes: int.parse(_duration.text.trim()),
        date: _date,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Activity Added Successfully!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _steps.dispose();
    _calories.dispose();
    _duration.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.blueAccent),
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          'Add Activity',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _form,
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        value: _type,
                        items: types
                            .map((e) =>
                            DropdownMenuItem(value: e, child: Text(e)))
                            .toList(),
                        onChanged: (v) => setState(() => _type = v ?? _type),
                        decoration:
                        _inputDecoration('Activity Type', Icons.fitness_center),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _steps,
                        decoration: _inputDecoration('Steps', Icons.directions_walk),
                        keyboardType: TextInputType.number,
                        validator: (v) =>
                        (v == null || v.isEmpty) ? 'Enter steps' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _calories,
                        decoration: _inputDecoration('Calories', Icons.local_fire_department),
                        keyboardType: TextInputType.number,
                        validator: (v) =>
                        (v == null || v.isEmpty) ? 'Enter calories' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _duration,
                        decoration: _inputDecoration(
                            'Duration (minutes)', Icons.timer),
                        keyboardType: TextInputType.number,
                        validator: (v) =>
                        (v == null || v.isEmpty) ? 'Enter duration' : null,
                      ),
                      const SizedBox(height: 16),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Date: ${DateFormat('dd MMM yyyy').format(_date)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w500, fontSize: 16),
                        ),
                        trailing: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              firstDate: DateTime(2022),
                              lastDate: DateTime(2100),
                              initialDate: _date,
                            );
                            if (picked != null) setState(() => _date = picked);
                          },
                          icon: const Icon(Icons.date_range, color: Colors.blueAccent),
                          label: const Text(
                            'Pick Date',
                            style: TextStyle(color: Colors.blueAccent),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.blueAccent),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: double.infinity,
                        height: 52,
                        decoration: BoxDecoration(
                          color: _saving ? Colors.grey : Colors.blueAccent,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            if (!_saving)
                              BoxShadow(
                                color: Colors.blueAccent.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          onPressed: _saving ? null : _save,
                          icon: _saving
                              ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                              : const Icon(Icons.save, color: Colors.white),
                          label: Text(
                            _saving ? 'Saving...' : 'Save Activity',
                            style: const TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                                fontWeight: FontWeight.w600),
                          ),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor:
                            _saving ? Colors.grey : Colors.blueAccent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
