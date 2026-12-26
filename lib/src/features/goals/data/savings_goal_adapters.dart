// How GoalContribution and SavingsGoal are stored on the device (Hive). The type id and the
// field numbers must never change: the data already saved on users'
// phones is read with them. A new field takes the next free number, and
// must be read as optional (older records don't have it).
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:flutter/material.dart';

class SavingsGoalAdapter extends TypeAdapter<SavingsGoal> {
  @override
  final int typeId = 10;

  @override
  SavingsGoal read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{
      for (int i = 0; i < n; i++) reader.readByte(): reader.read(),
    };
    return SavingsGoal(
      id: f[0] as String,
      name: f[1] as String,
      target: f[2] as double,
      currency: f[3] as Currency,
      deadline: f[4] as DateTime?,
      color: f[5] as Color,
      createdAt: f[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, SavingsGoal obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.target)
      ..writeByte(3)
      ..write(obj.currency)
      ..writeByte(4)
      ..write(obj.deadline)
      ..writeByte(5)
      ..write(obj.color)
      ..writeByte(6)
      ..write(obj.createdAt);
  }
}

class GoalContributionAdapter extends TypeAdapter<GoalContribution> {
  @override
  final int typeId = 11;

  @override
  GoalContribution read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{
      for (int i = 0; i < n; i++) reader.readByte(): reader.read(),
    };
    return GoalContribution(
      id: f[0] as String,
      goalId: f[1] as String,
      amount: f[2] as double,
      date: f[3] as DateTime,
      note: f[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, GoalContribution obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.goalId)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.note);
  }
}
