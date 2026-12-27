import '../models/models.dart';

/// 海南科技职业大学（HVUST）专属本地数据与默认演示数据
/// 说明：所有数据均为离线内置或演示数据，用户可通过“教务网页辅助导入”或手动编辑替换。
class HvustData {
  static const String jwxtLoginUrl = 'https://jwxt.hnkjedu.cn/cas/login.action';
  static const String officialWebsiteUrl = 'https://www.hvust.edu.cn';
  static const String jwcNoticeUrl = 'https://www.hvust.edu.cn';
  static const String hvustMiniProgramName = '海科大';
  static const String meilanLogisticsPhone = '0898-65960785';
  static const String yunlongLogisticsPhone = '0898-65621861';

  /// 美兰校区作息时间表（可在设置中按校区切换或随官方通知微调）
  static const List<BellPeriod> meilanBellSchedule = [
    BellPeriod(period: 1, startTime: '08:30', endTime: '09:15', session: '上午'),
    BellPeriod(period: 2, startTime: '09:20', endTime: '10:05', session: '上午'),
    BellPeriod(period: 3, startTime: '10:25', endTime: '11:10', session: '上午'),
    BellPeriod(period: 4, startTime: '11:15', endTime: '12:00', session: '上午'),
    BellPeriod(period: 5, startTime: '14:30', endTime: '15:15', session: '下午'),
    BellPeriod(period: 6, startTime: '15:20', endTime: '16:05', session: '下午'),
    BellPeriod(period: 7, startTime: '16:25', endTime: '17:10', session: '下午'),
    BellPeriod(period: 8, startTime: '17:15', endTime: '18:00', session: '下午'),
    BellPeriod(period: 9, startTime: '19:00', endTime: '19:45', session: '晚上'),
    BellPeriod(period: 10, startTime: '19:50', endTime: '20:35', session: '晚上'),
  ];

  /// 云龙校区作息时间表
  static const List<BellPeriod> yunlongBellSchedule = [
    BellPeriod(period: 1, startTime: '08:20', endTime: '09:05', session: '上午'),
    BellPeriod(period: 2, startTime: '09:10', endTime: '09:55', session: '上午'),
    BellPeriod(period: 3, startTime: '10:15', endTime: '11:00', session: '上午'),
    BellPeriod(period: 4, startTime: '11:05', endTime: '11:50', session: '上午'),
    BellPeriod(period: 5, startTime: '14:20', endTime: '15:05', session: '下午'),
    BellPeriod(period: 6, startTime: '15:10', endTime: '15:55', session: '下午'),
    BellPeriod(period: 7, startTime: '16:15', endTime: '17:00', session: '下午'),
    BellPeriod(period: 8, startTime: '17:05', endTime: '17:50', session: '下午'),
    BellPeriod(period: 9, startTime: '19:00', endTime: '19:45', session: '晚上'),
    BellPeriod(period: 10, startTime: '19:50', endTime: '20:35', session: '晚上'),
  ];

  static List<BellPeriod> bellScheduleFor(CampusZone campus) {
    return campus == CampusZone.meilan
        ? meilanBellSchedule
        : yunlongBellSchedule;
  }

  /// 默认演示课表（首次打开即可体验完整 UI，导入个人课表后自动替换）
  static List<CourseItem> demoCourses() {
    final all16 = List.generate(16, (i) => i + 1);
    final oddWeeks = [1, 3, 5, 7, 9, 11, 13, 15];
    final first12 = List.generate(12, (i) => i + 1);

    return [
      CourseItem(
        id: 'demo_1',
        name: '高等数学(上)',
        teacher: '林志远',
        location: '美兰 教学楼 A302',
        dayOfWeek: 1,
        startPeriod: 1,
        endPeriod: 2,
        weeks: all16,
        colorIndex: 0,
        credits: 4.0,
        note: '携带高数习题册与草稿本',
      ),
      CourseItem(
        id: 'demo_2',
        name: '大学英语(一)',
        teacher: '陈海燕',
        location: '美兰 综合楼 B205',
        dayOfWeek: 1,
        startPeriod: 5,
        endPeriod: 6,
        weeks: all16,
        colorIndex: 4,
        credits: 3.0,
        note: '听力单元需自备耳机',
      ),
      CourseItem(
        id: 'demo_3',
        name: 'Python 程序设计',
        teacher: '王明轩',
        location: '美兰 实训中心 408',
        dayOfWeek: 2,
        startPeriod: 3,
        endPeriod: 4,
        weeks: all16,
        colorIndex: 1,
        credits: 3.5,
        note: '上机实训课，记得带 U 盘或同步代码仓库',
      ),
      CourseItem(
        id: 'demo_4',
        name: '航海概论 / 专业导论',
        teacher: '周建华',
        location: '美兰 海事大楼 502',
        dayOfWeek: 2,
        startPeriod: 7,
        endPeriod: 8,
        weeks: first12,
        colorIndex: 5,
        credits: 2.0,
      ),
      CourseItem(
        id: 'demo_5',
        name: '数据结构与算法',
        teacher: '吴思远',
        location: '美兰 教学楼 A405',
        dayOfWeek: 3,
        startPeriod: 1,
        endPeriod: 2,
        weeks: all16,
        colorIndex: 3,
        credits: 4.0,
      ),
      CourseItem(
        id: 'demo_6',
        name: '大学体育(羽毛球)',
        teacher: '黄伟强',
        location: '美兰 体育馆 2号场',
        dayOfWeek: 3,
        startPeriod: 5,
        endPeriod: 6,
        weeks: all16,
        colorIndex: 2,
        credits: 1.0,
        note: '穿运动鞋、带球拍和饮用水',
      ),
      CourseItem(
        id: 'demo_7',
        name: '高等数学(上)',
        teacher: '林志远',
        location: '美兰 教学楼 A302',
        dayOfWeek: 4,
        startPeriod: 3,
        endPeriod: 4,
        weeks: all16,
        colorIndex: 0,
        credits: 4.0,
      ),
      CourseItem(
        id: 'demo_8',
        name: '计算机网络基础',
        teacher: '赵文博',
        location: '美兰 实训中心 302',
        dayOfWeek: 4,
        startPeriod: 7,
        endPeriod: 8,
        weeks: all16,
        colorIndex: 7,
        credits: 3.0,
      ),
      CourseItem(
        id: 'demo_9',
        name: '创新创业实务',
        teacher: '李静怡',
        location: '云龙 崇实楼 201',
        dayOfWeek: 4,
        startPeriod: 9,
        endPeriod: 10,
        weeks: oddWeeks,
        colorIndex: 9,
        credits: 1.5,
      ),
      CourseItem(
        id: 'demo_10',
        name: '思想道德与法治',
        teacher: '许国栋',
        location: '美兰 阶梯教室 101',
        dayOfWeek: 5,
        startPeriod: 1,
        endPeriod: 2,
        weeks: all16,
        colorIndex: 6,
        credits: 3.0,
      ),
      CourseItem(
        id: 'demo_11',
        name: '数据库原理与应用',
        teacher: '郑佳琪',
        location: '美兰 实训中心 510',
        dayOfWeek: 5,
        startPeriod: 5,
        endPeriod: 6,
        weeks: all16,
        colorIndex: 8,
        credits: 3.0,
      ),
      CourseItem(
        id: 'demo_12',
        name: '自贸港海洋文化选修',
        teacher: '符海涛',
        location: '美兰 图书馆报告厅',
        dayOfWeek: 6,
        startPeriod: 3,
        endPeriod: 4,
        weeks: first12,
        colorIndex: 5,
        credits: 1.5,
      ),
      CourseItem(
        id: 'demo_13',
        name: '周末自习 / 社团例会',
        teacher: '计算机协会',
        location: '美兰 图书馆三楼研讨室',
        dayOfWeek: 7,
        startPeriod: 5,
        endPeriod: 6,
        weeks: all16,
        colorIndex: 1,
        credits: 0,
      ),
    ];
  }

  static List<TodoItem> demoTodos() => [
        const TodoItem(
          id: 'todo_1',
          title: '提交 Python 实验三：文件读写与异常处理',
          courseName: 'Python 程序设计',
          dueLabel: '明天 22:00',
        ),
        const TodoItem(
          id: 'todo_2',
          title: '整理高等数学第四章不定积分笔记',
          courseName: '高等数学(上)',
          dueLabel: '本周五',
        ),
        const TodoItem(
          id: 'todo_3',
          title: '四级真题听力模拟一套',
          courseName: '大学英语(一)',
          dueLabel: '本周末',
          completed: true,
        ),
      ];

  static List<GradeItem> demoGrades() => [
        const GradeItem(
          id: 'g1',
          term: '2025-2026 学年第二学期',
          courseName: 'C语言程序设计',
          credits: 4.0,
          score: 93,
          gpa: 4.3,
          category: '专业必修',
        ),
        const GradeItem(
          id: 'g2',
          term: '2025-2026 学年第二学期',
          courseName: '线性代数',
          credits: 3.0,
          score: 88,
          gpa: 3.8,
          category: '公共必修',
        ),
        const GradeItem(
          id: 'g3',
          term: '2025-2026 学年第二学期',
          courseName: '大学英语(二)',
          credits: 3.0,
          score: 85,
          gpa: 3.5,
          category: '公共必修',
        ),
        const GradeItem(
          id: 'g4',
          term: '2025-2026 学年第二学期',
          courseName: 'Web 前端开发实训',
          credits: 2.5,
          score: 96,
          gpa: 4.6,
          category: '实践实训',
        ),
        const GradeItem(
          id: 'g5',
          term: '2025-2026 学年第一学期',
          courseName: '计算机导论',
          credits: 2.0,
          score: 91,
          gpa: 4.1,
          category: '专业必修',
        ),
        const GradeItem(
          id: 'g6',
          term: '2025-2026 学年第一学期',
          courseName: '大学体育(游泳)',
          credits: 1.0,
          score: 90,
          gpa: 4.0,
          category: '公共必修',
        ),
      ];

  static List<ExamItem> demoExams() {
    final now = DateTime.now();
    return [
      ExamItem(
        id: 'ex1',
        courseName: '高等数学(上)',
        dateTime: DateTime(now.year, now.month, now.day + 9, 8, 30),
        durationMinutes: 120,
        location: '美兰 教学楼 A302',
        seatNumber: '18号',
      ),
      ExamItem(
        id: 'ex2',
        courseName: '数据结构与算法',
        dateTime: DateTime(now.year, now.month, now.day + 12, 14, 30),
        durationMinutes: 100,
        location: '美兰 综合楼 B401',
        seatNumber: '07号',
      ),
      ExamItem(
        id: 'ex3',
        courseName: '大学英语(一)',
        dateTime: DateTime(now.year, now.month, now.day + 15, 9, 0),
        durationMinutes: 120,
        location: '云龙 崇实楼 305',
        seatNumber: '24号',
      ),
    ];
  }

  /// 默认宿舍电量示例状态（首次打开直观展示，用户可随时记录真实度数）
  static DormPowerState demoDormPower() {
    final now = DateTime.now();
    return DormPowerState(
      dormName: '美兰 3栋 408',
      remainingKwh: 76.38,
      dailyUsageKwh: 6.4,
      lowAlertKwh: 15.0,
      updatedAt: now.subtract(const Duration(hours: 2)),
      history: [
        DormPowerLog(
          kwh: 76.38,
          recordedAt: now.subtract(const Duration(hours: 2)),
          note: '空调+电脑常规用电',
        ),
        DormPowerLog(
          kwh: 89.20,
          recordedAt: now.subtract(const Duration(days: 2)),
          note: '周初抄表',
        ),
        DormPowerLog(
          kwh: 102.50,
          recordedAt: now.subtract(const Duration(days: 4)),
          note: '充值 100 元后',
        ),
      ],
    );
  }

  /// 默认待取快递 / 外卖示例（支持一键解析短信自动添加）
  static List<PickupItem> demoPickups() {
    final now = DateTime.now();
    return [
      PickupItem(
        id: 'pk_demo_1',
        type: '快递',
        code: '12-3-4082',
        station: '美兰校区菜鸟驿站',
        platform: '菜鸟/淘宝',
        note: '高数真题集与活页本',
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      PickupItem(
        id: 'pk_demo_2',
        type: '外卖',
        code: 'A206',
        station: '正门外卖取餐柜',
        platform: '美团外卖',
        note: '冰镇老盐柠檬水 + 烤肉拌饭',
        createdAt: now.subtract(const Duration(minutes: 25)),
      ),
    ];
  }

  /// 海科食堂 & 周边今天吃什么灵感池
  static const List<(String, String, String)> canteenMenuPool = [
    ('海南粉 + 卤汁', '一楼风味档口', '经典海口味，清爽开胃'),
    ('后安粉汤', '一楼粉面区', '胡椒猪骨汤鲜香暖胃'),
    ('椰奶清补凉 + 烤冷面', '食堂甜品/小吃窗口', '海口下午课后回血套餐'),
    ('广式烧腊双拼饭', '二楼快餐窗口', '脆皮烧鸭配叉烧，稳妥不踩雷'),
    ('脆皮鸡腿卤肉饭', '二楼盖浇饭', '分量足，满课日续命首选'),
    ('番茄肥牛米线', '面食窗口', '酸甜浓汤，汤汁拌饭一绝'),
    ('麻辣烫 / 麻辣香锅', '自选称重区', '想吃什么夹什么，配冰阔落'),
    ('黄焖鸡米饭', '二楼砂锅窗口', '热气腾腾，下饭神器'),
    ('铁板黑椒牛肉炒饭', '铁板窗口', '锅气十足，出餐快不排队'),
    ('轻食鸡胸肉沙拉碗', '轻食窗口', '体测前/减脂期友好'),
    ('糟粕醋海鲜粉', '海南特色窗口', '酸辣开胃，海科同学强烈安利'),
    ('螺蛳粉加炸蛋', '风味米粉档口', '快乐碳水，吃完直接回寝室'),
  ];

  /// 常见空教室离线参考池（支持按校区、教学楼、节次、座位数筛选）
  static const List<ClassroomInfo> classrooms = [
    ClassroomInfo(
      building: '教学楼 A栋',
      roomCode: 'A104',
      campus: CampusZone.meilan,
      seats: 60,
      type: '智慧教室',
      freePeriods: [1, 2, 4, 5],
    ),
    ClassroomInfo(
      building: '教学楼 A栋',
      roomCode: 'A306',
      campus: CampusZone.meilan,
      seats: 80,
      type: '多媒体教室',
      freePeriods: [2, 3, 5],
    ),
    ClassroomInfo(
      building: '海事大楼',
      roomCode: '海事 403',
      campus: CampusZone.meilan,
      seats: 50,
      type: '专业教室',
      freePeriods: [1, 3, 4],
    ),
    ClassroomInfo(
      building: '海事大楼',
      roomCode: '海事 708',
      campus: CampusZone.meilan,
      seats: 120,
      type: '阶梯教室',
      freePeriods: [3, 4, 5],
    ),
    ClassroomInfo(
      building: '综合楼 B栋',
      roomCode: 'B208',
      campus: CampusZone.meilan,
      seats: 60,
      type: '智慧教室',
      freePeriods: [1, 2, 3, 5],
    ),
    ClassroomInfo(
      building: '实训中心',
      roomCode: '实训 204',
      campus: CampusZone.meilan,
      seats: 48,
      type: '机房实训室',
      freePeriods: [4, 5],
    ),
    ClassroomInfo(
      building: '崇实楼',
      roomCode: '崇实 102',
      campus: CampusZone.yunlong,
      seats: 72,
      type: '智慧教室',
      freePeriods: [1, 2, 3, 5],
    ),
    ClassroomInfo(
      building: '崇实楼',
      roomCode: '崇实 308',
      campus: CampusZone.yunlong,
      seats: 96,
      type: '多媒体教室',
      freePeriods: [2, 4, 5],
    ),
    ClassroomInfo(
      building: '崇实楼',
      roomCode: '崇实 506',
      campus: CampusZone.yunlong,
      seats: 150,
      type: '阶梯教室',
      freePeriods: [1, 3, 4],
    ),
    ClassroomInfo(
      building: '云龙教学楼 C栋',
      roomCode: 'C210',
      campus: CampusZone.yunlong,
      seats: 60,
      type: '智慧教室',
      freePeriods: [1, 2, 4, 5],
    ),
    ClassroomInfo(
      building: '云龙实训楼',
      roomCode: '实训 315',
      campus: CampusZone.yunlong,
      seats: 56,
      type: '实训室',
      freePeriods: [3, 5],
    ),
  ];

  /// 离线矢量校园地图地标（美兰 + 云龙双校区示意布局，完全离线可用）
  static const List<CampusLandmark> landmarks = [
    // 美兰校区
    CampusLandmark(
      id: 'ml_gate',
      name: '美兰校区正门',
      category: '门岗',
      campus: CampusZone.meilan,
      x: 0.50,
      y: 0.88,
      description: '海口市美兰区琼山大道18号，邻近江东新区公交与共享单车点。',
      openHours: '全天通行',
    ),
    CampusLandmark(
      id: 'ml_maritime',
      name: '海事学院大楼',
      category: '教学',
      campus: CampusZone.meilan,
      x: 0.30,
      y: 0.55,
      description: '12层标志性教学大楼，含航海模拟实训中心与专业教室。',
      openHours: '07:30 - 22:00',
    ),
    CampusLandmark(
      id: 'ml_teach_a',
      name: '教学楼 A/B 栋',
      category: '教学',
      campus: CampusZone.meilan,
      x: 0.58,
      y: 0.58,
      description: '公共课与基础课程主教学区，配有多媒体与智慧教室。',
      openHours: '07:30 - 22:00',
    ),
    CampusLandmark(
      id: 'ml_lib',
      name: '图书馆',
      category: '教学',
      campus: CampusZone.meilan,
      x: 0.46,
      y: 0.36,
      description: '静谧自习空间、电子阅览室与报告厅，空调充足。',
      openHours: '08:00 - 22:00',
    ),
    CampusLandmark(
      id: 'ml_lab',
      name: '工程实训中心',
      category: '实训',
      campus: CampusZone.meilan,
      x: 0.74,
      y: 0.40,
      description: '信息工程、机电与航海技术综合实训基地。',
      openHours: '08:00 - 21:30',
    ),
    CampusLandmark(
      id: 'ml_canteen',
      name: '学生食堂',
      category: '生活',
      campus: CampusZone.meilan,
      x: 0.25,
      y: 0.28,
      description: '海南粉、清补凉、快餐窗口与风味档口齐全。',
      openHours: '06:30 - 21:00',
    ),
    CampusLandmark(
      id: 'ml_dorm',
      name: '学生宿舍区',
      category: '生活',
      campus: CampusZone.meilan,
      x: 0.18,
      y: 0.16,
      description: '住宿生活区，楼下设有饮水机、洗衣房与快递驿站。',
      openHours: '门禁以宿管通知为准',
    ),
    CampusLandmark(
      id: 'ml_express',
      name: '菜鸟驿站 / 外卖柜',
      category: '生活',
      campus: CampusZone.meilan,
      x: 0.78,
      y: 0.76,
      description: '快递取件与外卖集中存取点，下课顺路取件方便。',
      openHours: '08:30 - 21:30',
    ),
    CampusLandmark(
      id: 'ml_sport',
      name: '田径场 / 体育馆',
      category: '运动',
      campus: CampusZone.meilan,
      x: 0.74,
      y: 0.18,
      description: '标准跑道、篮球场、羽毛球场与晚间夜跑圣地。',
      openHours: '06:00 - 22:00',
    ),

    // 云龙校区
    CampusLandmark(
      id: 'yl_gate',
      name: '云龙校区正门',
      category: '门岗',
      campus: CampusZone.yunlong,
      x: 0.50,
      y: 0.88,
      description: '海口市云龙镇云定路118号，宽阔大气的新校区主入口。',
      openHours: '全天通行',
    ),
    CampusLandmark(
      id: 'yl_chongshi',
      name: '崇实楼',
      category: '教学',
      campus: CampusZone.yunlong,
      x: 0.48,
      y: 0.56,
      description: '云龙校区核心教学与办公大楼，配备高标准智慧教室。',
      openHours: '07:30 - 22:00',
    ),
    CampusLandmark(
      id: 'yl_lib',
      name: '云龙图书馆',
      category: '教学',
      campus: CampusZone.yunlong,
      x: 0.30,
      y: 0.40,
      description: '现代化开放式阅览与考研/考证自习区。',
      openHours: '08:00 - 22:00',
    ),
    CampusLandmark(
      id: 'yl_lab',
      name: '现代产教实训基地',
      category: '实训',
      campus: CampusZone.yunlong,
      x: 0.72,
      y: 0.44,
      description: '新能源、智能制造与数字信息实验实训大楼。',
      openHours: '08:00 - 21:30',
    ),
    CampusLandmark(
      id: 'yl_dorm',
      name: '云龙宿舍生活区',
      category: '生活',
      campus: CampusZone.yunlong,
      x: 0.22,
      y: 0.18,
      description: '新校区学生公寓群，配套超市与自助服务点。',
      openHours: '门禁以宿管通知为准',
    ),
    CampusLandmark(
      id: 'yl_canteen',
      name: '云龙餐饮中心',
      category: '生活',
      campus: CampusZone.yunlong,
      x: 0.45,
      y: 0.22,
      description: '多层学生餐厅，就餐环境宽敞明亮。',
      openHours: '06:30 - 21:00',
    ),
    CampusLandmark(
      id: 'yl_express',
      name: '综合快递服务中心',
      category: '生活',
      campus: CampusZone.yunlong,
      x: 0.78,
      y: 0.74,
      description: '集中快递收发与外卖取餐区。',
      openHours: '08:30 - 21:30',
    ),
    CampusLandmark(
      id: 'yl_sport',
      name: '中心运动场',
      category: '运动',
      campus: CampusZone.yunlong,
      x: 0.76,
      y: 0.20,
      description: '标准足球场、田径跑道与室外球场。',
      openHours: '06:00 - 22:00',
    ),
  ];

  /// 校历与放假倒计时节点
  static List<CalendarMilestone> calendarMilestones() {
    final now = DateTime.now();
    final nextYear = now.month >= 11 ? now.year + 1 : now.year;
    return [
      CalendarMilestone(
        title: '元旦假期',
        date: DateTime(nextYear, 1, 1),
        tag: '法定假日',
        description: '新年伊始，注意期末复习节奏安排。',
      ),
      CalendarMilestone(
        title: '期末考试周',
        date: DateTime(nextYear, 1, 11),
        tag: '考试提醒',
        description: '请提前在官方教务系统核对考场与座位号，带好学生证与身份证。',
      ),
      CalendarMilestone(
        title: '寒假开始',
        date: DateTime(nextYear, 1, 18),
        tag: '放假倒计时',
        description: '离校前记得断电、关窗、核对宿舍安全检查。',
      ),
      CalendarMilestone(
        title: '春季学期返校报到',
        date: DateTime(nextYear, 2, 28),
        tag: '新学期',
        description: '新学期记得重新使用“教务网页辅助导入”同步最新课表。',
      ),
      CalendarMilestone(
        title: '清明节假期',
        date: DateTime(nextYear, 4, 4),
        tag: '法定假日',
        description: '春季小长假，适合海口周边短途出行。',
      ),
      CalendarMilestone(
        title: '五一劳动节',
        date: DateTime(nextYear, 5, 1),
        tag: '法定假日',
        description: '提前抢票、合理规划调休补课时间。',
      ),
    ];
  }

  /// 合规的官方/常用快捷入口（只做外部跳转或内嵌打开，绝不逆向抓包私有接口）
  static const List<OfficialShortcut> officialShortcuts = [
    OfficialShortcut(
      id: 'jwxt',
      title: '青果教务系统',
      subtitle: 'jwxt.hnkjedu.cn 官方入口',
      category: '教务',
      url: 'https://jwxt.hnkjedu.cn/cas/login.action',
      iconName: 'school',
      tip: '直达海南科技职业大学官方教务登录页',
    ),
    OfficialShortcut(
      id: 'hvust_web',
      title: '海科大官网',
      subtitle: '作息表 / 校历 / 教务公告',
      category: '教务',
      url: 'https://www.hvust.edu.cn',
      iconName: 'public',
      tip: '查看最新美兰/云龙两校区作息时间表与通知',
    ),
    OfficialShortcut(
      id: 'dorm_power',
      title: '宿舍电费充值（「海科大」小程序）',
      subtitle: '自动复制名称并拉起微信直达小程序',
      category: '生活',
      url: 'https://www.hvust.edu.cn',
      appScheme: 'weixin://',
      wechatMiniProgramName: '海科大',
      iconName: 'bolt',
      tip: '走微信官方「海科大」小程序安全查电费与充值，不触碰密码',
    ),
    OfficialShortcut(
      id: 'campus_card',
      title: '校园一卡通（「海科大」小程序）',
      subtitle: '饭卡充值、流水查询与挂失',
      category: '生活',
      url: 'https://www.hvust.edu.cn',
      appScheme: 'weixin://',
      wechatMiniProgramName: '海科大',
      iconName: 'credit_card',
      tip: '通过微信「海科大」小程序或“海科大一站式服务中心”安全办理',
    ),
    OfficialShortcut(
      id: 'cainiao',
      title: '菜鸟取件码',
      subtitle: '优先拉起菜鸟 App 查看校内包裹',
      category: '快递外卖',
      url: 'https://www.cainiao.com',
      appScheme: 'cainiao://',
      iconName: 'inventory',
      tip: '下课顺路取件，已装菜鸟直接唤起，未装自动打开网页版',
    ),
    OfficialShortcut(
      id: 'taobao',
      title: '淘宝物流',
      subtitle: '优先拉起淘宝 App 查待收货包裹',
      category: '快递外卖',
      url: 'https://main.m.taobao.com',
      appScheme: 'taobao://',
      iconName: 'shopping_bag',
      tip: '快速跳转查看包裹派送状态',
    ),
    OfficialShortcut(
      id: 'pdd',
      title: '拼多多物流',
      subtitle: '优先拉起拼多多 App 查取件码',
      category: '快递外卖',
      url: 'https://mobile.yangkeduo.com',
      appScheme: 'pinduoduo://',
      iconName: 'local_shipping',
      tip: '快速打开查看拼多多驿站取件码',
    ),
    OfficialShortcut(
      id: 'meituan',
      title: '美团外卖 / 外卖柜',
      subtitle: '优先拉起美团 App 查送达与取餐码',
      category: '快递外卖',
      url: 'https://h5.waimai.meituan.com',
      appScheme: 'imeituan://',
      iconName: 'delivery_dining',
      tip: '下课前查看外卖柜位置，避免超时',
    ),
  ];
}
