import 'package:betacrib_flutter/shared/enums/user_role.dart';

class UserModel {
  final int id;
  final String fullName;
  final String email;
  final String phone;
  final UserRole role;
  final String? avatar;
  final String status;
  final String kycStatus;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    this.avatar,
    required this.status,
    required this.kycStatus,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      fullName: json['full_name'],
      email: json['email'],
      phone: json['phone'],
      role: UserRole.fromString(json['role'] ?? 'tenant'),
      avatar: json['avatar'],
      status: json['status'] ?? 'active',
      kycStatus: json['kyc_status'] ?? 'not_started',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'role': role.name,
      'avatar': avatar,
      'status': status,
      'kyc_status': kycStatus,
    };
  }
}

class PropertyModel {
  final int id;
  final String title;
  final String description;
  final String address;
  final String city;
  final String state;
  final double? geoLat;
  final double? geoLng;
  final double rentAmount;
  final double cautionDeposit;
  final double agentFeePercent;
  final String propertyType;
  final String status;
  final int verifiedScore;
  final String? primaryImageUrl;
  final double ratingAverage;

  PropertyModel({
    required this.id,
    required this.title,
    required this.description,
    required this.address,
    required this.city,
    required this.state,
    this.geoLat,
    this.geoLng,
    required this.rentAmount,
    required this.cautionDeposit,
    required this.agentFeePercent,
    required this.propertyType,
    required this.status,
    required this.verifiedScore,
    this.primaryImageUrl,
    required this.ratingAverage,
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    String? img;
    if (json['media'] != null && (json['media'] as List).isNotEmpty) {
      img = json['media'][0]['file_path'];
    }

    return PropertyModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      address: json['address'],
      city: json['city'],
      state: json['state'],
      geoLat: json['geo_lat'] != null ? double.parse(json['geo_lat'].toString()) : null,
      geoLng: json['geo_lng'] != null ? double.parse(json['geo_lng'].toString()) : null,
      rentAmount: double.parse((json['rent_amount'] ?? 0.0).toString()),
      cautionDeposit: double.parse((json['caution_deposit'] ?? 0.0).toString()),
      agentFeePercent: double.parse((json['agent_fee_percent'] ?? 0.0).toString()),
      propertyType: json['property_type'] ?? 'apartment',
      status: json['status'] ?? 'active',
      verifiedScore: json['verified_score'] ?? 0,
      primaryImageUrl: img,
      ratingAverage: double.parse((json['rating_average'] ?? 0.0).toString()),
    );
  }
}

class WalletModel {
  final int id;
  final double availableBalance;
  final double escrowBalance;
  final double cautionBalance;
  final String currency;

  WalletModel({
    required this.id,
    required this.availableBalance,
    required this.escrowBalance,
    required this.cautionBalance,
    required this.currency,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      id: json['id'],
      availableBalance: double.parse((json['available_balance'] ?? 0.0).toString()),
      escrowBalance: double.parse((json['escrow_balance'] ?? 0.0).toString()),
      cautionBalance: double.parse((json['caution_balance'] ?? 0.0).toString()),
      currency: json['currency'] ?? 'NGN',
    );
  }
}

class LeaseModel {
  final int id;
  final PropertyModel property;
  final double rentAmount;
  final double cautionDeposit;
  final String startDate;
  final String endDate;
  final String status;
  final String escrowStatus;

  LeaseModel({
    required this.id,
    required this.property,
    required this.rentAmount,
    required this.cautionDeposit,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.escrowStatus,
  });

  factory LeaseModel.fromJson(Map<String, dynamic> json) {
    return LeaseModel(
      id: json['id'],
      property: PropertyModel.fromJson(json['property']),
      rentAmount: double.parse((json['rent_amount'] ?? 0.0).toString()),
      cautionDeposit: double.parse((json['caution_deposit'] ?? 0.0).toString()),
      startDate: json['start_date'],
      endDate: json['end_date'],
      status: json['status'] ?? 'draft',
      escrowStatus: json['escrow_status'] ?? 'none',
    );
  }
}

class InspectionModel {
  final int id;
  final int leaseId;
  final String propertyTitle;
  final String propertyAddress;
  final String tenantName;
  final String agentName;
  final String scheduledAt;
  final double? checkinLat;
  final double? checkinLng;
  final String status;
  final String? proofMediaPath;
  final String? pinVerifiedAt;

  InspectionModel({
    required this.id,
    required this.leaseId,
    required this.propertyTitle,
    required this.propertyAddress,
    required this.tenantName,
    required this.agentName,
    required this.scheduledAt,
    this.checkinLat,
    this.checkinLng,
    required this.status,
    this.proofMediaPath,
    this.pinVerifiedAt,
  });

  factory InspectionModel.fromJson(Map<String, dynamic> json) {
    return InspectionModel(
      id: json['id'],
      leaseId: json['lease_id'],
      propertyTitle: json['property_title'] ?? '',
      propertyAddress: json['property_address'] ?? '',
      tenantName: json['tenant_name'] ?? '',
      agentName: json['agent_name'] ?? '',
      scheduledAt: json['scheduled_at'],
      checkinLat: json['checkin_lat'] != null ? double.parse(json['checkin_lat'].toString()) : null,
      checkinLng: json['checkin_lng'] != null ? double.parse(json['checkin_lng'].toString()) : null,
      status: json['status'] ?? 'scheduled',
      proofMediaPath: json['proof_media_path'],
      pinVerifiedAt: json['pin_verified_at'],
    );
  }
}

class TransactionModel {
  final String uuid;
  final String type;
  final String category;
  final double amount;
  final String status;
  final String reference;
  final String? description;
  final String createdAt;

  TransactionModel({
    required this.uuid,
    required this.type,
    required this.category,
    required this.amount,
    required this.status,
    required this.reference,
    this.description,
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      uuid: json['uuid'] ?? '',
      type: json['type'] ?? 'debit',
      category: json['category'] ?? '',
      amount: double.parse((json['amount'] ?? 0.0).toString()),
      status: json['status'] ?? 'completed',
      reference: json['reference'] ?? '',
      description: json['description'],
      createdAt: json['created_at'] ?? '',
    );
  }
}

class DisputeModel {
  final int id;
  final String type;
  final String subject;
  final String message;
  final String status;
  final String? officialResponse;

  DisputeModel({
    required this.id,
    required this.type,
    required this.subject,
    required this.message,
    required this.status,
    this.officialResponse,
  });

  factory DisputeModel.fromJson(Map<String, dynamic> json) {
    return DisputeModel(
      id: json['id'],
      type: json['type'] ?? 'caution_deposit',
      subject: json['subject'] ?? '',
      message: json['message'] ?? '',
      status: json['status'] ?? 'open',
      officialResponse: json['official_response'],
    );
  }
}

class MaintenanceTicketModel {
  final int id;
  final String subject;
  final String description;
  final String priority;
  final String status;

  MaintenanceTicketModel({
    required this.id,
    required this.subject,
    required this.description,
    required this.priority,
    required this.status,
  });

  factory MaintenanceTicketModel.fromJson(Map<String, dynamic> json) {
    return MaintenanceTicketModel(
      id: json['id'],
      subject: json['subject'] ?? '',
      description: json['description'] ?? '',
      priority: json['priority'] ?? 'medium',
      status: json['status'] ?? 'pending',
    );
  }
}
