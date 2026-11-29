import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/database/database_helper.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';

class DoctorHome extends StatefulWidget {
  const DoctorHome({super.key});

  @override
  State<DoctorHome> createState() => _DoctorHomeState();
}

class _DoctorHomeState extends State<DoctorHome> {
  List<Visit> _readyPatients = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final visits = await DatabaseHelper.instance.getVisitsByStatus('READY_FOR_DOCTOR');
    setState(() {
      _readyPatients = visits;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dokter - Pemeriksaan'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
          IconButton(icon: const Icon(Icons.logout), onPressed: () => auth.logout()),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _readyPatients.isEmpty
              ? const Center(child: Text('Tidak ada pasien siap diperiksa'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _readyPatients.length,
                  itemBuilder: (context, index) {
                    final visit = _readyPatients[index];
                    return FutureBuilder<Patient?>(
                      future: DatabaseHelper.instance.getPatientById(visit.patientId),
                      builder: (context, snapshot) {
                        final patient = snapshot.data;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            title: Text(patient?.name ?? '...'),
                            subtitle: Text('Antrian: ${visit.queueNumber}'),
                            trailing: ElevatedButton(
                              onPressed: () => _openExamination(visit, patient),
                              child: const Text('Periksa'),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }

  void _openExamination(Visit visit, Patient? patient) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => ExaminationForm(
        visit: visit,
        patient: patient,
        onDone: () {
          Navigator.pop(ctx);
          _load();
        },
      ),
    );
  }
}

class ExaminationForm extends StatefulWidget {
  final Visit visit;
  final Patient? patient;
  final VoidCallback onDone;

  const ExaminationForm({super.key, required this.visit, required this.patient, required this.onDone});

  @override
  State<ExaminationForm> createState() => _ExaminationFormState();
}

class _ExaminationFormState extends State<ExaminationForm> {
  final _subjective = TextEditingController();
  final _assessment = TextEditingController();
  final _plan = TextEditingController();
  List<Medicine> _medicines = [];
  Medicine? _selectedMed;
  final _qtyController = TextEditingController(text: '10');
  final _dosageController = TextEditingController(text: '3x1');

  @override
  void initState() {
    super.initState();
    _loadMeds();
  }

  Future<void> _loadMeds() async {
    final meds = await DatabaseHelper.instance.getAllMedicines();
    setState(() => _medicines = meds);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pemeriksaan: ${widget.patient?.name ?? ''}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(controller: _subjective, decoration: const InputDecoration(labelText: 'Anamnesis / Keluhan'), maxLines: 2),
            const SizedBox(height: 8),
            TextField(controller: _assessment, decoration: const InputDecoration(labelText: 'Diagnosis'), maxLines: 2),
            const SizedBox(height: 8),
            TextField(controller: _plan, decoration: const InputDecoration(labelText: 'Rencana Terapi'), maxLines: 2),
            const SizedBox(height: 16),
            const Text('Resep Obat (opsional)', style: TextStyle(fontWeight: FontWeight.w600)),
            DropdownButtonFormField<Medicine>(
              value: _selectedMed,
              hint: const Text('Pilih obat'),
              items: _medicines.map((m) => DropdownMenuItem(value: m, child: Text('${m.name} (stok: ${m.stock})'))).toList(),
              onChanged: (m) => setState(() => _selectedMed = m),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: TextField(controller: _qtyController, decoration: const InputDecoration(labelText: 'Jumlah'), keyboardType: TextInputType.number)),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: _dosageController, decoration: const InputDecoration(labelText: 'Dosis'))),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _signAndComplete,
                child: const Text('Sahkan Pemeriksaan'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _signAndComplete() async {
    final encounterId = const Uuid().v4();

    if (_selectedMed != null) {
      final prescription = Prescription(
        id: const Uuid().v4(),
        visitId: widget.visit.id,
        encounterId: encounterId,
        medicineId: _selectedMed!.id,
        medicineName: _selectedMed!.name,
        quantity: int.tryParse(_qtyController.text) ?? 1,
        dosage: _dosageController.text,
        status: 'PENDING',
        createdAt: DateTime.now(),
      );
      final db = await DatabaseHelper.instance.database;
      await db.insert('prescriptions', prescription.toMap());
    }

    await DatabaseHelper.instance.updateVisitStatus(widget.visit.id, 'CLINICALLY_COMPLETED');
    widget.onDone();
  }
}
