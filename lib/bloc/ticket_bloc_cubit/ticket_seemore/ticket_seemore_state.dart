part of 'ticket_seemore_cubit.dart';

enum StateStatus { init, loading, success, failure }

class TicketSeemoreState {
  final StateStatus status;
  final String mess;
  final List<dynamic> tags;
  final List<dynamic> labels;
  final List<dynamic> categorys;

  final String tag;
  final String label;
  final String category;
  TicketSeemoreState(
      {this.mess = '',
      this.label = '',
      this.labels = const [],
      this.category = '-',
      this.categorys = const [],
      this.tags = const [],
      this.status = StateStatus.init,
      this.tag = '-'});

  TicketSeemoreState copyWith(
      {StateStatus? status,
      String? mess,
      List<dynamic>? tags,
      List<dynamic>? labels,
      List<dynamic>? categorys,
      String? tag,
      String? category,
      String? label}) {
    return TicketSeemoreState(
      tag: tag ?? this.tag,
      label: label ?? this.label,
      labels: labels ?? this.labels,
      categorys: categorys ?? this.categorys,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      mess: mess ?? this.mess,
      status: status ?? this.status,
    );
  }
}
