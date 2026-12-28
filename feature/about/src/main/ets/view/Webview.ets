import { webview } from "@kit.ArkWeb";

@Component
export default struct Webview {
  controller: webview.WebviewController = new webview.WebviewController();
  @Consume("WebPageStack") aboutPageStack: NavPathStack;
  @State webSrc: string = "https://baidu.com";

  private intervalId: number = -1;
  private timeoutId: number = -1;

  aboutToDisappear(): void {
    this.stopUrlPolling();
  }

  private stopUrlPolling(): void {
    clearInterval(this.intervalId);
    clearTimeout(this.timeoutId);
    this.intervalId = -1;
    this.timeoutId = -1;
  }

  private startUrlPolling(): void {
    if (this.intervalId === -1) {
      this.intervalId = setInterval(() => {
        const url: string = this.controller.getUrl();
        if (url !== this.webSrc) {
          this.webSrc = url;
        }
      }, 100);
    }
    clearTimeout(this.timeoutId);
    this.timeoutId = setTimeout(() => {
      this.stopUrlPolling();
    }, 5000);
  }

  build() {
    NavDestination() {
      Column() {
        Row() {
          TextInput({ placeholder: "请输入网址", text: this.webSrc })
            .layoutWeight(1)
            .backgroundColor(Color.White)
            .onChange((value: string) => {
              this.webSrc = value;
            })
            .backgroundColor("#ffececec")
            .width("70%")
          Image($rawfile("go_ahead.svg"))
            .width("8%")
            .backgroundColor(Color.White)
            .onClick(() => {
              this.controller.loadUrl(this.webSrc);
            })
            .borderRadius("50%")
          Image($rawfile("back.svg"))
            .width("8%")
            .backgroundColor(Color.White)
            .onClick(() => {
              this.controller.backward();
            })
            .borderRadius("50%")
          Image($rawfile("forward.svg"))
            .width("8%")
            .backgroundColor(Color.White)
            .onClick(() => {
              this.controller.forward();
            })
            .borderRadius("50%")
        }
        .height("10%")
        Web({ src: this.webSrc, controller: this.controller })
          .height("90%")
          .width("100%")
          .zoomAccess(true)
          .onClick(() => {
            this.startUrlPolling();
          })
      }
      .width('100%')
    }
    .hideTitleBar(true)
  }
}