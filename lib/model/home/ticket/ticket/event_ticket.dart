class NewEvent {
  String? eventTitle;
  String? eventType;
  String? note;
  String? eventLocation;
  String? remindTime;
  String? remindType;
  int? eventId;
  int? ticketId;

  NewEvent(
      {this.eventId,
      this.eventTitle,
      this.eventType,
      this.note,
      this.eventLocation,
      this.remindTime,
      this.remindType,
      this.ticketId});
}
