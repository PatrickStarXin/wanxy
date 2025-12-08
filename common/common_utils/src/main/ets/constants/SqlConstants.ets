
export default class SqlConstants {

  // 开启外键
  static readonly ENABLE_FOREIGN_KEY_SUPPORT: string =
    'PRAGMA foreign_keys = ON;'

  /***
   * food
   */
  // 创建菜单信息表
  static readonly CREATE_FOOD_INFO_TABLE_SQL : string =
    'CREATE TABLE IF NOT EXISTS FOOD_INFO (ID INTEGER PRIMARY KEY AUTOINCREMENT, TITLE TEXT NOT NULL, SALES INTEGER, PRICE INTEGER, PIC BLOB, LABEL TEXT,TYPE INTEGER)';

  // 创建菜品种类表
  static readonly CREATE_FOOD_CATEGORY_TABLE_SQL : string =
    'CREATE TABLE IF NOT EXISTS FOOD_CATEGORY (ID INTEGER PRIMARY KEY AUTOINCREMENT, CATEGORY TEXT NOT NULL)';

  // 查询所有菜单数据
  static readonly QUERY_ALL_FOOD_INFO_SQL: string =
    'SELECT A.ID, A.TITLE, A.SALES, B.CATEGORY, A.PRICE, A.PIC, A.LABEL ' +
      'FROM FOOD_INFO A ' +
      'INNER JOIN FOOD_CATEGORY B ON A.TYPE = B.ID ' +// 明确指定JOIN条件
      'ORDER BY SALES';
  /***
   * user
   */
  // 创建消费者用户表
  //////// 其他信息待添加
  static readonly CREATE_USERS_CONSUMER_SQL: string =
    'CREATE TABLE IF NOT EXISTS USER_CONSUMER (' +
      'user_id INTEGER PRIMARY KEY AUTOINCREMENT,' +
      'user_name text not null' +        // 用户名（获取到的用户名，如华为账号名）
      ')';

  /***
   * order
   */
  //
  /***
   * 创建订单表
   * CREATE TABLE IF NOT EXISTS orders (
   * id INTEGER PRIMARY KEY AUTOINCREMENT,
   * order_no TEXT NOT NULL UNIQUE,       // 订单号
   * store_name TEXT NOT NULL,        // 店铺名称
   * user_id TEXT NOT NULL,         // 关联用户id
   * remarks TEXT,            // 备注（同一个订单多个商品只有一个备注）
   * status INTEGER DEFAULT 0,      // 订单状态
   * user_visible INTEGER DEFAULT 1,      // 分级控制可见， 用户可见否，用于软删除
   * store_visible INTEGER DEFAULT 1,       // 商家可见否
   * total_amount REAL,         // 总价,整数分存储
   * created_time INTEGER DEFAULT (strftime('%s', 'now')),        // 创建时间
   * updated_time INTEGER DEFAULT (strftime('%s', 'now'))         // 订单完成时间
   */
  static readonly CREATE_ORDERS_TABLE_SQL: string =
    `CREATE TABLE IF NOT EXISTS ORDERS (
      ORDER_NO TEXT PRIMARY KEY,
      STORE_NAME TEXT NOT NULL,
      USER_ID INTEGER NOT NULL,
      REMARKS TEXT,
      STATUS INTEGER DEFAULT 0,
      USER_VISIBLE INTEGER DEFAULT 1,
      STORE_VISIBLE INTEGER DEFAULT 1,
      TOTAL_AMOUNT INTEGER,
      CREATED_TIME INTEGER DEFAULT (STRFTIME('%S', 'NOW')),
      COMPLETE_TIME INTEGER DEFAULT (STRFTIME('%S', 'NOW'))
    )`;

  // 创建订单明细表
  // 外键关联，级联删除和级联更新，删除订单数据时，订单明细也得同步删除
  // 存储当时的历史单价
  static readonly CREATE_ORDERS_ITEM_TABLE_SQL: string =
    `CREATE TABLE IF NOT EXISTS ORDER_ITEMS (
      ORDER_ID INTEGER PRIMARY KEY AUTOINCREMENT,
      ORDER_NO TEXT NOT NULL,
      FOOD_ID INTEGER NOT NULL,
      QUANTITY INTEGER NOT NULL DEFAULT 1,
      PRICE INTEGER,
      FOREIGN KEY (ORDER_ID) REFERENCES ORDERS(ID) ON DELETE CASCADE ON UPDATE CASCADE
    )`;

  // 索引
  static readonly CREATE_ORDER_INDEXES: string[] = [
    'CREATE INDEX IF NOT EXISTS idx_orders_user_id ON orders(user_id);',
    'CREATE INDEX IF NOT EXISTS idx_orders_order_no ON orders(order_no);',
    'CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON order_items(order_id);'
  ];

  // 触发器
  static readonly CREATE_ORDER_TRIGGERS: string[] = [
    `CREATE TRIGGER IF NOT EXISTS orders_update_time
     AFTER UPDATE ON orders
     BEGIN
       UPDATE orders SET updated_at = (strftime('%s', 'now')) WHERE id = NEW.id;
     END;`
  ];

  // 查询订单列表
  /////////// 后续添加用户id条件筛选
  static readonly QUERY_ORDER_LIST_BY_USER_SQL: string =
    `SELECT O.ORDER_NO,
       O.STORE_NAME,
       O.REMARKS,
       O.STATUS,
       O.TOTAL_AMOUNT,
       O.CREATED_TIME,
       O.COMPLETE_TIME,
       OI.QUANTITY,
       OI.PRICE,
       FI.TITLE,
       FI.PIC,
       FI.LABEL,
       OI.FOOD_ID
  FROM ORDERS O
  LEFT JOIN ORDER_ITEMS OI ON O.ORDER_NO= OI.ORDER_NO
  LEFT JOIN FOOD_INFO FO ON OI.FOOD_ID = FO.ID
    WHERE USER_VISIBLE = 1
		ORDER BY OI.ORDER_NO,OI.ORDER_TIME`;

  /***
   * 自定义搭配数据存储表
   */
  // 规格主题表（系统预设 + 商家自定义）
  static readonly CREATE_SPECIFICATION_THEMES: string =
    'CREATE TABLE SPECIFICATION_THEMES (' +
      ' THEME_ID INTEGER PRIMARY KEY AUTOINCREMENT,' +      // 主题id
      '  THEME_NAME TEXT NOT NULL,' +           // 主题名称：规格、温度、甜度等
      '  DISPLAY_NAME TEXT NOT NULL, ' +          // 显示名称
      '  THEME_TYPE TEXT, ' +         // 类型：SYSTEM(系统预设) / CUSTOM(商家自定义)
      '  REQUIRED INTEGER DEFAULT 0,' +            // 是否必选：0否 1是
      '  MULTI_SELECT INTEGER DEFAULT 0,' +        // 是否多选：0否 1是
      '  SORT_ORDER INTEGER DEFAULT 0)';

  // 规格选项表
  static readonly CREATE_SPECIFICATION_OPTIONS: string =
    'CREATE TABLE SPECIFICATION_OPTIONS (' +
      '  OPTION_ID INTEGER PRIMARY KEY AUTOINCREMENT,' +      // 选项id
      '  THEME_ID INTEGER,' +                     // 绑定的主题id
      //    '  FOOD_ID INTEGER,' +                    // 关联商品，为0表示全局选项
      '  OPTION_NAME TEXT NOT NULL,' +          // 选项名称：中杯、大杯等
      '  DISPLAY_NAME TEXT NOT NULL,' +         // 显示名称
      '  EXTRA_PRICE REAL DEFAULT 0,' +         // 额外价格
      '  IS_DEFAULT INTEGER DEFAULT 0,' +     // 是否默认选项
      '  SORT_ORDER INTEGER DEFAULT 0' +
      ')';

  // 商品规格关联表
  static readonly CREATE_FOOD_SPECIFICATIONS: string =
    'CREATE TABLE FOOD_SPECIFICATIONS (' +
      '  ID INTEGER PRIMARY KEY AUTOINCREMENT,' +
      '  FOOD_ID INTEGER,' +      // 绑定的食物id
      '  THEME_ID INTEGER,' +     // 绑定的主题id
      '  OPTION_IDS TEXT,' +     // 绑定的选项，再通过选项id关联查询主题信息
      '  REQUIRED INTEGER DEFAULT 0' +
      ')';
  // 查询系统预设主题
  static readonly QUERY_SYSTEM_THEMES_SQL: string =
    `SELECT * FROM SPECIFICATION_THEMES WHERE theme_type = 'system' ORDER BY sort_order`;

  // 查询商家自定义主题
  static readonly QUERY_CUSTOM_THEMES_SQL: string =
    `SELECT * FROM SPECIFICATION_THEMES WHERE theme_type = 'custom' ORDER BY sort_order`;

  // 查询主题的所有选项
  static readonly QUERY_OPTIONS_BY_THEME_SQL: string =
    `SELECT * FROM SPECIFICATION_OPTIONS WHERE theme_id = ? ORDER BY sort_order`;


  // 查询商品的所有规格主题
  /*  static readonly QUERY_THEMES_BY_FOOD_SQL: string =
      `SELECT st.*, fs.required
       FROM SPECIFICATION_THEMES st
       INNER JOIN FOOD_SPECIFICATIONS fs ON st.theme_id = fs.theme_id
       WHERE fs.food_id = ?
       ORDER BY st.sort_order`;

    // 查询商品规格的所有选项
    static readonly QUERY_OPTIONS_BY_FOOD_AND_THEME_SQL: string =
      `SELECT so.*
       FROM SPECIFICATION_OPTIONS so
       WHERE so.theme_id = ? AND (so.food_id = 0 OR so.food_id = ?)
       ORDER BY so.sort_order`;*/

  // 查询商品的所有主题及选项,FOOD_SPECIFICATIONS的选项几个到DatabaseService中拆分再关联SPECIFICATION_OPTIONS处理
  static readonly QUERY_OPTION_AND_THEME_BY_FOOD_SQL: string =
    `SELECT ST.*, FS.OPTION_IDS,FS.REQUIRED
    FROM FOOD_SPECIFICATIONS FS
    INNER JOIN SPECIFICATION_THEMES ST ON FS.THEME_ID = ST.THEME_ID
    WHERE FS.FOOD_ID =?
    ORDER BY ST.SORT_ORDER`


  // 插入规格主题
  static readonly INSERT_SPECIFICATION_THEME_SQL: string =
    `INSERT INTO SPECIFICATION_THEMES (theme_name, display_name, theme_type, required, multi_select, sort_order)
     VALUES (?, ?, ?, ?, ?, ?)`;

  // 插入规格选项
  static readonly INSERT_SPECIFICATION_OPTION_SQL: string =
    `INSERT INTO SPECIFICATION_OPTIONS (theme_id, option_name, display_name, extra_price, is_default, sort_order)
     VALUES (?, ?, ?, ?, ?, ?)`;

  // 插入商品规格关联
  static readonly INSERT_FOOD_SPECIFICATION_SQL: string =
    `INSERT INTO FOOD_SPECIFICATIONS (food_id, theme_id, option_ids, required) VALUES (?, ?, ?, ?)`;

  // 更新商品规格选项的关系
  static readonly UPDATE_FOOD_SPECIFICATION_OPTION_IDS_SQL: string =
    `UPDATE FOOD_SPECIFICATIONS SET option_ids = ? WHERE food_id = ? AND theme_id = ?`;

}



