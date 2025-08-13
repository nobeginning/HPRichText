import { HPRichTextV2, NodeInfo, RichTextOptionModelV2 } from '@nobeginning/hp-richtext';
import { LengthMetrics } from "@kit.ArkUI"

@Builder
export function TestingPageBuilder() {
  TestingPage()
}

@Preview
@Entry
@ComponentV2
struct TestingPage{

  baseFontSize = 14

  html = `
  9.异常题干<sup>321</sup><br>Testing<sub>2</sub><br>456<sub>654</sub><br><sup><strong>粗体</strong></sup><br><br><em>斜体</em>
  <br>
  <img src="https://testtk.ipmph.com/file/images/hntImg/3948fa66957b4cf4a438a1735e09523a-1.png" class="HNT">
  <img src="https://testtk.ipmph.com/file/images/hntImg/3948fa66957b4cf4a438a1735e09523a-1.png">
  <img src="https://testtk.ipmph.com/file/images/hntImg/3948fa66957b4cf4a438a1735e09523a.png" class="HNT">
  <br>
  END
  `
  // <br>
  // <br>
  // <em>斜体</em>
  // <br>
  // <br>
  // <em>##<img src="https://testtk.ipmph.com/exam_bspt/upload/img/191069c795ae4d429292a1e5779dfef8.png">####<img src="https://testtk.ipmph.com/exam_bspt/upload/img/a9378e5d4bc04ee6973e82bc47a8a361.png">####<img src="https://testtk.ipmph.com/exam_bspt/upload/img/45d130d0fbc74b58af0aaed1cac3105d.png">##</em>
  // <br>
  // <em>★☆●◎</em>
  // <br>
  // <em>##<img src="https://testtk.ipmph.com/exam/upload/img/9b94c5e7eca9459ab7bb239f3d59ac96.png" chemistry="true">##</em>
  // <br>
  // <em>##<img src="https://testtk.ipmph.com/exam/upload/img/9af47f9bcf154b2a92c2d1e48d23122f.png" chemistry="2">##</em>
  // <br>
  // ##<img src="https://testtk.ipmph.com/file/images/hntImg/3948fa66957b4cf4a438a1735e09523a.png" class="HNT">##66##<img src="https://testtk.ipmph.com/file/images/hntImg/9855d40aa0f946bebee23f70594ae701.png" class="HNT">####<img src="https://testtk.ipmph.com/file/images/hntImg/dbab1afb5f0f48ffb6a5a791d86c19ab.jpg" class="HNT">####<img src="https://testtk.ipmph.com/file/images/hntImg/b78ed448063e487bbe405aea4dd6bcdb.png" class="HNT">####<img src="https://testtk.ipmph.com/file/images/hntImg/365646c8d8b74ea081fbf8e6dde92007.png" class="HNT">####<img src="https://testtk.ipmph.com/file/images/hntImg/7a09ce464d244048a2b620da8127965f.png" class="HNT">##
  // <br>
  // `

  model = new RichTextOptionModelV2()

  private scroller:Scroller = new Scroller()

  aboutToAppear(): void {
    const finalHtml = this.processRareWordsLink(this.html)
    // console.log(`==> B ${this.html}`)
    let data = finalHtml.replaceAll(/<(\/?)br([^<>]*?)>/g, '\n').replaceAll('##', '').replaceAll(/<(\/?)p([^<>]*?)>/g, '')
    if (data == null) {
      data = ""
    }
    // console.log(`==> A ${data}`)

    this.model.needScroll = false
    this.model.richTextOption = {
      content: data,
      baseFontSize:14,
      imageProp:{
        objectFit: 'ScaleDown',
        errorResource: $r('app.media.imgplaceholder')
      },
      customHandler:{
        start(node:NodeInfo){
          const tag = node.tag
          if (!tag) {
            return
          }
          if (tag == 'sup') {
            console.log(`==> customHandler start: <sup> : ${JSON.stringify(node)}`)
          }
        },
        end:null,
        chars(node:NodeInfo){
          const tag = node.tag
          if (!tag) {
            return
          }
          if (tag == 'sup') {
            console.log(`==> customHandler chars: <sup> : ${JSON.stringify(node)}`)
          }
        }
      }
    }
  }

  build() {
    NavDestination() {
      Scroll(this.scroller){
        Column(){
          Text(){
            Span('Normal')
              .fontSize(14)
            Span('sup')
              .fontSize(8)
              .baselineOffset(LengthMetrics.vp(10))
            Span('Normal')
              .fontSize(14)
            Span('sup')
              .fontSize(8)
              .baselineOffset(LengthMetrics.vp(-2))
          }
          Stack() {
            HPRichTextV2({
              richTextModel: this.model
            })
          }
        }
        .width('100%')
        .height('100%')
        .margin({top: 32})
        .justifyContent(FlexAlign.Start)
      }
      .width('100%')
      .height('100%')
    }
    .hideTitleBar(true)
    .hideToolBar(true)
  }



  processRareWordsLink(data:string):string{
    let result = data
    // const imgTagRegex = /<\s*img\s+src=(['"][^">]*?['"])\s+([a-zA-Z]+\s*=\s*['"][^">]*['"]\s+)*class=['"]([^">]*([Hh][Nn][Tt])[^>]*)['"]\s*\/?\s*>\s*(<\s*\/\s*img\s*>)*/gis;
    const imgTagRegex = /<\s*img\s+src=(['"][^'">]*['"])(\s+([^>])*\s*)*>\s*(<\s*\/\s*img\s*>)*/gis;
    const match = data.match(imgTagRegex)
    match?.forEach((item)=>{
      console.log(`==> processRareWordsLink match: ${item}`)
      const srcRegex = /src=['"]([^">]*?)['"]/gis
      const execResult = srcRegex.exec(item)
      if (execResult && execResult.length>1) {
        const src = execResult[1]
        console.log(`==> processRareWordsLink item src: ${src}`)
        // 处理URL片段标识符
        const GeneratedDestructArray_1 = src.split('#');
        const baseUrl = GeneratedDestructArray_1[0];
        const fragment = GeneratedDestructArray_1[1];

        // 检查URL中是否已有查询参数
        const separator = baseUrl.includes('?') ? '&' : '?';

        const hntRegex = /class=['"]+([a-zA-Z0-9]+\s+)*([Hh][Nn][Tt])+(\s+[a-zA-Z0-9]+\s*)*['"]/gis
        const hntExecResult = hntRegex.exec(item)
        let height = this.baseFontSize
        let suffix = ''
        if (hntExecResult && hntExecResult.length > 1) {
          height = this.baseFontSize
          suffix = `${separator}class=HNT`
          console.log(`==> processRareWordsLink Class Info: ${hntExecResult}; Set img height: ${height}; Suffix: ${suffix}`)
        } else {
          height = this.baseFontSize * 1.5
          console.log(`==> processRareWordsLink Class Info: ${hntExecResult}; Set img height: ${height}; No Suffix.`)
        }

        // 添加后缀参数并保留片段
        const finalSrc = `"${baseUrl}${suffix}${fragment ? '#' + fragment : ''}" style="height:${height}px;"`;
        // const finalSrc = `"${baseUrl}" style="height:14px;"`;
        const finalItem = item.replace(`"${src}"`, finalSrc)
        console.log(`==> processRareWordsLink final item src: ${finalSrc}`)
        console.log(`==> processRareWordsLink final item: ${finalItem}`)
        result = result.replace(item, finalItem)
      } else {
        console.log(`==> processRareWordsLink item src: Not Match`)
      }
    })
    return result
  }

  //<\s*img\s+src=(['"][^'">]*['"])(\s+([^>])*\s*)*>\s*(<\s*\/\s*img\s*>)*
  processOtherImgLink(data:string):string{
    let result = data
    const imgTagRegex = /<\s*img\s+src=(['"][^'">]*['"])(\s+([^>])*\s*)*>\s*(<\s*\/\s*img\s*>)*/gis;
    const match = data.match(imgTagRegex)
    console.log(`==> processOtherImgLink match: ${match}`)
    match?.forEach((item)=>{
      console.log(`==> processOtherImgLink match: ${item}`)
      const srcRegex = /src=['"]([^">]*?)['"]/gis
      const execResult = srcRegex.exec(item)
      if (execResult && execResult.length>1) {
        const src = execResult[1]
        console.log(`==> processOtherImgLink item src: ${src}`)
        // 处理URL片段标识符
        const GeneratedDestructArray_1 = src.split('#');
        const baseUrl = GeneratedDestructArray_1[0];
        const fragment = GeneratedDestructArray_1[1];

        // 检查URL中是否已有查询参数
        const separator = baseUrl.includes('?') ? '&' : '?';

        // 添加后缀参数并保留片段
        const finalSrc = `"${baseUrl}${separator}class=HNT${fragment ? '#' + fragment : ''}" style="height:14px;"`;
        // const finalSrc = `"${baseUrl}" style="height:14px;"`;
        const finalItem = item.replace(`"${src}"`, finalSrc)
        console.log(`==> processOtherImgLink final item src: ${finalSrc}`)
        console.log(`==> processOtherImgLink final item: ${finalItem}`)
        result = result.replace(item, finalItem)
      } else {
        console.log(`==> processOtherImgLink item src: Not Match`)
      }
    })
    return result
  }
}