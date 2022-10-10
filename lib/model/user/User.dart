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
      // "permissions": permissions.toJson()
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
  List<String>? dashboardCskh;
  List<String>? reportCskh;
  List<String>? dashboard;
  List<String>? timeline;
  List<String>? social;
  List<String>? otherEvent;
  List<String>? order;
  List<String>? orderEvent;
  List<String>? agent;
  List<String>? customer;
  List<String>? product;
  List<String>? contact;
  List<String>? report;
  List<String>? setting;
  List<String>? monitorChat;
  List<String>? agentTelesales;
  List<String>? ticketGoogleDrive;
  List<String>? ticketOneDrive;
  List<String>? qaScore;
  List<String>? qaComplain;
  List<String>? systemAccount;
  List<String>? timeWork;
  List<String>? datashow;
  List<String>? whitelistIp;
  List<String>? user;
  List<String>? team;
  List<String>? role;
  List<String>? premade;
  List<String>? systemTag;
  List<String>? displayConfig;
  List<String>? customerGroup;
  List<String>? customField;
  List<String>? macro;
  List<String>? eventSetting;
  List<String>? survey;
  List<String>? ticketLabel;
  List<String>? ticketCategory;
  List<String>? ticketTrigger;
  List<String>? sLA;
  List<String>? ticketNotes;
  List<String>? ticketNotify;
  List<String>? automations;
  List<String>? systemChat;
  List<String>? channelFacebook;
  List<String>? channelApi;
  List<String>? callCenter;
  List<String>? webrtc;
  List<String>? keyApi;
  List<String>? mail;
  List<String>? sms;
  List<String>? webform;
  List<String>? storeManager;
  List<String>? omsDiscount;
  List<String>? googleDrive;
  List<String>? oneDrive;
  List<String>? callback;
  List<String>? event;
  List<String>? zaloSms;
  List<String>? zaloCall;
  List<String>? overtimeReply;
  List<String>? reasonOfflineChat;
  List<String>? popupReasonOfflineChat;
  List<String>? reportTicket;
  List<String>? reportTicketDetail;
  List<String>? reportTicketTrend;
  List<String>? reportTicketStatistics;
  List<String>? reportSla;
  List<String>? reportTicketKpi;
  List<String>? kpiGeneral;
  List<String>? kpiTeamAgent;
  List<String>? kpiHistoryAgent;
  List<String>? reportKpi;
  List<String>? cusAnalysis;
  List<String>? reportCategory;
  List<String>? reportCategoryByChannelStatus;
  List<String>? reportCategoryByTag;
  List<String>? reportCatTag;
  List<String>? reportMarketing;
  List<String>? ccPostSurvey;
  List<String>? reportCall;
  List<String>? detailCall;
  List<String>? satisSurvey;
  List<String>? reportSales;
  List<String>? orderSummary;
  List<String>? reportFb;
  List<String>? reportFbOverview;
  List<String>? reportFbDetail;
  List<String>? reportTelesales;
  List<String>? telesalesCampaign;
  List<String>? telesalesAgentOb;
  List<String>? telesalesCampaignResult;
  List<String>? telesalesSurvey;
  List<String>? kpiSla;
  List<String>? reportQa;
  List<String>? visitMonitor;
  List<String>? callStatus;
  List<String>? queueStatus;
  List<String>? systemStatus;
  List<String>? serviceLevel;
  List<String>? inboundStatus;
  List<String>? outboundStatus;
  List<String>? wallboard;
  List<String>? wallboard1;
  List<String>? wallboard2;
  List<String>? wallboard3;
  List<String>? wallboard4;
  List<String>? actionMonitChat;
  List<String>? manageApps;
  List<String>? qaApps;
  List<String>? knowledgeBase;
  List<String>? qrCode;
  List<String>? mitax;
  List<String>? misms;
  List<String>? mizns;
  List<String>? facebookMarketing;
  List<String>? emailMarketing;
  List<String>? emailMailchimp;
  List<String>? emailGetresponse;
  List<String>? telesales;
  List<String>? zopim;

  Permissions(
      {this.dashboardCskh,
      this.reportCskh,
      this.dashboard,
      this.timeline,
      this.social,
      this.otherEvent,
      this.order,
      this.orderEvent,
      this.agent,
      this.customer,
      this.product,
      this.contact,
      this.report,
      this.setting,
      this.monitorChat,
      this.agentTelesales,
      this.ticketGoogleDrive,
      this.ticketOneDrive,
      this.qaScore,
      this.qaComplain,
      this.systemAccount,
      this.timeWork,
      this.datashow,
      this.whitelistIp,
      this.user,
      this.team,
      this.role,
      this.premade,
      this.systemTag,
      this.displayConfig,
      this.customerGroup,
      this.customField,
      this.macro,
      this.eventSetting,
      this.survey,
      this.ticketLabel,
      this.ticketCategory,
      this.ticketTrigger,
      this.sLA,
      this.ticketNotes,
      this.ticketNotify,
      this.automations,
      this.systemChat,
      this.channelFacebook,
      this.channelApi,
      this.callCenter,
      this.webrtc,
      this.keyApi,
      this.mail,
      this.sms,
      this.webform,
      this.storeManager,
      this.omsDiscount,
      this.googleDrive,
      this.oneDrive,
      this.callback,
      this.event,
      this.zaloSms,
      this.zaloCall,
      this.overtimeReply,
      this.reasonOfflineChat,
      this.popupReasonOfflineChat,
      this.reportTicket,
      this.reportTicketDetail,
      this.reportTicketTrend,
      this.reportTicketStatistics,
      this.reportSla,
      this.reportTicketKpi,
      this.kpiGeneral,
      this.kpiTeamAgent,
      this.kpiHistoryAgent,
      this.reportKpi,
      this.cusAnalysis,
      this.reportCategory,
      this.reportCategoryByChannelStatus,
      this.reportCategoryByTag,
      this.reportCatTag,
      this.reportMarketing,
      this.ccPostSurvey,
      this.reportCall,
      this.detailCall,
      this.satisSurvey,
      this.reportSales,
      this.orderSummary,
      this.reportFb,
      this.reportFbOverview,
      this.reportFbDetail,
      this.reportTelesales,
      this.telesalesCampaign,
      this.telesalesAgentOb,
      this.telesalesCampaignResult,
      this.telesalesSurvey,
      this.kpiSla,
      this.reportQa,
      this.visitMonitor,
      this.callStatus,
      this.queueStatus,
      this.systemStatus,
      this.serviceLevel,
      this.inboundStatus,
      this.outboundStatus,
      this.wallboard,
      this.wallboard1,
      this.wallboard2,
      this.wallboard3,
      this.wallboard4,
      this.actionMonitChat,
      this.manageApps,
      this.qaApps,
      this.knowledgeBase,
      this.qrCode,
      this.mitax,
      this.misms,
      this.mizns,
      this.facebookMarketing,
      this.emailMarketing,
      this.emailMailchimp,
      this.emailGetresponse,
      this.telesales,
      this.zopim});

  Permissions.fromJson(Map<String, dynamic> json) {
    dashboardCskh = json['dashboard_cskh'].cast<String>();
    reportCskh = json['report_cskh'].cast<String>();
    dashboard = json['dashboard'].cast<String>();
    timeline = json['timeline'].cast<String>();
    social = json['social'].cast<String>();
    otherEvent = json['other_event'].cast<String>();
    order = json['order'].cast<String>();
    orderEvent = json['order_event'].cast<String>();
    agent = json['agent'].cast<String>();
    customer = json['customer'].cast<String>();
    product = json['product'].cast<String>();
    contact = json['contact'].cast<String>();
    report = json['report'].cast<String>();
    setting = json['setting'].cast<String>();
    monitorChat = json['monitor_chat'].cast<String>();
    agentTelesales = json['agent_telesales'].cast<String>();
    ticketGoogleDrive = json['ticket_google_drive'].cast<String>();
    ticketOneDrive = json['ticket_one_drive'].cast<String>();
    qaScore = json['qa_score'].cast<String>();
    qaComplain = json['qa_complain'].cast<String>();
    systemAccount = json['system_account'].cast<String>();
    timeWork = json['time_work'].cast<String>();
    datashow = json['datashow'].cast<String>();
    whitelistIp = json['whitelist_ip'].cast<String>();
    user = json['user'].cast<String>();
    team = json['team'].cast<String>();
    role = json['role'].cast<String>();
    premade = json['premade'].cast<String>();
    systemTag = json['system_tag'].cast<String>();
    displayConfig = json['display_config'].cast<String>();
    customerGroup = json['customer_group'].cast<String>();
    customField = json['custom_field'].cast<String>();
    macro = json['macro'].cast<String>();
    eventSetting = json['event_setting'].cast<String>();
    survey = json['survey'].cast<String>();
    ticketLabel = json['ticket_label'].cast<String>();
    ticketCategory = json['ticket_category'].cast<String>();
    ticketTrigger = json['ticket_trigger'].cast<String>();
    sLA = json['SLA'].cast<String>();
    ticketNotes = json['ticket_notes'].cast<String>();
    ticketNotify = json['ticket_notify'].cast<String>();
    automations = json['automations'].cast<String>();
    systemChat = json['system_chat'].cast<String>();
    channelFacebook = json['channel_facebook'].cast<String>();
    channelApi = json['channel_api'].cast<String>();
    callCenter = json['call_center'].cast<String>();
    webrtc = json['webrtc'].cast<String>();
    keyApi = json['key_api'].cast<String>();
    mail = json['mail'].cast<String>();
    sms = json['sms'].cast<String>();
    webform = json['webform'].cast<String>();
    storeManager = json['store_manager'].cast<String>();
    omsDiscount = json['oms_discount'].cast<String>();
    googleDrive = json['google_drive'].cast<String>();
    oneDrive = json['one_drive'].cast<String>();
    callback = json['callback'].cast<String>();
    event = json['event'].cast<String>();
    zaloSms = json['zalo_sms'].cast<String>();
    zaloCall = json['zalo_call'].cast<String>();
    overtimeReply = json['overtime_reply'].cast<String>();
    reasonOfflineChat = json['reason_offline_chat'].cast<String>();
    popupReasonOfflineChat = json['popup_reason_offline_chat'].cast<String>();
    reportTicket = json['report_ticket'].cast<String>();
    reportTicketDetail = json['report_ticket_detail'].cast<String>();
    reportTicketTrend = json['report_ticket_trend'].cast<String>();
    reportTicketStatistics = json['report_ticket_statistics'].cast<String>();
    reportSla = json['report_sla'].cast<String>();
    reportTicketKpi = json['report_ticket_kpi'].cast<String>();
    kpiGeneral = json['kpi_general'].cast<String>();
    kpiTeamAgent = json['kpi_team_agent'].cast<String>();
    kpiHistoryAgent = json['kpi_history_agent'].cast<String>();
    reportKpi = json['report_kpi'].cast<String>();
    cusAnalysis = json['cus_analysis'].cast<String>();
    reportCategory = json['report_category'].cast<String>();
    reportCategoryByChannelStatus =
        json['report_category_by_channel_status'].cast<String>();
    reportCategoryByTag = json['report_category_by_tag'].cast<String>();
    reportCatTag = json['report_cat_tag'].cast<String>();
    reportMarketing = json['report_marketing'].cast<String>();
    ccPostSurvey = json['cc_post_survey'].cast<String>();
    reportCall = json['report_call'].cast<String>();
    detailCall = json['detail_call'].cast<String>();
    satisSurvey = json['satis_survey'].cast<String>();
    reportSales = json['report_sales'].cast<String>();
    orderSummary = json['order_summary'].cast<String>();
    reportFb = json['report_fb'].cast<String>();
    reportFbOverview = json['report_fb_overview'].cast<String>();
    reportFbDetail = json['report_fb_detail'].cast<String>();
    reportTelesales = json['report_telesales'].cast<String>();
    telesalesCampaign = json['telesales_campaign'].cast<String>();
    telesalesAgentOb = json['telesales_agent_ob'].cast<String>();
    telesalesCampaignResult = json['telesales_campaign_result'].cast<String>();
    telesalesSurvey = json['telesales_survey'].cast<String>();
    kpiSla = json['kpi_sla'].cast<String>();
    reportQa = json['report_qa'].cast<String>();
    visitMonitor = json['visit_monitor'].cast<String>();
    callStatus = json['call_status'].cast<String>();
    queueStatus = json['queue_status'].cast<String>();
    systemStatus = json['system_status'].cast<String>();
    serviceLevel = json['service_level'].cast<String>();
    inboundStatus = json['inbound_status'].cast<String>();
    outboundStatus = json['outbound_status'].cast<String>();
    wallboard = json['wallboard'].cast<String>();
    wallboard1 = json['wallboard1'].cast<String>();
    wallboard2 = json['wallboard2'].cast<String>();
    wallboard3 = json['wallboard3'].cast<String>();
    wallboard4 = json['wallboard4'].cast<String>();
    actionMonitChat = json['action_monit_chat'].cast<String>();
    manageApps = json['manage_apps'].cast<String>();
    qaApps = json['qa_apps'].cast<String>();
    knowledgeBase = json['knowledge_base'].cast<String>();
    qrCode = json['qr_code'].cast<String>();
    mitax = json['mitax'].cast<String>();
    misms = json['misms'].cast<String>();
    mizns = json['mizns'].cast<String>();
    facebookMarketing = json['facebook_marketing'].cast<String>();
    emailMarketing = json['email_marketing'].cast<String>();
    emailMailchimp = json['email_mailchimp'].cast<String>();
    emailGetresponse = json['email_getresponse'].cast<String>();
    telesales = json['telesales'].cast<String>();
    zopim = json['zopim'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['dashboard_cskh'] = this.dashboardCskh;
    data['report_cskh'] = this.reportCskh;
    data['dashboard'] = this.dashboard;
    data['timeline'] = this.timeline;
    data['social'] = this.social;
    data['other_event'] = this.otherEvent;
    data['order'] = this.order;
    data['order_event'] = this.orderEvent;
    data['agent'] = this.agent;
    data['customer'] = this.customer;
    data['product'] = this.product;
    data['contact'] = this.contact;
    data['report'] = this.report;
    data['setting'] = this.setting;
    data['monitor_chat'] = this.monitorChat;
    data['agent_telesales'] = this.agentTelesales;
    data['ticket_google_drive'] = this.ticketGoogleDrive;
    data['ticket_one_drive'] = this.ticketOneDrive;
    data['qa_score'] = this.qaScore;
    data['qa_complain'] = this.qaComplain;
    data['system_account'] = this.systemAccount;
    data['time_work'] = this.timeWork;
    data['datashow'] = this.datashow;
    data['whitelist_ip'] = this.whitelistIp;
    data['user'] = this.user;
    data['team'] = this.team;
    data['role'] = this.role;
    data['premade'] = this.premade;
    data['system_tag'] = this.systemTag;
    data['display_config'] = this.displayConfig;
    data['customer_group'] = this.customerGroup;
    data['custom_field'] = this.customField;
    data['macro'] = this.macro;
    data['event_setting'] = this.eventSetting;
    data['survey'] = this.survey;
    data['ticket_label'] = this.ticketLabel;
    data['ticket_category'] = this.ticketCategory;
    data['ticket_trigger'] = this.ticketTrigger;
    data['SLA'] = this.sLA;
    data['ticket_notes'] = this.ticketNotes;
    data['ticket_notify'] = this.ticketNotify;
    data['automations'] = this.automations;
    data['system_chat'] = this.systemChat;
    data['channel_facebook'] = this.channelFacebook;
    data['channel_api'] = this.channelApi;
    data['call_center'] = this.callCenter;
    data['webrtc'] = this.webrtc;
    data['key_api'] = this.keyApi;
    data['mail'] = this.mail;
    data['sms'] = this.sms;
    data['webform'] = this.webform;
    data['store_manager'] = this.storeManager;
    data['oms_discount'] = this.omsDiscount;
    data['google_drive'] = this.googleDrive;
    data['one_drive'] = this.oneDrive;
    data['callback'] = this.callback;
    data['event'] = this.event;
    data['zalo_sms'] = this.zaloSms;
    data['zalo_call'] = this.zaloCall;
    data['overtime_reply'] = this.overtimeReply;
    data['reason_offline_chat'] = this.reasonOfflineChat;
    data['popup_reason_offline_chat'] = this.popupReasonOfflineChat;
    data['report_ticket'] = this.reportTicket;
    data['report_ticket_detail'] = this.reportTicketDetail;
    data['report_ticket_trend'] = this.reportTicketTrend;
    data['report_ticket_statistics'] = this.reportTicketStatistics;
    data['report_sla'] = this.reportSla;
    data['report_ticket_kpi'] = this.reportTicketKpi;
    data['kpi_general'] = this.kpiGeneral;
    data['kpi_team_agent'] = this.kpiTeamAgent;
    data['kpi_history_agent'] = this.kpiHistoryAgent;
    data['report_kpi'] = this.reportKpi;
    data['cus_analysis'] = this.cusAnalysis;
    data['report_category'] = this.reportCategory;
    data['report_category_by_channel_status'] =
        this.reportCategoryByChannelStatus;
    data['report_category_by_tag'] = this.reportCategoryByTag;
    data['report_cat_tag'] = this.reportCatTag;
    data['report_marketing'] = this.reportMarketing;
    data['cc_post_survey'] = this.ccPostSurvey;
    data['report_call'] = this.reportCall;
    data['detail_call'] = this.detailCall;
    data['satis_survey'] = this.satisSurvey;
    data['report_sales'] = this.reportSales;
    data['order_summary'] = this.orderSummary;
    data['report_fb'] = this.reportFb;
    data['report_fb_overview'] = this.reportFbOverview;
    data['report_fb_detail'] = this.reportFbDetail;
    data['report_telesales'] = this.reportTelesales;
    data['telesales_campaign'] = this.telesalesCampaign;
    data['telesales_agent_ob'] = this.telesalesAgentOb;
    data['telesales_campaign_result'] = this.telesalesCampaignResult;
    data['telesales_survey'] = this.telesalesSurvey;
    data['kpi_sla'] = this.kpiSla;
    data['report_qa'] = this.reportQa;
    data['visit_monitor'] = this.visitMonitor;
    data['call_status'] = this.callStatus;
    data['queue_status'] = this.queueStatus;
    data['system_status'] = this.systemStatus;
    data['service_level'] = this.serviceLevel;
    data['inbound_status'] = this.inboundStatus;
    data['outbound_status'] = this.outboundStatus;
    data['wallboard'] = this.wallboard;
    data['wallboard1'] = this.wallboard1;
    data['wallboard2'] = this.wallboard2;
    data['wallboard3'] = this.wallboard3;
    data['wallboard4'] = this.wallboard4;
    data['action_monit_chat'] = this.actionMonitChat;
    data['manage_apps'] = this.manageApps;
    data['qa_apps'] = this.qaApps;
    data['knowledge_base'] = this.knowledgeBase;
    data['qr_code'] = this.qrCode;
    data['mitax'] = this.mitax;
    data['misms'] = this.misms;
    data['mizns'] = this.mizns;
    data['facebook_marketing'] = this.facebookMarketing;
    data['email_marketing'] = this.emailMarketing;
    data['email_mailchimp'] = this.emailMailchimp;
    data['email_getresponse'] = this.emailGetresponse;
    data['telesales'] = this.telesales;
    data['zopim'] = this.zopim;
    return data;
  }
}
