/*
import { hilog } from "@kit.PerformanceAnalysisKit";
import { fileIo, fileUri } from "@kit.CoreFileKit";
import { common } from "@kit.AbilityKit";

export class PictureUtil {
  public static getImageSource(pic: string): Resource | string | PixelMap{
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
}*/
