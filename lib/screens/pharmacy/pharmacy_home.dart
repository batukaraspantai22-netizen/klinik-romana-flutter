import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/database/database_helper.dart';
import '../../models/models.dart';
import '../../providers/auth_provider.dart';

class PharmacyHome extends StatefulWidget {
  const PharmacyHome({super.key});

  @override
  State<PharmacyHome> createState() => _PharmacyHomeState();
}

class _PharmacyHomeState extends State<PharmacyHome> {
  List<Map<String, dynamic>> _pendingPrescriptions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final db = await DatabaseHelper.instance.database;
    final maps = await db.query('prescriptions', where: 'status = ?', whereArgs: ['PENDING']);
    setState(() {
      _pendingPrescriptions = maps;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Farmasi - Dispensing'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
          IconButton(icon: const Icon(Icons.logout), onPressed: () => auth.logout()),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _pendingPrescriptions.isEmpty
              ? const Center(child: Text('Tidak ada resep menunggu'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _pendingPrescriptions.length,
                  itemBuilder: (context, index) {
                    final p = _pendingPrescriptions[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(p['medicine_name'] ?? ''),
                        subtitle: Text('Jumlah: ${p['quantity']} • ${p['dosage']}'),
                        trailing: ElevatedButton(
                          onPressed: () => _dispense(p),
                          child: const Text('Serahkan'),
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Future<void> _dispense(Map<String, dynamic> prescription) async {
    final db = await DatabaseHelper.instance.database;
    await db.update('prescriptions', {'status': 'DISPENSED'}, where: 'id = ?', whereArgs: [prescription['id']]);

    final medId = prescription['medicine_id'];
    final meds = await db.query('medicines', where: 'id = ?', whereArgs: [medId]);
    if (meds.isNotEmpty) {
      final currentStock = meds.first['stock'] as int;
      final qty = prescription['quantity'] as int;
      await DatabaseHelper.instance.updateMedicineStock(medId, currentStock - qty);
    }

    await DatabaseHelper.instance.updateVisitStatus(prescription['visit_id'], 'DISPENSED');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Obat berhasil diserahkan')));
      _load();
    }
  }
}
