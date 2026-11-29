import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/database/database_helper.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../core/theme/app_theme.dart';

class NurseHome extends StatefulWidget {
  const NurseHome({super.key});

  @override
  State<NurseHome> createState() => _NurseHomeState();
}

class _NurseHomeState extends State<NurseHome> {
  List<Visit> _pendingTriage = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final visits = await DatabaseHelper.instance.getVisitsByStatus('IN_QUEUE');
    setState(() {
      _pendingTriage = visits;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Perawat - Triage'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
          IconButton(icon: const Icon(Icons.logout), onPressed: () => auth.logout()),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _pendingTriage.isEmpty
              ? const Center(child: Text('Tidak ada pasien menunggu triage'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _pendingTriage.length,
                  itemBuilder: (context, index) {
                    final visit = _pendingTriage[index];
                    return FutureBuilder<Patient?>(
                      future: DatabaseHelper.instance.getPatientById(visit.patientId),
                      builder: (context, snapshot) {
                        final patient = snapshot.data;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            title: Text(patient?.name ?? 'Loading...'),
                            subtitle: Text('Antrian: ${visit.queueNumber ?? '-'} • ${visit.serviceType}'),
                            trailing: ElevatedButton(
                              onPressed: () => _openTriage(visit, patient),
                              child: const Text('Triage'),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }

  void _openTriage(Visit visit, Patient? patient) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: TriageForm(visit: visit, patient: patient, onDone: () {
          Navigator.pop(ctx);
          _load();
        }),
      ),
    );
  }
}

class TriageForm extends StatefulWidget {
  final Visit visit;
  final Patient? patient;
  final VoidCallback onDone;

  const TriageForm({super.key, required this.visit, required this.patient, required this.onDone});

  @override
  State<TriageForm> createState() => _TriageFormState();
}

class _TriageFormState extends State<TriageForm> {
  final _complaint = TextEditingController();
  final _bpSys = TextEditingController();
  final _bpDia = TextEditingController();
  final _temp = TextEditingController();
  final _pulse = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Triage: ${widget.patient?.name ?? ''}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(controller: _complaint, decoration: const InputDecoration(labelText: 'Keluhan Utama'), maxLines: 2),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: TextField(controller: _bpSys, decoration: const InputDecoration(labelText: 'TD Sistolik'), keyboardType: TextInputType.number)),
              const SizedBox(width: 8),
              Expanded(child: TextField(controller: _bpDia, decoration: const InputDecoration(labelText: 'TD Diastolik'), keyboardType: TextInputType.number)),
            ],
          ),
          const SizedBox(height: 8),
          TextField(controller: _temp, decoration: const InputDecoration(labelText: 'Suhu (°C)'), keyboardType: TextInputType.number),
          const SizedBox(height: 8),
          TextField(controller: _pulse, decoration: const InputDecoration(labelText: 'Nadi'), keyboardType: TextInputType.number),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submit,
              child: const Text('Selesaikan Triage'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    await DatabaseHelper.instance.updateVisitStatus(widget.visit.id, 'READY_FOR_DOCTOR');
    widget.onDone();
  }
}
