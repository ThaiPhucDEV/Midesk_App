import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:midesk/model/home/ticket/ticket2/tickets.dart';

part 'details_ticket_state.dart';

class DetailsTicketDartCubit extends Cubit<DetailsTicketDartState> {
  DetailsTicketDartCubit() : super(DetailsTicketInitial());
}
