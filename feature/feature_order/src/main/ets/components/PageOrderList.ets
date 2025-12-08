/*
 * Copyright (c) 2025 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import DatabaseService, { Logger, OrderType, PreferenceUtil } from 'common_utils';
import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { FoodDetail } from 'feature_food';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { getOrderStatusName, OrderItem, OrderList,
  OrderStatus } from 'common_utils/src/main/ets/viewmodel/OrdersViewModel';

@Component
export struct PageOrderList {
  @State orders: OrderList[] = [];
  private context = getContext(this) as common.UIAbilityContext;
  private scroller: Scroller = new Scroller();
 // @State orderList: OrderDetail[] = []
  topRectHeight: string = AppStorage.get<number>('topRectHeight') + 'px';

  async aboutToAppear() {
    try {
      await DatabaseService.createObjectiveRDB(this.context);
      hilog.info(0x0000, 'PageOrderPreview', '数据库连接成功');

      await DatabaseService.createOrdersTable();
      hilog.info(0x0000, 'PageOrderPreview', '订单表创建成功');

      await this.loadOrderInfo();
    } catch (err) {
      hilog.error(0x0000, 'PageOrderPreview', '获取上下文失败: ' + JSON.stringify(err));
    }
  }

  async loadOrderInfo() {
    try {
      this.orders = await DatabaseService.queryOrderListByUser();
      hilog.info(0x0000, 'loadFoodDataFromDB', `获取到食品数据: ${this.orders.length} 条`);

    } catch (err) {
      hilog.error(0x0000, 'PageOrderList', '预处理失败: ' + err);
    }
  }

  build() {
    Column() {
      Row() {
        Text("订单列表").fontWeight(600).fontSize(18).alignSelf(ItemAlign.Start).margin({ left: 15, top: 20 })
      }.justifyContent(FlexAlign.Start).width('100%').height(50)


      List({ scroller: this.scroller }) {
        ForEach(this.orders, (order: OrderList) => {
          ListItem() {
            this.buildOrderCard(order)
          }
        }, (order: OrderList) => order.orderNo)  // 使用订单号作为key
      }
      .width('100%')
      .padding(10)
      .scrollBar(BarState.Off)
      .layoutWeight(1)
    }.width('100%').height('100%').backgroundColor($r("app.color.system_bg_white")).padding({top: this.topRectHeight})

  }

  @Builder
  buildOrderCard(order: OrderList) {
    Column() {
      // 订单头部：店铺名和状态
      Row() {
        Text(order.storeName)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)

        Text(getOrderStatusName(order.status))
          .fontSize(12)
          .fontColor(getStateColor(order.status))
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .backgroundColor(getStatusBackground(order.status))
          .borderRadius(12)
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .width('100%')
      .padding({ left: 12, right: 12, top: 12 })

      // 订单商品列表
      Column() {
        ForEach(order.items, (item: OrderItem, index: number) => {
          this.buildOrderItemRow(item, index)
        }, (item: OrderItem) => JSON.stringify(item.foodId))
      }
      .margin({ top: 8 })

      // 订单底部：备注、时间、总价
      Column() {
        // 备注
        if (order.remarks && order.remarks.trim().length > 0) {
          Row() {
            Text("备注：" + order.remarks)
              .fontSize(12)
              .fontColor(Color.Gray)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .width('100%')
          .margin({ bottom: 4 })
        }

        // 时间和总价
        Row() {
          Text("下单时间：" + getFormatTime(order.createTime))
            .fontSize(12)
            .fontColor(Color.Gray)

          Text("总计：￥" + order.totalAmount)
            .fontSize(16)
            .fontColor(Color.Red)
            .fontWeight(FontWeight.Medium)
        }
        .justifyContent(FlexAlign.SpaceBetween)
        .width('100%')
      }
      .padding({ left: 12, right: 12, bottom: 12 })
      .borderWidth({ top: 1 })
      .borderColor(0xE0E0E0)
      .margin({ top: 8 })
    }
    .borderRadius(8)
    .backgroundColor(Color.White)
    .margin({ bottom: 12 })
    .shadow({ radius: 4, color: 0x1A000000, offsetX: 0, offsetY: 2 })
  }


  @Builder
  buildOrderItemRow(item: OrderItem, index: number) {
    Row() {
      // 商品图片
      Image(item.pic ? item.pic : $r("app.media.food_1"))
        .width(50)
        .height(50)
        .borderRadius(4)
        .objectFit(ImageFit.Cover)
        .margin({ right: 12 })

      // 商品信息
      Column() {
        Row() {
          Text(item.title)
            .fontSize(14)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
        }

        Row() {
          Text(item.label || "暂无标签")
            .fontSize(12)
            .fontColor(Color.Gray)
        }
        .margin({ top: 2 })
      }
      .layoutWeight(1)

      // 单价和数量
      Column() {
        Text('￥' + item.price)
          .fontSize(14)
          .fontColor(Color.Red)

        Text("×" + item.quantity)
          .fontSize(12)
          .fontColor(Color.Gray)
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.End)
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 8, bottom: 8 })
    .backgroundColor(index % 2 === 0 ? 0x10F5F5F5 : Color.Transparent)
  }

}



function getFormatTime(timeStamp: number) {
  let date = new Date(timeStamp)
  return (
    [
      date.getFullYear(),
      padTo2Digits(date.getMonth() + 1),
      padTo2Digits(date.getDate()),
    ].join('-') +
      ' ' +
    [
      padTo2Digits(date.getHours()),
      padTo2Digits(date.getMinutes()),
      padTo2Digits(date.getSeconds()),
    ].join(':')
  );
}

function padTo2Digits(num: number) {
  return num.toString().padStart(2, '0');
}

function getStateColor(status: OrderStatus): ResourceColor {
  switch (status) {
    case OrderStatus.UN_PAY:
      return Color.Red;
    case OrderStatus.COMMITED:
      return 0xFF9800; // 橙色
    case OrderStatus.CANCELED:
      return Color.Gray;
    default:
      return Color.Black;
  }
}

function getStatusBackground(status: OrderStatus): ResourceColor {
  switch (status) {
    case OrderStatus.UN_PAY:
      return 0x1AFF0000; // 浅红色背景
    case OrderStatus.COMMITED:
      return 0x1AFF9800; // 浅橙色背景
    case OrderStatus.CANCELED:
      return 0x1A9E9E9E; // 浅灰色背景
    default:
      return Color.Transparent;
  }
}



















