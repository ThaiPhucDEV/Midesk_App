class User {
  String? access_token;
  String? token_type;
  int? expires_in;
  DataUser? data_user;
  Permissions? permissions;
  //final Roles? roles;
  //final List<String>? department;

  User(
      {this.access_token,
      this.token_type,
      this.expires_in,
      this.data_user,
      required this.permissions});

  factory User.fromJson(Map<String, dynamic> jsonData) {
    return User(
        access_token: jsonData['access_token'],
        token_type: jsonData['token_type'],
        expires_in: jsonData['expires_in'],
        permissions: jsonData['permissions'] != null
            ? Permissions.fromJson(jsonData['permissions'])
            : null,
        data_user: DataUser.fromRawJson(jsonData['data_user']));
  }
  Map<String, dynamic> toJson() {
    return {
      "access_token": access_token,
      "token_type": token_type,
      "expires_in": expires_in,
      "data_user": data_user,
      "permissions": permissions?.toJson()
    };
  }
}

class DataUser {
  final int? agent_id;
  final String? email;
  final String? firstname;
  final String? lastname;
  final String? fullname;
  final String? level;
  final String? extension;

  DataUser(
      {this.agent_id,
      this.email,
      this.firstname,
      this.lastname,
      this.fullname,
      this.level,
      this.extension});

  factory DataUser.fromRawJson(Map<String, dynamic> jsonData) {
    return DataUser(
        agent_id: jsonData['agent_id'],
        email: jsonData['email'],
        firstname: jsonData['firstname'],
        lastname: jsonData['lastname'],
        fullname: jsonData['fullname'],
        level: jsonData['level'],
        extension: jsonData['extension']);
  }
  Map<String, dynamic> toJson() {
    return {
      "agent_id": agent_id,
      "email": email,
      "firstname": firstname,
      "lastname": lastname,
      "fullname": fullname,
      "level": level,
      "extension": extension
    };
  }
}

class Roles {
  final String? name;
  List<String>? type;

  Roles({this.name, this.type});

  factory Roles.fromRawJson(Map<String, dynamic> jsonData) {
    return Roles(
      name: jsonData['agent_id'],
      type: jsonData['email'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "type": type,
    };
  }
}

class Permissions {
  List<dynamic>? dashboardCskh;
  // List<String>? reportCskh;
  // List<String>? dashboard;
  // List<String>? timeline;
  // List<String>? social;
  // List<String>? otherEvent;
  // List<String>? order;
  // List<String>? orderEvent;
  // List<String>? agent;
  // List<String>? customer;
  // List<String>? product;
  // List<String>? contact;
  // List<String>? report;
  // List<String>? setting;
  // List<String>? monitorChat;
  // List<String>? agentTelesales;
  // List<String>? ticketGoogleDrive;
  // List<String>? ticketOneDrive;
  // List<String>? qaScore;
  // List<String>? qaComplain;
  // List<String>? systemAccount;
  // List<String>? timeWork;
  // List<String>? datashow;
  // List<String>? whitelistIp;
  // List<String>? user;
  // List<String>? team;
  // List<String>? role;
  // List<String>? premade;
  // List<String>? systemTag;
  // List<String>? displayConfig;
  // List<String>? customerGroup;
  // List<String>? customField;
  // List<String>? macro;
  // List<String>? eventSetting;
  // List<String>? survey;
  // List<String>? ticketLabel;
  // List<String>? ticketCategory;
  // List<String>? ticketTrigger;
  // List<String>? sLA;
  // List<String>? ticketNotes;
  // List<String>? ticketNotify;
  // List<String>? automations;
  // List<String>? systemChat;
  // List<String>? channelFacebook;
  // List<String>? channelApi;
  // List<String>? callCenter;
  // List<String>? webrtc;
  // List<String>? keyApi;
  // List<String>? mail;
  // List<String>? sms;
  // List<String>? webform;
  // List<String>? storeManager;
  // List<String>? omsDiscount;
  // List<String>? googleDrive;
  // List<String>? oneDrive;
  // List<String>? callback;
  // List<String>? event;
  // List<String>? zaloSms;
  // List<String>? zaloCall;
  // List<String>? overtimeReply;
  // List<String>? reasonOfflineChat;
  // List<String>? popupReasonOfflineChat;
  // List<String>? reportTicket;
  // List<String>? reportTicketDetail;
  // List<String>? reportTicketTrend;
  // List<String>? reportTicketStatistics;
  // List<String>? reportSla;
  // List<String>? reportTicketKpi;
  // List<String>? kpiGeneral;
  // List<String>? kpiTeamAgent;
  // List<String>? kpiHistoryAgent;
  // List<String>? reportKpi;
  // List<String>? cusAnalysis;
  // List<String>? reportCategory;
  // List<String>? reportCategoryByChannelStatus;
  // List<String>? reportCategoryByTag;
  // List<String>? reportCatTag;
  // List<String>? reportMarketing;
  // List<String>? ccPostSurvey;
  // List<String>? reportCall;
  // List<String>? detailCall;
  // List<String>? satisSurvey;
  // List<String>? reportSales;
  // List<String>? orderSummary;
  // List<String>? reportFb;
  // List<String>? reportFbOverview;
  // List<String>? reportFbDetail;
  // List<String>? reportTelesales;
  // List<String>? telesalesCampaign;
  // List<String>? telesalesAgentOb;
  // List<String>? telesalesCampaignResult;
  // List<String>? telesalesSurvey;
  // List<String>? kpiSla;
  // List<String>? reportQa;
  // List<String>? visitMonitor;
  // List<String>? callStatus;
  // List<String>? queueStatus;
  // List<String>? systemStatus;
  // List<String>? serviceLevel;
  // List<String>? inboundStatus;
  // List<String>? outboundStatus;
  // List<String>? wallboard;
  // List<String>? wallboard1;
  // List<String>? wallboard2;
  // List<String>? wallboard3;
  // List<String>? wallboard4;
  // List<String>? actionMonitChat;
  // List<String>? manageApps;
  // List<String>? qaApps;
  // List<String>? knowledgeBase;
  // List<String>? qrCode;
  // List<String>? mitax;
  // List<String>? misms;
  // List<String>? mizns;
  // List<String>? facebookMarketing;
  // List<String>? emailMarketing;
  // List<String>? emailMailchimp;
  // List<String>? emailGetresponse;
  // List<String>? telesales;
  // List<String>? zopim;

  Permissions({
    this.dashboardCskh,
    // this.reportCskh,
    // this.dashboard,
    // this.timeline,
    // this.social,
    // this.otherEvent,
    // this.order,
    // this.orderEvent,
    // this.agent,
    // this.customer,
    // this.product,
    // this.contact,
    // this.report,
    // this.setting,
    // this.monitorChat,
    // this.agentTelesales,
    // this.ticketGoogleDrive,
    // this.ticketOneDrive,
    // this.qaScore,
    // this.qaComplain,
    // this.systemAccount,
    // this.timeWork,
    // this.datashow,
    // this.whitelistIp,
    // this.user,
    // this.team,
    // this.role,
    // this.premade,
    // this.systemTag,
    // this.displayConfig,
    // this.customerGroup,
    // this.customField,
    // this.macro,
    // this.eventSetting,
    // this.survey,
    // this.ticketLabel,
    // this.ticketCategory,
    // this.ticketTrigger,
    // this.sLA,
    // this.ticketNotes,
    // this.ticketNotify,
    // this.automations,
    // this.systemChat,
    // this.channelFacebook,
    // this.channelApi,
    // this.callCenter,
    // this.webrtc,
    // this.keyApi,
    // this.mail,
    // this.sms,
    // this.webform,
    // this.storeManager,
    // this.omsDiscount,
    // this.googleDrive,
    // this.oneDrive,
    // this.callback,
    // this.event,
    // this.zaloSms,
    // this.zaloCall,
    // this.overtimeReply,
    // this.reasonOfflineChat,
    // this.popupReasonOfflineChat,
    // this.reportTicket,
    // this.reportTicketDetail,
    // this.reportTicketTrend,
    // this.reportTicketStatistics,
    // this.reportSla,
    // this.reportTicketKpi,
    // this.kpiGeneral,
    // this.kpiTeamAgent,
    // this.kpiHistoryAgent,
    // this.reportKpi,
    // this.cusAnalysis,
    // this.reportCategory,
    // this.reportCategoryByChannelStatus,
    // this.reportCategoryByTag,
    // this.reportCatTag,
    // this.reportMarketing,
    // this.ccPostSurvey,
    // this.reportCall,
    // this.detailCall,
    // this.satisSurvey,
    // this.reportSales,
    // this.orderSummary,
    // this.reportFb,
    // this.reportFbOverview,
    // this.reportFbDetail,
    // this.reportTelesales,
    // this.telesalesCampaign,
    // this.telesalesAgentOb,
    // this.telesalesCampaignResult,
    // this.telesalesSurvey,
    // this.kpiSla,
    // this.reportQa,
    // this.visitMonitor,
    // this.callStatus,
    // this.queueStatus,
    // this.systemStatus,
    // this.serviceLevel,
    // this.inboundStatus,
    // this.outboundStatus,
    // this.wallboard,
    // this.wallboard1,
    // this.wallboard2,
    // this.wallboard3,
    // this.wallboard4,
    // this.actionMonitChat,
    // this.manageApps,
    // this.qaApps,
    // this.knowledgeBase,
    // this.qrCode,
    // this.mitax,
    // this.misms,
    // this.mizns,
    // this.facebookMarketing,
    // this.emailMarketing,
    // this.emailMailchimp,
    // this.emailGetresponse,
    // this.telesales,
    // this.zopim
  });

  Permissions.fromJson(Map<String, dynamic> json) {
    dashboardCskh = json['dashboard_cskh'] ?? [];
    // reportCskh = json['report_cskh'] ?? [""];
    // dashboard = json['dashboard'] ?? [""];
    // timeline = json['timeline'] ?? [""];
    // social = json['social'] ?? [""];
    // otherEvent = json['other_event'] ?? [""];
    // order = json['order'] ?? [""];
    // orderEvent = json['order_event'] ?? [""];
    // agent = json['agent'] ?? [""];
    // customer = json['customer'] ?? [""];
    // product = json['product'] ?? [""];
    // contact = json['contact'] ?? [""];
    // report = json['report'] ?? [""];
    // setting = json['setting'] ?? [""];
    // monitorChat = json['monitor_chat'] ?? [""];
    // agentTelesales = json['agent_telesales'] ?? [""];
    // ticketGoogleDrive = json['ticket_google_drive'] ?? [""];
    // ticketOneDrive = json['ticket_one_drive'] ?? [""];
    // qaScore = json['qa_score'] ?? [""];
    // qaComplain = json['qa_complain'] ?? [""];
    // systemAccount = json['system_account'] ?? [""];
    // timeWork = json['time_work'] ?? [""];
    // datashow = json['datashow'] ?? [""];
    // whitelistIp = json['whitelist_ip'] ?? [""];
    // user = json['user'] ?? [""];
    // team = json['team'] ?? [""];
    // role = json['role'] ?? [""];
    // premade = json['premade'] ?? [""];
    // systemTag = json['system_tag'] ?? [""];
    // displayConfig = json['display_config'] ?? [""];
    // customerGroup = json['customer_group'] ?? [""];
    // customField = json['custom_field'] ?? [""];
    // macro = json['macro'] ?? [""];
    // eventSetting = json['event_setting'] ?? [""];
    // survey = json['survey'] ?? [""];
    // ticketLabel = json['ticket_label'] ?? [""];
    // ticketCategory = json['ticket_category'] ?? [""];
    // ticketTrigger = json['ticket_trigger'] ?? [""];
    // sLA = json['SLA'] ?? [""];
    // ticketNotes = json['ticket_notes'] ?? [""];
    // ticketNotify = json['ticket_notify'] ?? [""];
    // automations = json['automations'] ?? [""];
    // systemChat = json['system_chat'] ?? [""];
    // channelFacebook = json['channel_facebook'] ?? [""];
    // channelApi = json['channel_api'] ?? [""];
    // callCenter = json['call_center'] ?? [""];
    // webrtc = json['webrtc'] ?? [""];
    // keyApi = json['key_api'] ?? [""];
    // mail = json['mail'] ?? [""];
    // sms = json['sms'] ?? [""];
    // webform = json['webform'] ?? [""];
    // storeManager = json['store_manager'] ?? [""];
    // omsDiscount = json['oms_discount'] ?? [""];
    // googleDrive = json['google_drive'] ?? [""];
    // oneDrive = json['one_drive'] ?? [""];
    // callback = json['callback'] ?? [""];
    // event = json['event'] ?? [""];
    // zaloSms = json['zalo_sms'] ?? [""];
    // zaloCall = json['zalo_call'] ?? [""];
    // overtimeReply = json['overtime_reply'] ?? [""];
    // reasonOfflineChat = json['reason_offline_chat'] ?? [""];
    // popupReasonOfflineChat = json['popup_reason_offline_chat'] ?? [""];
    // reportTicket = json['report_ticket'] ?? [""];
    // reportTicketDetail = json['report_ticket_detail'] ?? [""];
    // reportTicketTrend = json['report_ticket_trend'] ?? [""];
    // reportTicketStatistics = json['report_ticket_statistics'] ?? [""];
    // reportSla = json['report_sla'] ?? [""];
    // reportTicketKpi = json['report_ticket_kpi'] ?? [""];
    // kpiGeneral = json['kpi_general'] ?? [""];
    // kpiTeamAgent = json['kpi_team_agent'] ?? [""];
    // kpiHistoryAgent = json['kpi_history_agent'] ?? [""];
    // reportKpi = json['report_kpi'] ?? [""];
    // cusAnalysis = json['cus_analysis'] ?? [""];
    // reportCategory = json['report_category'] ?? [""];
    // reportCategoryByChannelStatus =
    //     json['report_category_by_channel_status'] ?? [""];
    // reportCategoryByTag = json['report_category_by_tag'] ?? [""];
    // reportCatTag = json['report_cat_tag'] ?? [""];
    // reportMarketing = json['report_marketing'] ?? [""];
    // ccPostSurvey = json['cc_post_survey'] ?? [""];
    // reportCall = json['report_call'] ?? [""];
    // detailCall = json['detail_call'] ?? [""];
    // satisSurvey = json['satis_survey'] ?? [""];
    // reportSales = json['report_sales'] ?? [""];
    // orderSummary = json['order_summary'] ?? [""];
    // reportFb = json['report_fb'] ?? [""];
    // reportFbOverview = json['report_fb_overview'] ?? [""];
    // reportFbDetail = json['report_fb_detail'] ?? [""];
    // reportTelesales = json['report_telesales'] ?? [""];
    // telesalesCampaign = json['telesales_campaign'] ?? [""];
    // telesalesAgentOb = json['telesales_agent_ob'] ?? [""];
    // telesalesCampaignResult = json['telesales_campaign_result'] ?? [""];
    // telesalesSurvey = json['telesales_survey'] ?? [""];
    // kpiSla = json['kpi_sla'] ?? [""];
    // reportQa = json['report_qa'] ?? [""];
    // visitMonitor = json['visit_monitor'] ?? [""];
    // callStatus = json['call_status'] ?? [""];
    // queueStatus = json['queue_status'] ?? [""];
    // systemStatus = json['system_status'] ?? [""];
    // serviceLevel = json['service_level'] ?? [""];
    // inboundStatus = json['inbound_status'] ?? [""];
    // outboundStatus = json['outbound_status'] ?? [""];
    // wallboard = json['wallboard'] ?? [""];
    // wallboard1 = json['wallboard1'] ?? [""];
    // wallboard2 = json['wallboard2'] ?? [""];
    // wallboard3 = json['wallboard3'] ?? [""];
    // wallboard4 = json['wallboard4'] ?? [""];
    // actionMonitChat = json['action_monit_chat'] ?? [""];
    // manageApps = json['manage_apps'] ?? [""];
    // qaApps = json['qa_apps'] ?? [""];
    // knowledgeBase = json['knowledge_base'] ?? [""];
    // qrCode = json['qr_code'] ?? [""];
    // mitax = json['mitax'] ?? [""];
    // misms = json['misms'] ?? [""];
    // mizns = json['mizns'] ?? [""];
    // facebookMarketing = json['facebook_marketing'] ?? [""];
    // emailMarketing = json['email_marketing'] ?? [""];
    // emailMailchimp = json['email_mailchimp'] ?? [""];
    // emailGetresponse = json['email_getresponse'] ?? [""];
    // telesales = json['telesales'] ?? [""];
    // zopim = json['zopim'] ?? [""];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['dashboard_cskh'] = this.dashboardCskh;
    // data['report_cskh'] = this.reportCskh;
    // data['dashboard'] = this.dashboard;
    // data['timeline'] = this.timeline;
    // data['social'] = this.social;
    // data['other_event'] = this.otherEvent;
    // data['order'] = this.order;
    // data['order_event'] = this.orderEvent;
    // data['agent'] = this.agent;
    // data['customer'] = this.customer;
    // data['product'] = this.product;
    // data['contact'] = this.contact;
    // data['report'] = this.report;
    // data['setting'] = this.setting;
    // data['monitor_chat'] = this.monitorChat;
    // data['agent_telesales'] = this.agentTelesales;
    // data['ticket_google_drive'] = this.ticketGoogleDrive;
    // data['ticket_one_drive'] = this.ticketOneDrive;
    // data['qa_score'] = this.qaScore;
    // data['qa_complain'] = this.qaComplain;
    // data['system_account'] = this.systemAccount;
    // data['time_work'] = this.timeWork;
    // data['datashow'] = this.datashow;
    // data['whitelist_ip'] = this.whitelistIp;
    // data['user'] = this.user;
    // data['team'] = this.team;
    // data['role'] = this.role;
    // data['premade'] = this.premade;
    // data['system_tag'] = this.systemTag;
    // data['display_config'] = this.displayConfig;
    // data['customer_group'] = this.customerGroup;
    // data['custom_field'] = this.customField;
    // data['macro'] = this.macro;
    // data['event_setting'] = this.eventSetting;
    // data['survey'] = this.survey;
    // data['ticket_label'] = this.ticketLabel;
    // data['ticket_category'] = this.ticketCategory;
    // data['ticket_trigger'] = this.ticketTrigger;
    // data['SLA'] = this.sLA;
    // data['ticket_notes'] = this.ticketNotes;
    // data['ticket_notify'] = this.ticketNotify;
    // data['automations'] = this.automations;
    // data['system_chat'] = this.systemChat;
    // data['channel_facebook'] = this.channelFacebook;
    // data['channel_api'] = this.channelApi;
    // data['call_center'] = this.callCenter;
    // data['webrtc'] = this.webrtc;
    // data['key_api'] = this.keyApi;
    // data['mail'] = this.mail;
    // data['sms'] = this.sms;
    // data['webform'] = this.webform;
    // data['store_manager'] = this.storeManager;
    // data['oms_discount'] = this.omsDiscount;
    // data['google_drive'] = this.googleDrive;
    // data['one_drive'] = this.oneDrive;
    // data['callback'] = this.callback;
    // data['event'] = this.event;
    // data['zalo_sms'] = this.zaloSms;
    // data['zalo_call'] = this.zaloCall;
    // data['overtime_reply'] = this.overtimeReply;
    // data['reason_offline_chat'] = this.reasonOfflineChat;
    // data['popup_reason_offline_chat'] = this.popupReasonOfflineChat;
    // data['report_ticket'] = this.reportTicket;
    // data['report_ticket_detail'] = this.reportTicketDetail;
    // data['report_ticket_trend'] = this.reportTicketTrend;
    // data['report_ticket_statistics'] = this.reportTicketStatistics;
    // data['report_sla'] = this.reportSla;
    // data['report_ticket_kpi'] = this.reportTicketKpi;
    // data['kpi_general'] = this.kpiGeneral;
    // data['kpi_team_agent'] = this.kpiTeamAgent;
    // data['kpi_history_agent'] = this.kpiHistoryAgent;
    // data['report_kpi'] = this.reportKpi;
    // data['cus_analysis'] = this.cusAnalysis;
    // data['report_category'] = this.reportCategory;
    // data['report_category_by_channel_status'] =
    //     this.reportCategoryByChannelStatus;
    // data['report_category_by_tag'] = this.reportCategoryByTag;
    // data['report_cat_tag'] = this.reportCatTag;
    // data['report_marketing'] = this.reportMarketing;
    // data['cc_post_survey'] = this.ccPostSurvey;
    // data['report_call'] = this.reportCall;
    // data['detail_call'] = this.detailCall;
    // data['satis_survey'] = this.satisSurvey;
    // data['report_sales'] = this.reportSales;
    // data['order_summary'] = this.orderSummary;
    // data['report_fb'] = this.reportFb;
    // data['report_fb_overview'] = this.reportFbOverview;
    // data['report_fb_detail'] = this.reportFbDetail;
    // data['report_telesales'] = this.reportTelesales;
    // data['telesales_campaign'] = this.telesalesCampaign;
    // data['telesales_agent_ob'] = this.telesalesAgentOb;
    // data['telesales_campaign_result'] = this.telesalesCampaignResult;
    // data['telesales_survey'] = this.telesalesSurvey;
    // data['kpi_sla'] = this.kpiSla;
    // data['report_qa'] = this.reportQa;
    // data['visit_monitor'] = this.visitMonitor;
    // data['call_status'] = this.callStatus;
    // data['queue_status'] = this.queueStatus;
    // data['system_status'] = this.systemStatus;
    // data['service_level'] = this.serviceLevel;
    // data['inbound_status'] = this.inboundStatus;
    // data['outbound_status'] = this.outboundStatus;
    // data['wallboard'] = this.wallboard;
    // data['wallboard1'] = this.wallboard1;
    // data['wallboard2'] = this.wallboard2;
    // data['wallboard3'] = this.wallboard3;
    // data['wallboard4'] = this.wallboard4;
    // data['action_monit_chat'] = this.actionMonitChat;
    // data['manage_apps'] = this.manageApps;
    // data['qa_apps'] = this.qaApps;
    // data['knowledge_base'] = this.knowledgeBase;
    // data['qr_code'] = this.qrCode;
    // data['mitax'] = this.mitax;
    // data['misms'] = this.misms;
    // data['mizns'] = this.mizns;
    // data['facebook_marketing'] = this.facebookMarketing;
    // data['email_marketing'] = this.emailMarketing;
    // data['email_mailchimp'] = this.emailMailchimp;
    // data['email_getresponse'] = this.emailGetresponse;
    // data['telesales'] = this.telesales;
    // data['zopim'] = this.zopim;
    return data;
  }
}
