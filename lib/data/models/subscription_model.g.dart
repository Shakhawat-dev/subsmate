part of 'subscription_model.dart';

class SubscriptionModelAdapter extends TypeAdapter<SubscriptionModel> {
  @override
  final int typeId = 0;

  @override
  SubscriptionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SubscriptionModel(
      id: fields[0] as String,
      name: fields[1] as String,
      amount: fields[2] as double,
      currency: fields[3] as String,
      category: fields[4] as String,
      startDate: fields[5] as DateTime,
      billingCycleIndex: fields[6] as int,
      isInstallment: fields[7] as bool,
      totalPayments: fields[8] as int?,
      paymentsMade: fields[9] as int? ?? 0,
    );
  }

  @override
  void write(BinaryWriter writer, SubscriptionModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.currency)
      ..writeByte(4)
      ..write(obj.category)
      ..writeByte(5)
      ..write(obj.startDate)
      ..writeByte(6)
      ..write(obj.billingCycleIndex)
      ..writeByte(7)
      ..write(obj.isInstallment)
      ..writeByte(8)
      ..write(obj.totalPayments)
      ..writeByte(9)
      ..write(obj.paymentsMade);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubscriptionModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
