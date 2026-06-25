import 'package:equatable/equatable.dart';
import '../../../../core/constants/enums.dart';

/// 提醒配置实体
class ReminderConfig extends Equatable {
  final String id;
  final String collectionId;
  final ReminderFrequency frequency;
  final List<String> times;  // 提醒时间列表，格式: "HH:mm"
  final bool isEnabled;
  final DateTime? lastTriggeredAt;

  const ReminderConfig({
    required this.id,
    required this.collectionId,
    required this.frequency,
    required this.times,
    this.isEnabled = true,
    this.lastTriggeredAt,
  });

  /// 创建副本
  ReminderConfig copyWith({
    String? id,
    String? collectionId,
    ReminderFrequency? frequency,
    List<String>? times,
    bool? isEnabled,
    DateTime? lastTriggeredAt,
  }) {
    return ReminderConfig(
      id: id ?? this.id,
      collectionId: collectionId ?? this.collectionId,
      frequency: frequency ?? this.frequency,
      times: times ?? this.times,
      isEnabled: isEnabled ?? this.isEnabled,
      lastTriggeredAt: lastTriggeredAt ?? this.lastTriggeredAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        collectionId,
        frequency,
        times,
        isEnabled,
        lastTriggeredAt,
      ];
}
