class User {
  final String id;
  final String name;
  final String email;
  final String role; // receptionist, nurse, doctor, pharmacy, cashier, admin
  final String? specialty;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.specialty,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'specialty': specialty,
      };

  factory User.fromMap(Map<String, dynamic> map) => User(
        id: map['id'],
        name: map['name'],
        email: map['email'],
        role: map['role'],
        specialty: map['specialty'],
      );
}

class Patient {
  final String id;
  final String medicalRecordNo;
  final String name;
  final String? nik;
  final DateTime dateOfBirth;
  final String gender;
  final String? phone;
  final String? address;
  final String? bpjsNo;
  final DateTime createdAt;

  Patient({
    required this.id,
    required this.medicalRecordNo,
    required this.name,
    this.nik,
    required this.dateOfBirth,
    required this.gender,
    this.phone,
    this.address,
    this.bpjsNo,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'medical_record_no': medicalRecordNo,
        'name': name,
        'nik': nik,
        'date_of_birth': dateOfBirth.toIso8601String(),
        'gender': gender,
        'phone': phone,
        'address': address,
        'bpjs_no': bpjsNo,
        'created_at': createdAt.toIso8601String(),
      };

  factory Patient.fromMap(Map<String, dynamic> map) => Patient(
        id: map['id'],
        medicalRecordNo: map['medical_record_no'],
        name: map['name'],
        nik: map['nik'],
        dateOfBirth: DateTime.parse(map['date_of_birth']),
        gender: map['gender'],
        phone: map['phone'],
        address: map['address'],
        bpjsNo: map['bpjs_no'],
        createdAt: DateTime.parse(map['created_at']),
      );
}

class Visit {
  final String id;
  final String patientId;
  final String? doctorId;
  final String serviceType;
  final String status; // REGISTERED, IN_QUEUE, TRIAGE, EXAMINING, CLINICALLY_COMPLETED, DISPENSED, INVOICED, PAID, CLOSED
  final DateTime registeredAt;
  final String? queueNumber;
  final String? notes;

  Visit({
    required this.id,
    required this.patientId,
    this.doctorId,
    required this.serviceType,
    required this.status,
    required this.registeredAt,
    this.queueNumber,
    this.notes,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'patient_id': patientId,
        'doctor_id': doctorId,
        'service_type': serviceType,
        'status': status,
        'registered_at': registeredAt.toIso8601String(),
        'queue_number': queueNumber,
        'notes': notes,
      };

  factory Visit.fromMap(Map<String, dynamic> map) => Visit(
        id: map['id'],
        patientId: map['patient_id'],
        doctorId: map['doctor_id'],
        serviceType: map['service_type'],
        status: map['status'],
        registeredAt: DateTime.parse(map['registered_at']),
        queueNumber: map['queue_number'],
        notes: map['notes'],
      );
}

class TriageRecord {
  final String id;
  final String visitId;
  final String nurseId;
  final double? bloodPressureSystolic;
  final double? bloodPressureDiastolic;
  final double? temperature;
  final int? pulse;
  final int? respiratoryRate;
  final double? weight;
  final double? height;
  final String? complaint;
  final String status;
  final DateTime createdAt;

  TriageRecord({
    required this.id,
    required this.visitId,
    required this.nurseId,
    this.bloodPressureSystolic,
    this.bloodPressureDiastolic,
    this.temperature,
    this.pulse,
    this.respiratoryRate,
    this.weight,
    this.height,
    this.complaint,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'visit_id': visitId,
        'nurse_id': nurseId,
        'bp_systolic': bloodPressureSystolic,
        'bp_diastolic': bloodPressureDiastolic,
        'temperature': temperature,
        'pulse': pulse,
        'respiratory_rate': respiratoryRate,
        'weight': weight,
        'height': height,
        'complaint': complaint,
        'status': status,
        'created_at': createdAt.toIso8601String(),
      };

  factory TriageRecord.fromMap(Map<String, dynamic> map) => TriageRecord(
        id: map['id'],
        visitId: map['visit_id'],
        nurseId: map['nurse_id'],
        bloodPressureSystolic: map['bp_systolic'],
        bloodPressureDiastolic: map['bp_diastolic'],
        temperature: map['temperature'],
        pulse: map['pulse'],
        respiratoryRate: map['respiratory_rate'],
        weight: map['weight'],
        height: map['height'],
        complaint: map['complaint'],
        status: map['status'],
        createdAt: DateTime.parse(map['created_at']),
      );
}

class ClinicalEncounter {
  final String id;
  final String visitId;
  final String doctorId;
  final String? subjective;
  final String? objective;
  final String? assessment;
  final String? plan;
  final String status; // DRAFT, SIGNED
  final DateTime? signedAt;
  final DateTime createdAt;

  ClinicalEncounter({
    required this.id,
    required this.visitId,
    required this.doctorId,
    this.subjective,
    this.objective,
    this.assessment,
    this.plan,
    required this.status,
    this.signedAt,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'visit_id': visitId,
        'doctor_id': doctorId,
        'subjective': subjective,
        'objective': objective,
        'assessment': assessment,
        'plan': plan,
        'status': status,
        'signed_at': signedAt?.toIso8601String(),
        'created_at': createdAt.toIso8601String(),
      };

  factory ClinicalEncounter.fromMap(Map<String, dynamic> map) => ClinicalEncounter(
        id: map['id'],
        visitId: map['visit_id'],
        doctorId: map['doctor_id'],
        subjective: map['subjective'],
        objective: map['objective'],
        assessment: map['assessment'],
        plan: map['plan'],
        status: map['status'],
        signedAt: map['signed_at'] != null ? DateTime.parse(map['signed_at']) : null,
        createdAt: DateTime.parse(map['created_at']),
      );
}

class Medicine {
  final String id;
  final String name;
  final String? genericName;
  final String unit;
  final double price;
  final int stock;
  final DateTime? expiryDate;

  Medicine({
    required this.id,
    required this.name,
    this.genericName,
    required this.unit,
    required this.price,
    required this.stock,
    this.expiryDate,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'generic_name': genericName,
        'unit': unit,
        'price': price,
        'stock': stock,
        'expiry_date': expiryDate?.toIso8601String(),
      };

  factory Medicine.fromMap(Map<String, dynamic> map) => Medicine(
        id: map['id'],
        name: map['name'],
        genericName: map['generic_name'],
        unit: map['unit'],
        price: map['price'],
        stock: map['stock'],
        expiryDate: map['expiry_date'] != null ? DateTime.parse(map['expiry_date']) : null,
      );
}

class Prescription {
  final String id;
  final String visitId;
  final String encounterId;
  final String medicineId;
  final String medicineName;
  final int quantity;
  final String dosage;
  final String status; // PENDING, DISPENSED
  final DateTime createdAt;

  Prescription({
    required this.id,
    required this.visitId,
    required this.encounterId,
    required this.medicineId,
    required this.medicineName,
    required this.quantity,
    required this.dosage,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'visit_id': visitId,
        'encounter_id': encounterId,
        'medicine_id': medicineId,
        'medicine_name': medicineName,
        'quantity': quantity,
        'dosage': dosage,
        'status': status,
        'created_at': createdAt.toIso8601String(),
      };

  factory Prescription.fromMap(Map<String, dynamic> map) => Prescription(
        id: map['id'],
        visitId: map['visit_id'],
        encounterId: map['encounter_id'],
        medicineId: map['medicine_id'],
        medicineName: map['medicine_name'],
        quantity: map['quantity'],
        dosage: map['dosage'],
        status: map['status'],
        createdAt: DateTime.parse(map['created_at']),
      );
}

class Invoice {
  final String id;
  final String visitId;
  final double serviceFee;
  final double medicineFee;
  final double total;
  final String status; // UNPAID, PAID
  final DateTime createdAt;

  Invoice({
    required this.id,
    required this.visitId,
    required this.serviceFee,
    required this.medicineFee,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'visit_id': visitId,
        'service_fee': serviceFee,
        'medicine_fee': medicineFee,
        'total': total,
        'status': status,
        'created_at': createdAt.toIso8601String(),
      };

  factory Invoice.fromMap(Map<String, dynamic> map) => Invoice(
        id: map['id'],
        visitId: map['visit_id'],
        serviceFee: map['service_fee'],
        medicineFee: map['medicine_fee'],
        total: map['total'],
        status: map['status'],
        createdAt: DateTime.parse(map['created_at']),
      );
}
