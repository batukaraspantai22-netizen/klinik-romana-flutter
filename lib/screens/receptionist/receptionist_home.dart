import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/database/database_helper.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../core/theme/app_theme.dart';

class ReceptionistHome extends StatefulWidget {
  const ReceptionistHome({super.key});

  @override
  State<ReceptionistHome> createState() => _ReceptionistHomeState();
}

class _ReceptionistHomeState extends State<ReceptionistHome> {
  List<Patient> _patients = [];
  List<Visit> _todayVisits = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final patients = await DatabaseHelper.instance.getAllPatients();
    final visits = await DatabaseHelper.instance.getAllVisits();
    setState(() {
      _patients = patients;
      _todayVisits = visits.where((v) => v.registeredAt.day == DateTime.now().day).toList();
      _loading = false;
    });
  }

  void _showRegisterDialog() {
    showDialog(
      context: context,
      builder: (ctx) => const RegisterPatientDialog(),
    ).then((_) => _loadData());
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resepsionis'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => auth.logout(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showRegisterDialog,
        icon: const Icon(Icons.person_add),
        label: const Text('Registrasi Pasien'),
        backgroundColor: AppTheme.accentTeal,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _StatCard(
                    title: 'Pasien Terdaftar',
                    value: '${_patients.length}',
                    icon: Icons.people_outline,
                    color: AppTheme.primaryNavy,
                  ),
                  const SizedBox(height: 12),
                  _StatCard(
                    title: 'Kunjungan Hari Ini',
                    value: '${_todayVisits.length}',
                    icon: Icons.today_outlined,
                    color: AppTheme.accentTeal,
                  ),
                  const SizedBox(height: 24),
                  const Text('Pasien Terbaru', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  if (_patients.isEmpty)
                    const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('Belum ada pasien')))
                  else
                    ..._patients.take(10).map((p) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppTheme.softTeal,
                              child: Text(p.name[0].toUpperCase(), style: const TextStyle(color: AppTheme.primaryNavy, fontWeight: FontWeight.bold)),
                            ),
                            title: Text(p.name),
                            subtitle: Text('RM: ${p.medicalRecordNo} • ${p.gender}'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              _createVisitForPatient(p);
                            },
                          ),
                        )),
                ],
              ),
            ),
    );
  }

  void _createVisitForPatient(Patient patient) async {
    final visitId = const Uuid().v4();
    final queueNum = 'A${(_todayVisits.length + 1).toString().padLeft(3, '0')}';
    final visit = Visit(
      id: visitId,
      patientId: patient.id,
      serviceType: 'Rawat Jalan Umum',
      status: 'IN_QUEUE',
      registeredAt: DateTime.now(),
      queueNumber: queueNum,
    );
    await DatabaseHelper.instance.insertVisit(visit);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kunjungan dibuat. Antrian: $queueNum')),
      );
      _loadData();
    }
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: AppTheme.textSecondary)),
                  Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryNavy)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RegisterPatientDialog extends StatefulWidget {
  const RegisterPatientDialog({super.key});

  @override
  State<RegisterPatientDialog> createState() => _RegisterPatientDialogState();
}

class _RegisterPatientDialogState extends State<RegisterPatientDialog> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _nikController = TextEditingController();
  String _gender = 'Laki-laki';
  DateTime _dob = DateTime(1990);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Registrasi Pasien Baru'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nama Lengkap')),
            const SizedBox(height: 8),
            TextField(controller: _nikController, decoration: const InputDecoration(labelText: 'NIK (opsional)')),
            const SizedBox(height: 8),
            TextField(controller: _phoneController, decoration: const InputDecoration(labelText: 'No. HP')),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _gender,
              items: const [
                DropdownMenuItem(value: 'Laki-laki', child: Text('Laki-laki')),
                DropdownMenuItem(value: 'Perempuan', child: Text('Perempuan')),
              ],
              onChanged: (v) => setState(() => _gender = v!),
              decoration: const InputDecoration(labelText: 'Jenis Kelamin'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        ElevatedButton(
          onPressed: () async {
            if (_nameController.text.isEmpty) return;
            final id = const Uuid().v4();
            final rm = 'RM-${DateTime.now().year}-${id.substring(0, 4).toUpperCase()}';
            final patient = Patient(
              id: id,
              medicalRecordNo: rm,
              name: _nameController.text,
              nik: _nikController.text.isEmpty ? null : _nikController.text,
              dateOfBirth: _dob,
              gender: _gender,
              phone: _phoneController.text,
              createdAt: DateTime.now(),
            );
            await DatabaseHelper.instance.insertPatient(patient);
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
