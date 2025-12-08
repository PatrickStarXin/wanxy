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

import DatabaseService, { addition, multiply } from 'common_utils';
import { NavRouterMap, NavStackMap, RouterModule } from 'router_manage';
import { FoodDetail, FoodDetailRouteParam } from 'common_utils/src/main/ets/viewmodel/FoodModelData';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { fileIo, fileUri } from '@kit.CoreFileKit';
import { common } from '@kit.AbilityKit';
import { SpecificationOption, SpecificationTheme } from 'common_utils/src/main/ets/viewmodel/Specifications';

@Builder
export function PageFoodDetailBuilder() {
  PageFoodDetail()
}

@Entry
@Component
export struct PageFoodDetail {
  @State foodDetail: FoodDetail = new FoodDetail();     // 页面展示的商品详情对象
  @State buyNum: number = 0;
  @State isLoadingSpecifications: boolean = false;
  @State foodSpecification: SpecificationTheme[] = [];
  @LocalStorageLink("choosePrice") choosePrice: number = 0;
  @LocalStorageLink("buyFoods") buyFoods: Map<string, FoodDetail> = new Map<string, FoodDetail>();  // 购物车中存放的商品对象
  topRectHeight: string = AppStorage.get<number>('topRectHeight') + 'px';
  bottomRectHeight: string = AppStorage.get<number>('bottomRectHeight') + 'px';

  aboutToAppear(): void {
    const paramList: string[] = RouterModule.getNavParam({
      stackName: NavStackMap.MAIN_STACK,
      url: NavRouterMap.PAGE_FOOD_DETAIL,
    })


    if (paramList?.length && paramList[paramList.length - 1]) {
    hilog.info(0x0000, 'PageFoodDetail', `length: ${paramList?.length}, paramList: ${paramList[paramList.length - 1]}, boolean: ${paramList?.length && paramList[paramList.length - 1]}`);
      const foodDetailObj: FoodDetailRouteParam = JSON.parse(paramList[paramList.length - 1]) as FoodDetailRouteParam;
      // 首先从购物车获取数量（如果有）
      const cartItem = this.buyFoods.get(foodDetailObj.id);
      const cartBuyNum = cartItem ? cartItem.buyNum : 0;
      // 优先使用购物车中的数量，如果没有则使用路由参数的数量
      const actualBuyNum = cartBuyNum > 0 ? cartBuyNum : (foodDetailObj.buyNum || 0);
      // 使用FoodDetail构造函数创建实例，确保所有属性都有值
      this.foodDetail = new FoodDetail(
        foodDetailObj.id,
        foodDetailObj.title,
        foodDetailObj.desc,
        foodDetailObj.price,
        foodDetailObj.pic,
        foodDetailObj.label || '',
        actualBuyNum,
        foodDetailObj.category
      );
      hilog.info(0x0000, '初始化', `this.foodDetail.buyNum: ${this.foodDetail.buyNum}`);
    };

    this.loadOptionAndThemeByFood();
  }
  /**
   * 获取图片数据源
   * 支持base64和resourse两种格式
   * 重复，后续换成通用接口
   */
  getImageSource(pic: string): Resource | string | PixelMap{
    if (!pic || pic.trim() === '') {
      hilog.info(0x0000, 'FoodCategory_getImageSource', '图片路径为空，使用默认图片');
      return $r("app.media.food_main");
    }
    // 如果是完整的文件路径
    if (pic.startsWith('/') || pic.startsWith('file://')){
      hilog.info(0x0000, 'FoodCategory_getImageSource', `识别为文件路径: ${pic}`);

      try {
        // 检查文件是否存在
        const isFileExist = fileIo.accessSync(pic);
        if (isFileExist) {
          hilog.info(0x0000, 'FoodCategory_getImageSource', `文件存在: ${pic}`);
          // 使用 fileUri 来访问文件
          return fileUri.getUriFromPath(pic);
        }
        else {
          hilog.error(0x0000, 'FoodCategory_getImageSource', `文件不存在: ${pic}`);
        }
      } catch (err) {
        hilog.error(0x0000, 'FoodCategory_getImageSource', `文件访问失败: ${pic}, error: ${JSON.stringify(err)}`);
      }
      return $r("app.media.food_main");
    }

    // 如果是base64数据uri
    if (pic && pic.startsWith('data:image')) {
      hilog.info(0x0000, 'FoodCategory', '识别为base64图片');
      return pic;
    }
    // 如果是资源路径
    if (pic && pic.startsWith('app.media.')) {
      hilog.info(0x0000, 'FoodCategory', `识别为资源路径: ${pic}`);
      try {
        const resource = $r(pic);
        if (resource) {
          return resource;
        }
      } catch (error) {
        hilog.error(0x0000, 'FoodCategory', `资源路径转换失败: ${pic}, error: ${JSON.stringify(error)}`);
      }
    }
    // 如果是文件名，没有路径分隔符
    if (pic && !pic.includes('/') && !pic.includes('\\')) {
      // 尝试构建完整路径
      try {
        const context = getContext(this) as common.Context;
        const fullPath = context.filesDir + '/' + pic;
        hilog.info(0x0000, 'FoodCategory', `构建完整文件路径: ${fullPath}`);
        return fullPath;
      } catch (err) {
        hilog.error(0x0000, 'FoodCategory', '构建图片路径失败: ' + JSON.stringify(err));
      }
    }

    // 返回一个展位图
    hilog.warn(0x0000, 'FoodCategory', `无法识别的图片路径格式: ${pic}`);
    return $r("app.media.food_main");
  }

  async loadOptionAndThemeByFood() {
    const context = getContext(this) as common.Context;
    if (!context || this.foodDetail.id === null) {
      return
    }
    // 加载态，方法未跳出前为加载态，不加载数据，等跳出为完成，置为false
    this.isLoadingSpecifications = true;

    try {
      const themes = await DatabaseService.queryOptionAndThemeByFood(parseInt(this.foodDetail.id));
      // 处理查询结果
      if (!themes || themes.length === 0) {
        hilog.info(0x0000, 'PageFoodDetail', `商品 ${parseInt(this.foodDetail.id)} 没有配置规格`);
        this.foodSpecification = [];
        return;
      }
      this.foodSpecification = themes;
      hilog.info(0x0000, 'PageFoodDetail',`加载到 ${themes.length} 个规格主题 for foodId: ${this.foodDetail.id}`);
    } catch (err) {
      hilog.error(0x0000, 'PageFoodDetail',`加载规格信息失败: ${JSON.stringify(err)}`);
    }
    finally {
      this.isLoadingSpecifications = false;
    }
  }

  /*  async loadFoodSpecifications() {
      const context = getContext(this) as common.Context;
      if (!context || this.foodDetail.id === null) {
        return;
      }

      this.isLoadingSpecifications = true;

      try {
        // 查询食物关联的主题
        const themes = await DatabaseService.queryThemesByFood(parseInt(this.foodDetail.id))
        this.foodSpecification = themes;
        hilog.info(0x0000, 'PageFoodDetail',`加载到 ${themes.length} 个规格主题 for foodId: ${this.foodDetail.id}`);

        for(const theme of this.foodSpecification) {
          await this.loadSelectedOptionsForTheme(theme,parseInt(this.foodDetail.id));
        }
      } catch (err) {
        hilog.error(0x0000, 'PageFoodDetail',`加载规格信息失败: ${JSON.stringify(err)}`);
      } finally {
        this.isLoadingSpecifications = false;
      }
    }

    async loadSelectedOptionsForTheme(theme: SpecificationTheme, foodId: number) {
      try {
        // 查询该主题下该食物选中的选项
        const options = await DatabaseService.queryOptionsByFoodAndTheme(foodId,theme.themeId);
        theme.options = options;
        hilog.info(0x0000, 'PageFoodDetail', `主题 ${theme.displayName} 有 ${options.length} 个选项`);
      } catch (err) {
        hilog.error(0x0000, 'PageFoodDetail', `加载主题选项失败: ${JSON.stringify(err)}`);
      }
    }*/

  // 计算总价和金额
  async countNumAndPrice(buyNums: number) {
    // 1. 获取当前购物车中的数量和价格
    const currentItem = this.buyFoods.get(this.foodDetail.id);
    const currentNum = currentItem ? (currentItem.buyNum || 0) : 0;

    // 2. 计算新的数量
    const newNum = Math.max(0, currentNum + buyNums);
    // 3. 计算价格变化
    const priceChange = multiply(this.foodDetail.price, buyNums);

    if (buyNums > 0) {
      this.choosePrice = addition(this.choosePrice, priceChange);
    } else {
      this.choosePrice = Math.max(0, addition(this.choosePrice, priceChange));
    }
    this.foodDetail.buyNum = newNum;
    if (newNum <= 0) {
      // 数量为0，从购物车移除
      this.buyFoods.delete(this.foodDetail.id);
    } else {
      // 获取或创建商品项
      let exist = this.buyFoods.get(this.foodDetail.id);
      if (exist) {
        // 更新现有商品
        // 使用带参数的构造函数创建新实例
        const updatedItem = new FoodDetail(
          exist.id,
          exist.title,
          exist.desc,
          exist.price,
          exist.pic,
          exist.label || '',
          newNum,  // 使用新的数量
          exist.category
        );

        this.buyFoods.set(this.foodDetail.id, updatedItem);

        // 重新设置以触发LocalStorage更新
        this.buyFoods = new Map(this.buyFoods);
      } else {
        // 创建新的 FoodDetail 实例
        const newItem = new FoodDetail(
          this.foodDetail.id,
          this.foodDetail.title,
          this.foodDetail.desc,
          this.foodDetail.price,
          this.foodDetail.pic,
          this.foodDetail.label || '',
          newNum,  // 使用新的数量
          this.foodDetail.category
        );

        this.buyFoods.set(this.foodDetail.id, newItem);
      }
    }

     // this.choosePrice = isNaN(priceChange) ? 0 : priceChange;

     hilog.info(0x0000, 'PageFoodDetail',
       `数量变化: ${buyNums}, this.foodDetail.buyNum: ${this.foodDetail.buyNum},this.buyFoods.get(this.foodDetail.id)?.buyNum: ${this.buyFoods.get(this.foodDetail.id)?.buyNum},新数量: ${newNum}, 价格变化: ${priceChange}, 新总价: ${this.choosePrice}`);
  }

  build() {
    NavDestination() {
      Stack({ alignContent: Alignment.BottomStart }) {
        Scroll() {
          Column() {
            Image(this.getImageSource(this.foodDetail.pic))
              .height('40%').width('100%').objectFit(ImageFit.Fill)
            Row() {
              Column() {
                Text(this.foodDetail.title)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Color.Black)
                  .width('100%')

                if (this.foodDetail.label && this.foodDetail.label.trim() !== '') {
                  Text(this.foodDetail.label)
                    .fontSize(14)
                    .fontColor(Color.Gray)
                    .width('100%')
                    .margin({ top: 5 })
                }
                Text(`销量: ${this.foodDetail.buyNum} | 分类: ${this.foodDetail.category}`)
                  .fontSize(12)
                  .fontColor(Color.Gray)
                  .width('100%')
                  .margin({ top: 5 })
              }
              .layoutWeight(1) // 让Column占据剩余空间
              .padding(16)
              .backgroundColor(Color.White)
              Column() {
                if (this.buyFoods.get(this.foodDetail.id)?.buyNum === 0 || this.buyFoods.get(this.foodDetail.id)?.buyNum === undefined) {
                  Text("加入购物车")
                    .fontSize(14)
                    .fontColor(Color.White)
                    .textAlign(TextAlign.Center)
                    .backgroundColor($r("app.color.system_green"))
                    .padding({ left: 12, right: 12, top: 8, bottom: 8 })
                    .borderRadius(20)
                    .onClick(() => {
                      // ++this.buyNum;
                      this.countNumAndPrice(1);
                    })
                }
                else {
                  Row() {
                    Image($r('app.media.ic_public_remove'))
                      .width(25).height(25).objectFit(ImageFit.Fill)
                      .onClick(() => {
                        if (this.foodDetail.buyNum > 0) {
                           //--this.buyNum;
                          this.countNumAndPrice(-1);
                        }
                      });
                    Text(this.foodDetail.buyNum + '').fontSize(16).margin({ left: 10, right: 10 });
                    Image($r('app.media.ic_public_add_norm'))
                      .width(25).height(25).objectFit(ImageFit.Fill)
                      .onClick(() => {
                        //++this.buyNum;
                        this.countNumAndPrice(1);
                      })
                  }.justifyContent(FlexAlign.SpaceBetween)
                }
              }
              .justifyContent(FlexAlign.Center)
              .padding({ right: 16 })
            }
            .width('100%')
            .backgroundColor(Color.White)

            Column(){
              // 规格信息区域
              this.buildSpecificationsView()
            }
            .width('100%')
            .padding(16)
          }
          .width('100%')
          .margin({ bottom: 90 }) // 为底部悬浮购物车留出空间，避免内容被遮挡

        }.width('100%')
        .height('100%')
        .scrollBar(BarState.On)
        .scrollable(ScrollDirection.Vertical)


        // 悬浮购物车
        Column() {
          Row() {
            Text('￥' + this.choosePrice + '')
              .fontSize(16)
              .fontWeight(600)
              .layoutWeight(1) // 让总价占据剩余空间，这样按钮就在右边

            Text("去结算")
              .fontSize(16)
              .fontColor(Color.White)
              .backgroundColor($r("app.color.system_green"))
              .padding({ left: 20, right: 20, top: 10, bottom: 10 })
              .borderRadius(20)
          }
          .width('100%')
          .height('100%')
          .alignItems(VerticalAlign.Center)

        }
        .height(90)
        .width('100%')
        .padding({ left: '5%', right: '5%' })
        .borderWidth({ top: 2 })
        .borderColor($r("app.color.border_color"))
        .backgroundColor(Color.White)
        //.position({ x: 0, y: 0 })
        .align(Alignment.Bottom) // 固定在底部
      }
      .width('100%')
      .height('100%')
    }
    .title('美食详情')
    .padding({ bottom: this.bottomRectHeight, top: this.topRectHeight})
  }

  // 主题项
  @Builder
  buildSpecificationsView() {
    Column() {
      Row() {
        Text('规格信息')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.Black)
        Blank()
        Text(this.isLoadingSpecifications ? '加载中...' : `${this.foodSpecification.length}个规格`)
          .fontSize(12)
          .fontColor(Color.Gray)
      }
      .width('100%')
      .padding(10)

      if (this.isLoadingSpecifications)  {
        // 无规格信息
        Text('加载中')
          .fontSize(14)
          .fontColor(Color.Gray)
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding(20)
      } else {
        if (this.foodSpecification.length === 0) {
          Text('暂无额外信息')
            .fontSize(14)
            .fontColor(Color.Gray)
            .width('100%')
            .textAlign(TextAlign.Center)
            .padding(20)
        } else {
          // 显示规格信息
          Column() {
            ForEach(this.foodSpecification, (theme: SpecificationTheme) => {
              this.buildThemeItem(theme)
            })
          }
          .width('100%')
        }
      }
    }
    .width('100%')
    .margin({ top: 10, bottom: 10 })
    .padding(10)
    .backgroundColor($r('app.color.system_bg_white'))
    .borderRadius(8)
    .shadow({ radius: 4, color: '#1A000000', offsetX: 0, offsetY: 2 })
  }

  // 选项项
  @Builder
  buildThemeItem(theme: SpecificationTheme) {
    Column() {
      Column() {
        Column() {
          Text(theme.displayName)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.Black)
          Text(`ID: ${theme.themeId} | 类型: ${theme.themeType === 'system' ? '系统' : '自定义'} | ${theme.required ? '必选':'可选'} | ${theme.multiSelect ? '多选' : '单选'}`)
            .fontSize(12)
            .fontColor(Color.Gray)
        }
        .width('100%')
        .margin({ bottom: 8 })

        // 选项信息
        if (theme.options) {
          Column() {
            Text('选项:')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(Color.Black)
              .width('100%')
              .margin({ bottom: 5 })

            ForEach(theme.options, (option: SpecificationOption) => {
              Row() {
                Text(option.displayName)
                  .fontSize(14)
                  .layoutWeight(1)
                if (option.extraPrice > 0) {
                  Text(`+￥${option.extraPrice}`)
                    .fontSize(12)
                    .fontColor($r('app.color.system_green'))
                    .margin({ right: 10 })
                }
                if (option.isDefault) {
                  Text('默认')
                    .fontSize(10)
                    .fontColor(Color.White)
                    .backgroundColor($r('app.color.system_blue'))
                    .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                    .borderRadius(4)
                }
                Text(`ID: ${option.optionId} | ${option.optionName} | ${option.themeId} | ${option.sortOrder}` )
                  .fontSize(10)
                  .fontColor(Color.Gray)
              }
              .width('100%')
              .padding(8)
              .backgroundColor($r('app.color.system_bg_white'))
              .borderRadius(4)
              .margin({ bottom: 4 })
            })
          }
          .width('100%')
          .padding(8)
          .backgroundColor($r('app.color.system_bg_subtle'))
          .borderRadius(6)
        }
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor($r('app.color.system_bg_white'))
    .border({ width: 1, color: $r('app.color.border_color') })
    .borderRadius(8)
    .margin({ bottom: 10 })
  }
}
























