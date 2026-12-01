import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';

enum InviteRole {

  employee,
  head;

  @override
  String toString() {
    return name;
  }

  static InviteRole fromString(String role) {
    switch (role) {
      case 'employee':
        return .employee;
      case 'head':
        return .head;
      default:
        throw ErrorDescription('Not a role');
    }
  }
}

class Invite {

  String depId;
  String id;

  DateTime expiryDate;
  DateTime createdAt;
  String createdBy;

  InviteRole role;
  bool isUsed;

  Invite(this.depId, this.id, this.expiryDate, this.createdAt, this.createdBy,
      this.role, this.isUsed);

  factory Invite.fromMap(Map<String, dynamic> map, String id) {
    return Invite(
      map['depId'],
      id,
        (map['expiryDate'] as Timestamp).toDate(),
        (map['createdAt'] as Timestamp).toDate(),
      map['createdBy'],
      InviteRole.fromString(map['role']),
      map['isUsed']
    );
  }

  Map<String, dynamic> toMap() {
    return{
      'expiryDate': Timestamp.fromDate(createdAt),
      'createdAt': Timestamp.fromDate(createdAt),
      'createdBy': createdBy,
      'depId': depId,
      'role': role.toString(),
      'isUsed': false,
    };
  }
}