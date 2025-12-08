
export interface OrderList {
  orderNo: string,        // 订单号
  storeName: string,    // 店名
  remarks: string,      // 备注
  status: OrderStatus,   // 订单状态
  totalAmount:number,
  createTime: number,
  completeTime: number,
  items: OrderItem[];     // 订单项数组（关键：一个订单包含多个商品）
  /*quantity: number,
  price: number,
  title: string,
  pic: string,
  label: string*/
}
// 订单项接口（每个商品）
export interface OrderItem {
  foodId: number;       // 食品ID
  title: string;        // 食品名称
  pic: string;          // 食品图片
  label: string;        // 食品标签
  quantity: number;     // 购买数量
  price: number;        // 单价
}


export enum OrderStatus {
  UN_PAY, // 未支付
  COMMITED, // 制作中
  CANCELED, // 已取消
  COMPLETE  // 已完成
}

// 获取状态名称（用于显示）
export function getOrderStatusName(orderStatus: OrderStatus): string {
  switch (orderStatus) {
    case OrderStatus.UN_PAY:
      return "未支付";
    case OrderStatus.COMMITED:
      return "制作中";
    case OrderStatus.CANCELED:
      return "已取消";
    case OrderStatus.COMPLETE:
      return "已完成";
    default:
      return "未知状态"; // 添加默认情况，更安全
  }
}

// 将数据库数字转换为安全的枚举值
export function safeConvertToOrderStatus(statusNumber: number): OrderStatus {
  switch (statusNumber) {
    case OrderStatus.UN_PAY:
    case OrderStatus.COMMITED:
    case OrderStatus.CANCELED:
      return statusNumber as OrderStatus;
    default:
    // 可以记录日志或抛出异常
      console.warn(`无效的订单状态值: ${statusNumber}, 使用默认值 UN_PAY`);
      return OrderStatus.UN_PAY; // 返回默认值
  }
}

/*
// 验证是否为有效的订单状态
export function isValidOrderStatus(value: any): value is OrderStatus {
  return typeof value === 'number' &&
  [OrderStatus.UN_PAY, OrderStatus.COMMITED, OrderStatus.CANCELED].includes(value);
}*/
