class Report {
  DataReport? data;
  Report({this.data});

  Report.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null ? DataReport.fromJson(json['data']) : null;
  }
}

class StatusColor {
  final String newData;
  final String open;
  final String pending;
  final String solved;
  @override
  String toString() {
    return 'StatusColor{newData: $newData, open: $open, pending: $pending, solved: $solved}';
  }

  StatusColor({this.newData = '', this.open = '', this.pending = '', this.solved = ''});
  const StatusColor.empty({this.newData = '', this.open = '', this.pending = '', this.solved = ''});

  factory StatusColor.fromJson(Map<String, dynamic> json) {
    return StatusColor(
        newData: json['new'] ?? "", open: json['open'] ?? "", pending: json['pending'] ?? "", solved: json['solved'] ?? "");
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['new'] = this.newData;
    data['open'] = this.open;
    data['pending'] = this.pending;
    data['solved'] = this.solved;
    return data;
  }
}

class Header {
  final int unsolved;
  final int newHeader;
  final int failSlaButNotSolved;
  final int notAssign;
  final int pending;
  final int solved;

  @override
  String toString() {
    return 'Header{unsolved: $unsolved, newHeader: $newHeader, failSlaButNotSolved: $failSlaButNotSolved, notAssign: $notAssign, pending: $pending, solved: $solved}';
  }

  Header(
      {this.unsolved = 0,
      this.newHeader = 0,
      this.failSlaButNotSolved = 0,
      this.notAssign = 0,
      this.pending = 0,
      this.solved = 0});
  const Header.empty(
      {this.unsolved = 0,
      this.newHeader = 0,
      this.failSlaButNotSolved = 0,
      this.notAssign = 0,
      this.pending = 0,
      this.solved = 0});

  factory Header.fromJson(Map<String, dynamic> json) {
    return Header(
        unsolved: json['unsolved'],
        newHeader: json['new'],
        failSlaButNotSolved: json['fail_sla_but_not_solved'],
        notAssign: json['not_assign'],
        pending: json['pending'],
        solved: json['solved']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['unsolved'] = this.unsolved;
    data['new'] = this.newHeader;
    data['fail_sla_but_not_solved'] = this.failSlaButNotSolved;
    data['not_assign'] = this.notAssign;
    data['pending'] = this.pending;
    data['solved'] = this.solved;
    return data;
  }
}

class DataReport {
  final Sla sla;
  final int failSlaButNotSolved;
  final int notAssign;

  @override
  String toString() {
    return 'DataReport{sla: $sla,Header ${header} statusColor: $statusColor, failSlaButNotSolved: $failSlaButNotSolved, notAssign: $notAssign, channel: $channel, newData: $newData, open: $open, pending: $pending, solved: $solved, closed: $closed,}';
  }

  final Channel channel;
  final int newData;
  final int open;
  final int pending;
  final int solved;
  final int closed;
  final StatusColor statusColor;
  final Header header;

  DataReport(
      {this.sla = const Sla.empty(),
      this.failSlaButNotSolved = 0,
      this.notAssign = 0,
      this.channel = const Channel.empty(),
      this.header = const Header.empty(),
      this.statusColor = const StatusColor.empty(),
      this.newData = 0,
      this.open = 0,
      this.pending = 0,
      this.solved = 0,
      this.closed = 0});
  const DataReport.empty(
      {this.sla = const Sla.empty(),
      this.statusColor = const StatusColor.empty(),
      this.failSlaButNotSolved = 0,
      this.header = const Header.empty(),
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
      header: json['header'] != null ? Header.fromJson(json['header']) : Header.empty(),
      open: json['open'],
      statusColor: (json['status_color'] != null) ? StatusColor.fromJson(json['status_color']) : StatusColor.empty(),
      pending: json['pending'],
      solved: json['solved'],
      closed: json['closed'],
    );
  }
}

class Sla {
  final int success;
  final int fail;
  final String sucessColor;
  final String failColor;

  Sla({this.success = 0, this.fail = 0, this.sucessColor = '', this.failColor = ''});
  const Sla.empty({this.success = 0, this.fail = 0, this.sucessColor = '', this.failColor = ''});

  factory Sla.fromJson(Map<String, dynamic> json) {
    return Sla(
        success: json['success'] ?? 0,
        fail: json['fail'] ?? 0,
        sucessColor: json['sucess_color'] ?? '',
        failColor: json['fail_color'] ?? '');
  }

  Map<String, dynamic> toJson() {
    final data = Map<String, dynamic>();
    data['success'] = this.success;
    data['fail'] = this.fail;
    data['sucess_color'] = this.fail;
    data['fail_color'] = this.fail;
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
  final String color;
  @override
  String toString() {
    return 'Web{total: $total, newWeb: $newWeb, open: $open, pending: $pending, solved: $solved, closed: $closed}';
  }

  Web({this.color = '', this.total = 0, this.newWeb = 0, this.open = 0, this.pending = 0, this.solved = 0, this.closed = 0});

  const Web.empty(
      {this.total = 0, this.color = '', this.newWeb = 0, this.open = 0, this.pending = 0, this.solved = 0, this.closed = 0});

  factory Web.fromJson(Map<String, dynamic> json) {
    return Web(
        total: json['total'] ?? 0,
        color: json['color'] ?? "",
        newWeb: json['new'] ?? 0,
        open: json['open'] ?? 0,
        pending: json['pending'] ?? 0,
        solved: json['solved'] ?? 0,
        closed: json['closed'] ?? 0);
  }
}
