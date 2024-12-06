class ConstantBase {
  static String refreshToken = "v3/auth/refresh/";

  // defaults
  static String addTokenFirebase = "v3/Device"; // Thêm Token
  static String deleteTokenFirebase = "v3/Device/delete"; // Xóa Token
  static String classifyCommentApi = "v3/ticket/comment/"; // ==> {1} v3
  static String updateRequesterDetail = "v3/ticket/"; //ticket-details
  static String updateTicketApi = "v3/ticket/"; // Future updateTicketApi [???]
  static String updateAssignAgentTicket =
      "v3/ticket/"; // Future updateAssignAgentTicket
  static String updateTicketApi2 =
      "v3/ticket/"; // Future updateTicketApi2 [???]
  static String fetchDepartmentsApi = "v3/team"; //
  static String fetchTags = "v3/tag"; // Future fetchTags
  static String fetchParamsDynamic =
      "v3/chat/getFilterParams"; // Future//{{url}}api/v3/chat/getFilterParams
  static String updateTags = "v3/tag/add/"; // Future updateTags
  static String deleteTags = "v3/tag/delete/"; // Future deleteTags
  static String fetchAgentByDepartmentApi =
      "v3/team/agent/"; // Future fetchAgentByDepartmentApi
  static String getLabels = "v3/label"; // Future getLabels
  static String getCategorys = "v3/ticketCategory"; // Future getCategorys

  // User Config SIP
  static String getUserConfigSIP = "v3/call/infor";
  static String getExtensions = "v3/call/extension";

  //Chat
  static String getAllChat = "v3/chat"; // Future fetchChat
  static String getMessageDetail =
      "v3/chat/chatdetail-key/"; // Future getMessageDetails
  static String getContentComment =
      "v2/chat/getContentDetail/"; // Future getMessageDetails
  static String getMessageDetail2 =
      "v3/chat/chatdetail/"; // Future getMessageDetails
  static String getQuickChat = 'v3/quickchat?'; // Future getQuickChat
  static String closeChat = 'v3/chat/close/';
  // Contact
  static String getContacts = 'v2/contact';

  // Notification
  static String maskReadAll = 'v2/notification/ViewAll/';
  static String maskRead = 'v2/notification/View/';

  static String fetchAgentByName = 'v3/agent';

  /* ================================================================================================ */

  // v2
  static String getTotalTicket = "v2/total/ticket"; // Future getTotalTicket
  static String filterTicketsContactApi =
      "v2/contact/ticket/"; // Future filterTicketsContactApi
  static String filterTicket = "v2/getall/ticket"; // Future filterTicket
  static String filterTicketFollow = "v2/ticket";
  static String fetchRequesterAPI =
      "v2/contact"; // new ticket - fetch requester
  static String updateTicketAPI = "v2/ticket/updateWithFile/";
  static String deleteTicketApi = "v2/ticket"; // Future deleteTicketApi
  static String deleteTicketNewApi = "v2/ticket/"; // Future deleteTicketApi
  static String filterTicketAPI = "v2/getall/ticket"; // Future filterTicketAPI
  static String getTicketDetail = "v2/ticket/"; // Future getTicketDetail
  static String getTicketByDepartment =
      "v2/getall/ticket"; // Future getTicketByDepartment
  static String fetchTicketAgent =
      "v2/getall/ticket"; // Future fetchTicketAgent
  static String searchContactAPI = "v2/contact"; // Future searchContactAPI
  static String createTicketTakeMeAPI =
      "v2/ticket"; // Future createTicketTakeMeAPI
  static String reStoreTicketApi = "v2/ticket/revive/";

  static String updateTicketWithID = "v2/ticket/";

  // Contact v2
  static String getContactsV2 = 'v2/contact/';

  static String getAllContact = 'v3/contact';

  // Notification v2
  static String getAllNotification = "v2/notification/"; // GET ALL NOTIFICATION

  // Pusher
  static String pushEndRemainDevice = 'micall/push-endcall';
  static String checkActiveCall = 'api/v1/check-status-call';
}
