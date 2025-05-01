class NewEvent {
  String? eventTitle;
  String? eventType;
  String? note;
  String? eventLocation;
  String? assignTeam;
  String? assignAgent;

  String? remindTime;
  String? remindType;
  int? eventId;
  int? ticketId;

  NewEvent(
      {this.eventTitle,
      this.eventType,
      this.note,
      this.eventLocation,
      this.assignTeam,
      this.assignAgent,
      this.remindTime,
      this.remindType,
      this.eventId,
      this.ticketId});
}
