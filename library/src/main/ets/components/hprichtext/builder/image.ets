import type { Attr, NodeInfo } from '../../../common/types';
import type { FancyImageOptions, LinkPressMethod, RichTextOption } from '../index';
import { _commonClick } from '../common';

@Builder
export function imageBuilder(item: NodeInfo, onLinkPress?: LinkPressMethod, richTextOption?: RichTextOption) {
  // Image(item.attr?.resource ? $r(item.attr?.src) : item.attr?.src)
  //   .fancyImage(item?.artUIStyleObject,
  //     item?.attr)
  //   .copyOption(richTextOption?.imageProp?.copyEnable ? CopyOptions.InApp : CopyOptions.None)
  //   .onClick((event) => {
  //     _commonClick(item, event, { resourceSrc: item.attr?.src }, onLinkPress)
  //   })
  //   .onError((error)=>{
  //     console.log(`==> imageBuilder: onError: ${JSON.stringify(error)}`)
  //   });
  HtmlImage({
    item: item,
    onLinkPress: onLinkPress,
    richTextOption: richTextOption
  })
}

@Extend(Image)
function fancyImage($$: FancyImageOptions = {}, attrs: Attr = {}) {
  .width($$.width)
  .height($$.height)
  .margin($$.margin)
  .padding($$.padding)
  .alt(attrs.alt)
  .opacity($$.opacity)
  .objectFit($$.objectFit)
}

enum ImgState{
  Loading, Success, Failed
}

@ComponentV2
struct HtmlImage{

  @Param @Require item: NodeInfo
  @Param onLinkPress?: LinkPressMethod = undefined
  @Param richTextOption?: RichTextOption = undefined

  @Local isLoading:ImgState = ImgState.Loading

  build() {
    if (this.richTextOption?.imageProp?.placeholderResource && this.isLoading === ImgState.Loading) {
      Image(this.richTextOption?.imageProp?.placeholderResource)
        .fancyImage(this.item?.artUIStyleObject,
          this.item?.attr)
    } else if (this.richTextOption?.imageProp?.errorResource && this.isLoading === ImgState.Failed) {
      Image(this.richTextOption?.imageProp?.errorResource)
        .fancyImage(this.item?.artUIStyleObject,
          this.item?.attr)
    } else {
      Image(this.item.attr?.resource ? $r(this.item.attr?.src) : this.item.attr?.src)
        .fancyImage(this.item?.artUIStyleObject,
          this.item?.attr)
        .copyOption(this.richTextOption?.imageProp?.copyEnable ? CopyOptions.InApp : CopyOptions.None)
        .onClick((event) => {
          _commonClick(this.item, event, { resourceSrc: this.item.attr?.src }, this.onLinkPress)
        })
        .onComplete(()=>{
          this.isLoading = ImgState.Success
          console.log(`==> imageBuilder: onComplete`)
        })
        .onError((error)=>{
          this.isLoading = ImgState.Failed
          console.log(`==> imageBuilder: onError: ${JSON.stringify(error)}`)
        });
    }
  }
}
