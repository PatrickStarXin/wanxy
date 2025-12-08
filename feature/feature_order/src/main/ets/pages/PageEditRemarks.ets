import { common } from "@kit.AbilityKit";
import { promptAction } from "@kit.ArkUI";
import { AnimatedMap, NavRouterMap, NavStackMap, RouterModule } from "router_manage";

const TAG = 'PageEditRemarks';

@Builder
export function PageEditRemarksBuilder() {
  PageEditRemarks()
}

@Component
export struct PageEditRemarks {
  @State remarks: string = '';
  @State maxLength: number = 50;
  @State showErrorDialog: boolean = false;
  @State ErrorMessage: string = '';
  private context = getContext(this) as common.UIAbilityContext;

  build() {
    NavDestination() {
      Column() {
        // 文本输入区域
        TextInput({text: this.remarks, placeholder: '请输入口味, 偏好等内容'})
          .width('100%')
          .height(120)
          .fontSize(16)
          .padding(10)
          .borderRadius(8)
          .backgroundColor(Color.White)
          .onChange((value: string) => {
            if (value.length <= this.maxLength) {
              this.remarks = value;
            }
            else {
              this.showErrorDialog = true;
              this.ErrorMessage = '请填写食物名称、价格及分类';
              promptAction.showToast({
                message: this.ErrorMessage,
                duration: 1500,
                bottom: 350 // 尝试不同的值来调整离底部的距离
              });
            }
          })

        // 字数统计
        Row() {
          Text(`${this.remarks.length}/${this.maxLength}`)
            .fontSize(12)
            .fontColor(this.remarks.length >= this.maxLength ? Color.Red : Color.Gray)
        }
        .width('100%')
        .justifyContent(FlexAlign.End)
        .padding({ right: 10 })

        Row() {
          Button('保存', {type: ButtonType.Normal})
            .width('90%')
            .height(50)
            .fontSize(18)
            .fontColor(Color.White)
            .backgroundColor($r("app.color.system_green"))
            .borderRadius(8)
            .onClick(() => {
              RouterModule.getNavParam({
                stackName: NavStackMap.MAIN_STACK,
                url: NavRouterMap.PAGE_EDIT_REMARKS,
                animateSwitch: AnimatedMap.ON,
              })
              RouterModule.pop(NavStackMap.MAIN_STACK);
            })
        }

      }
    }
    .title('备注')
    //.backButtonIcon('保存')
    .padding({ top: 20 }) // 给标题栏增加上边距
  }
}









