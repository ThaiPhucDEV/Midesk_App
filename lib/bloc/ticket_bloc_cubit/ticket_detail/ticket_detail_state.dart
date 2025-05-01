part of 'ticket_detail_cubit.dart';

enum ClassifyComment {
  public,
  internal;

  String get classify {
    switch (this) {
      case ClassifyComment.public:
        return 'Public Reply';
      case ClassifyComment.internal:
        return 'Internal Note';
      default:
        return 'data error comment classify';
    }
  }
}

enum StatusDetail {
  init,
  loading,
  success,
  update,
  reStoreSuccess,
  removeSuccess,
  removeFromServer,
  createFailed,
  createSuccess,
  deleteSuccess,
  deleteFail,
  loadingDataCategory,
  exitsTagLabel,
  updateTagLabelFail,
  handleByStatus,
  noInternet,
  failure,
  failureSearch,
  loadingImage,
  loadingData,
  loadingLabel,
  loadingTag,
  public,
  internal,
  loadMacroEmpty,
  loadingMacros,
  loadedMacro,
  reconnect,
  openTicketCalled,
  cannotSolvedTicketParent
}

class TicketDetailState extends Equatable {
  String idTicketCalled;
  String roomCalled;
  bool checkItemMergeFirst;
  bool isModeAddEvent;
  bool checkLoad;
  bool isRegistrantionSuccess;
  bool isSend;
  List<String> dataIsView;
  bool isView;
  bool isVisible;
  int tabLevelLabel = 1;
  bool isComment;
  bool isSendRequester;
  bool isSendFile;
  bool isUpdateTitle;
  bool isPriority;
  bool isStatus;
  bool loadingCategory;
  String dataStatus;
  bool loading;
  int? dataPriority;
  int idCategory = 0;
  final mod.Ticketdetail ticket;
  final String mess;
  final String department;
  final String agent;
  List<XFile> images;
  bool isAnswerText;
  final List<XFile> files;
  StatusDetail ticketStatus;
  final List<Departments> departments;
  final List<dynamic> agents;
  final List<Tags> tags;
  final List<NestedMenuItem> labels;
  final List<dynamic> selectedLabels;
  final List<dynamic> categorys;
  final bool isShowOption;
  final ClassifyComment classify;
  final String category;
  final Contacts contacts;
  final Contacts contactsCopy;
  int? idAgent;
  int idLabel = 0;
  int? idRequester;
  int idParentCategory;
  int tabLevel = 1;
  final List<String> selectedCategories;
  final List<dynamic> searchedCategories;
  Datas1 tickets; //ticket of list merge
  Datas1 mergesCopy; //ticket of list merge
  mod.Ticketdetail originalTicket; //ticket of list merge
  List<Datas2> dataLinks; //ticket of list merge
  Datas2 selected;
  List<Datas2> merges;
  bool isOpenSearch;
  DataEvent events;
  EventTicket selectedEvent;
  EventTicket selectedProcessingEvent;
  EventTicket selectedHandlerEvent;

  List<int> listIdTicket;
  bool isSelect;
  int selectId;
  bool alertSelectMerge;
  List<ParentMacro> macros = [];
  Macros dataMic;
  String currentTime;
  String titleFirst;
  String? isSelected;
  bool sizeTicketMerge;
  bool isSelectMacro;
  //parent child
  List<Tickets> tickestParent;
  //change state
  bool changeSubject;
  bool changeStatus;
  bool changePriority;
  bool changeAssign;
  bool changeRequester;
  bool changeCategory;
  bool changeTag;
  bool changeLabel;
  bool changeReply;
  bool loadingEvent;
  bool changeFiles;
  List<dynamic> eventForms;
  List<dynamic> eventProcessingUnit;
  List<dynamic> eventHandler;

  int sumEvents;

  TicketDetailState(
      {this.ticketStatus = StatusDetail.init,
      this.idTicketCalled = '',
      this.isSelected = '',
      this.roomCalled = '',
      this.mess = ' ',
      this.selectedProcessingEvent = const EventTicket.empty(),
      this.selectedHandlerEvent = const EventTicket.empty(),
      this.selectedEvent = const EventTicket.empty(),
      this.eventForms = const [],
      this.eventProcessingUnit = const [],
      this.eventHandler = const [],
      this.events = const DataEvent.empty(),
      this.dataLinks = const [],
      this.selected = const Datas2.empty(),
      this.merges = const [],
      this.tickestParent = const [],
      this.originalTicket = const mod.Ticketdetail.empty(),
      this.mergesCopy = const Datas1.empty(),
      this.tickets = const Datas1.empty(),
      this.idLabel = 0,
      this.sumEvents = 0,
      this.selectId = 0,
      this.macros = const [],
      this.listIdTicket = const [],
      this.isRegistrantionSuccess = true,
      this.changeFiles = false,
      this.isModeAddEvent = false,
      this.isSelectMacro = false,
      this.isOpenSearch = false,
      this.changeSubject = false,
      this.changeTag = false,
      this.changeLabel = false,
      this.changeStatus = false,
      this.loadingEvent = false,
      this.changeRequester = false,
      this.changeAssign = false,
      this.changeCategory = false,
      this.changePriority = false,
      this.changeReply = false,
      this.checkItemMergeFirst = false,
      this.isSelect = false,
      this.isAnswerText = true,
      this.sizeTicketMerge = true,
      this.alertSelectMerge = false,
      this.checkLoad = false,
      this.titleFirst = '',
      this.tabLevelLabel = 1,
      this.dataIsView = const [],
      this.selectedLabels = const [],
      this.isView = false,
      this.dataMic = const Macros.empty(),
      this.loading = true,
      this.dataStatus = '',
      this.dataPriority,
      this.searchedCategories = const [],
      this.selectedCategories = const [],
      this.idCategory = 0,
      this.isPriority = false,
      this.loadingCategory = false,
      this.isSend = false,
      this.isStatus = false,
      this.isSendRequester = false,
      this.isComment = false,
      this.isSendFile = false,
      this.isUpdateTitle = false,
      this.isVisible = false,
      this.images = const [],
      this.contacts = const Contacts.empty(),
      this.contactsCopy = const Contacts.empty(),
      this.files = const [],
      this.classify = ClassifyComment.internal,
      this.department = '',
      this.currentTime = '',
      this.agent = '',
      this.idAgent,
      this.idParentCategory = 0,
      this.tabLevel = 1,
      this.idRequester,
      this.isShowOption = false,
      this.labels = const [],
      this.category = '-',
      this.categorys = const [],
      this.tags = const [],
      this.departments = const [],
      this.agents = const [],
      this.ticket = const mod.Ticketdetail.empty()});

  TicketDetailState copyWith(
      {mod.Ticketdetail? ticket,
      StatusDetail? ticketStatus,
      List<String>? selectedCategories,
      List<dynamic>? selectedLabels,
      List<dynamic>? searchedCategories,
      List<dynamic>? eventForms,
      List<dynamic>? eventProcessingUnit,
      List<dynamic>? eventHandler,
      bool? isModeAddEvent,
      bool? checkLoad,
      bool? isSelect,
      List<Tickets>? tickestParent,
      mod.TicketLink? ticketLinks,
      bool? isOpenSearch,
      bool? changeFiles,
      bool? loadingEvent,
      bool? changeStatus,
      bool? changeSubject,
      bool? changePriority,
      bool? changeTag,
      bool? changeLabel,
      bool? changeAssign,
      bool? changeRequester,
      bool? changeReply,
      bool? changeCategory,
      bool? isAnswerText,
      bool? checkItemMergeFirst,
      List<Datas2>? dataLinks,
      List<Datas2>? merges,
      DataEvent? events,
      Datas1? tickets,
      EventTicket? selectedEvent,
      EventTicket? selectedProcessingEvent,
      EventTicket? selectedHandlerEvent,
      Datas2? selected,
      Datas1? mergesCopy,
      mod.Ticketdetail? originalTicket,
      int? selectId,
      String? mess,
      String? titleFirst,
      String? roomCalled,
      String? isSelected,
      String? idTicketCalled,
      Macros? dataMic,
      List<ParentMacro>? macros,
      bool? isVisible,
      bool? sizeTicketMerge,
      bool? alertSelectMerge,
      bool? isSelectMacro,
      bool? isRegistrantionSuccess,
      bool? isComment,
      bool? isSendRequester,
      bool? isSendFile,
      bool? isView,
      List<String>? dataIsView,
      bool? isUpdateTitle,
      bool? loadingCategory,
      List<int>? listIdTicket,
      ClassifyComment? classify,
      List<XFile>? images,
      bool? isSend,
      bool? isStatus,
      bool? isPriority,
      Contacts? contacts,
      Contacts? contactsCopy,
      List<XFile>? files,
      String? department,
      String? agent,
      String? currentTime,
      String? dataStatus,
      int? dataPriority,
      int? idParentCategory,
      int? idCategory,
      int? idAgent,
      int? tabLevelLabel,
      int? tabLevel,
      int? idRequester,
      int? sumEvents,
      List<Departments>? departments,
      List<dynamic>? agents,
      bool? isShowOption,
      List<Tags>? tags,
      List<NestedMenuItem>? labels,
      List<dynamic>? categorys,
      String? tag,
      bool? loading,
      int? idLabel,
      String? category,
      String? label}) {
    return TicketDetailState(
        isSelected: isSelected ?? this.isSelected,
        changeFiles: changeFiles ?? this.changeFiles,
        isModeAddEvent: isModeAddEvent ?? this.isModeAddEvent,
        currentTime: currentTime ?? this.currentTime,
        idTicketCalled: idTicketCalled ?? this.idTicketCalled,
        roomCalled: roomCalled ?? this.roomCalled,
        changeReply: changeReply ?? this.changeReply,
        eventForms: eventForms ?? this.eventForms,
        eventProcessingUnit: eventProcessingUnit ?? this.eventProcessingUnit,
        eventHandler: eventHandler ?? this.eventHandler,
        changeTag: changeTag ?? this.changeTag,
        changeLabel: changeLabel ?? this.changeLabel,
        sumEvents: sumEvents ?? this.sumEvents,
        loadingEvent: loadingEvent ?? this.loadingEvent,
        changeCategory: changeCategory ?? this.changeCategory,
        changeAssign: changeAssign ?? this.changeAssign,
        changeRequester: changeRequester ?? this.changeRequester,
        isSelectMacro: isSelectMacro ?? this.isSelectMacro,
        contactsCopy: contactsCopy ?? this.contactsCopy,
        selected: selected ?? this.selected,
        changeStatus: changeStatus ?? this.changeStatus,
        changeSubject: changeSubject ?? this.changeSubject,
        changePriority: changePriority ?? this.changePriority,
        merges: merges ?? this.merges,
        events: events ?? this.events,
        isOpenSearch: isOpenSearch ?? this.isOpenSearch,
        ticket: ticket ?? this.ticket,
        selectedEvent: selectedEvent ?? this.selectedEvent,
        selectedProcessingEvent:
            selectedProcessingEvent ?? this.selectedProcessingEvent,
        selectedHandlerEvent: selectedHandlerEvent ?? this.selectedHandlerEvent,
        mergesCopy: mergesCopy ?? this.mergesCopy,
        titleFirst: titleFirst ?? this.titleFirst,
        selectId: selectId ?? this.selectId,
        tickestParent: tickestParent ?? this.tickestParent,
        isAnswerText: isAnswerText ?? this.isAnswerText,
        sizeTicketMerge: sizeTicketMerge ?? this.sizeTicketMerge,
        macros: macros ?? this.macros,
        checkItemMergeFirst: checkItemMergeFirst ?? this.checkItemMergeFirst,
        tickets: tickets ?? this.tickets,
        originalTicket: originalTicket ?? this.originalTicket,
        dataLinks: dataLinks ?? this.dataLinks,
        loading: loading ?? this.loading,
        idParentCategory: idParentCategory ?? this.idParentCategory,
        checkLoad: checkLoad ?? this.checkLoad,
        dataMic: dataMic ?? this.dataMic,
        isRegistrantionSuccess:
            isRegistrantionSuccess ?? this.isRegistrantionSuccess,
        alertSelectMerge: alertSelectMerge ?? this.alertSelectMerge,
        idAgent: idAgent ?? this.idAgent,
        isShowOption: isShowOption ?? this.isShowOption,
        tabLevel: tabLevel ?? this.tabLevel,
        tabLevelLabel: tabLevelLabel ?? this.tabLevelLabel,
        dataIsView: dataIsView ?? this.dataIsView,
        isSelect: isSelect ?? this.isSelect,
        contacts: contacts ?? this.contacts,
        selectedLabels: selectedLabels ?? this.selectedLabels,
        isVisible: isVisible ?? this.isVisible,
        listIdTicket: listIdTicket ?? this.listIdTicket,
        loadingCategory: loadingCategory ?? this.loadingCategory,
        selectedCategories: selectedCategories ?? this.selectedCategories,
        mess: mess ?? this.mess,
        idLabel: idLabel ?? this.idLabel,
        searchedCategories: searchedCategories ?? this.searchedCategories,
        isStatus: isStatus ?? this.isStatus,
        idCategory: idCategory ?? this.idCategory,
        dataStatus: dataStatus ?? this.dataStatus,
        dataPriority: dataPriority ?? this.dataPriority,
        isPriority: isPriority ?? this.isPriority,
        isSendRequester: isSendRequester ?? this.isSendRequester,
        isSend: isSend ?? this.isSend,
        images: images ?? this.images,
        isView: isView ?? this.isView,
        files: files ?? this.files,
        classify: classify ?? this.classify,
        labels: labels ?? this.labels,
        categorys: categorys ?? this.categorys,
        category: category ?? this.category,
        tags: tags ?? this.tags,
        isComment: isComment ?? this.isComment,
        isSendFile: isSendFile ?? this.isSendFile,
        isUpdateTitle: isUpdateTitle ?? this.isUpdateTitle,
        department: department ?? this.department,
        agent: agent ?? this.agent,
        idRequester: idRequester ?? this.idRequester,
        departments: departments ?? this.departments,
        agents: agents ?? this.agents,
        ticketStatus: ticketStatus ?? this.ticketStatus);
  }

  @override
  String toString() {
    return 'TicketDetailState(ticketstatus: $ticketStatus ticket:: $ticket)';
  }

  @override
  // TODO: implement props
  List<Object?> get props => [
        isSelected,
        isModeAddEvent,
        changeFiles,
        currentTime,
        changeReply,
        idTicketCalled,
        roomCalled,
        changeTag,
        changeLabel,
        loadingEvent,
        eventForms,
        eventProcessingUnit,
        eventHandler,
        sumEvents,
        changeRequester,
        changeCategory,
        changeAssign,
        originalTicket,
        changePriority,
        changeStatus,
        changeSubject,
        ticket,
        merges,
        selectedEvent,
        selectedProcessingEvent,
        selectedHandlerEvent,
        events,
        selected,
        dataLinks,
        sizeTicketMerge,
        macros,
        isOpenSearch,
        contactsCopy,
        tickestParent,
        selectId,
        tickets,
        isSelectMacro,
        mergesCopy,
        checkItemMergeFirst,
        titleFirst,
        isAnswerText,
        loading,
        idParentCategory,
        dataMic,
        alertSelectMerge,
        checkLoad,
        isRegistrantionSuccess,
        idAgent,
        isShowOption,
        tabLevel,
        images,
        tabLevelLabel,
        dataIsView,
        isSelect,
        contacts,
        selectedLabels,
        isVisible,
        listIdTicket,
        loadingCategory,
        selectedCategories,
        mess,
        idLabel,
        searchedCategories,
        isStatus,
        idCategory,
        dataStatus,
        dataPriority,
        isPriority,
        isSendRequester,
        isSend,
        isView,
        files,
        classify,
        labels,
        categorys,
        category,
        tags,
        isComment,
        isSendFile,
        isUpdateTitle,
        department,
        agent,
        idRequester,
        departments,
        agents,
        ticketStatus
      ];
}
