class Report {
  DataReport? data;
  Report({this.data});

  Report.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null ? DataReport.fromJson(json['data']) : null;
  }
}

class DataReport {
  final Sla sla;
  final int failSlaButNotSolved;
  final int notAssign;
  final Channel channel;
  final int newData;
  final int open;
  final int pending;
  final int solved;
  final int closed;

  DataReport(
      {this.sla = const Sla.empty(),
      this.failSlaButNotSolved = 0,
      this.notAssign = 0,
      this.channel = const Channel.empty(),
      this.newData = 0,
      this.open = 0,
      this.pending = 0,
      this.solved = 0,
      this.closed = 0});
  const DataReport.empty(
      {this.sla = const Sla.empty(),
      this.failSlaButNotSolved = 0,
      this.notAssign = 0,
      this.channel = const Channel.empty(),
      this.newData = 0,
      this.open = 0,
      this.pending = 0,
      this.solved = 0,
      this.closed = 0});

  factory DataReport.fromJson(Map<String, dynamic> json) {
    return DataReport(
      sla: json['sla'] != null ? Sla.fromJson(json['sla']) : Sla.empty(),
      failSlaButNotSolved: json['fail_sla_but_not_solved'],
      notAssign: json['not_assign'],
      channel: json['channel'] != null ? Channel.fromJson(json['channel']) : Channel.empty(),
      newData: json['new'],
      open: json['open'],
      pending: json['pending'],
      solved: json['solved'],
      closed: json['closed'],
    );
  }

  @override
  String toString() {
    return 'DataReport{sla: $sla, failSlaButNotSolved: $failSlaButNotSolved, notAssign: $notAssign, channel: $channel, newData: $newData, open: $open, pending: $pending, solved: $solved, closed: $closed}';
  }
}

class Sla {
  final int success;
  final int fail;

  Sla({this.success = 0, this.fail = 0});
  const Sla.empty({this.success = 0, this.fail = 0});

  factory Sla.fromJson(Map<String, dynamic> json) {
    return Sla(success: json['success'] ?? 0, fail: json['fail'] ?? 0);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['success'] = this.success;
    data['fail'] = this.fail;
    return data;
  }
}

class Channel {
  final Web web;
  final Web chat;
  final Web facebook;
  final Web zalo;
  final Web email;
  final Web voice;
  final Web sms;
  final Web api;
  final Web webform;
  final Web event;
  final Web instagram;

  @override
  String toString() {
    return 'Channel{web: $web, chat: $chat, facebook: $facebook, zalo: $zalo, email: $email, voice: $voice, sms: $sms, api: $api, webform: $webform, event: $event, instagram: $instagram}';
  }

  Channel(
      {this.web = const Web.empty(),
      this.chat = const Web.empty(),
      this.facebook = const Web.empty(),
      this.zalo = const Web.empty(),
      this.email = const Web.empty(),
      this.voice = const Web.empty(),
      this.sms = const Web.empty(),
      this.api = const Web.empty(),
      this.webform = const Web.empty(),
      this.event = const Web.empty(),
      this.instagram = const Web.empty()});
  const Channel.empty(
      {this.web = const Web.empty(),
      this.chat = const Web.empty(),
      this.facebook = const Web.empty(),
      this.zalo = const Web.empty(),
      this.email = const Web.empty(),
      this.voice = const Web.empty(),
      this.sms = const Web.empty(),
      this.api = const Web.empty(),
      this.webform = const Web.empty(),
      this.event = const Web.empty(),
      this.instagram = const Web.empty()});

  factory Channel.fromJson(Map<String, dynamic> json) {
    return Channel(
      web: json['web'] != null ? Web.fromJson(json['web']) : Web.empty(),
      chat: json['chat'] != null ? Web.fromJson(json['chat']) : Web.empty(),
      facebook: json['facebook'] != null ? Web.fromJson(json['facebook']) : Web.empty(),
      zalo: json['zalo'] != null ? Web.fromJson(json['zalo']) : Web.empty(),
      email: json['email'] != null ? Web.fromJson(json['email']) : Web.empty(),
      voice: json['voice'] != null ? Web.fromJson(json['voice']) : Web.empty(),
      sms: json['sms'] != null ? Web.fromJson(json['sms']) : Web.empty(),
      api: json['api'] != null ? Web.fromJson(json['api']) : Web.empty(),
      webform: json['webform'] != null ? Web.fromJson(json['webform']) : Web.empty(),
      event: json['event'] != null ? Web.fromJson(json['event']) : Web.empty(),
      instagram: json['instagram'] != null ? Web.fromJson(json['instagram']) : Web.empty(),
    );
  }
}

class Web {
  final int total;
  final int newWeb;
  final int open;
  final int pending;
  final int solved;
  final int closed;
  @override
  String toString() {
    return 'Web{total: $total, newWeb: $newWeb, open: $open, pending: $pending, solved: $solved, closed: $closed}';
  }

  Web({this.total = 0, this.newWeb = 0, this.open = 0, this.pending = 0, this.solved = 0, this.closed = 0});

  const Web.empty({this.total = 0, this.newWeb = 0, this.open = 0, this.pending = 0, this.solved = 0, this.closed = 0});

  factory Web.fromJson(Map<String, dynamic> json) {
    return Web(
      total: json['total'],
      newWeb: json['new'],
      open: json['open'],
      pending: json['pending'],
      solved: json['solved'],
      closed: json['closed'],
    );
  }
}
