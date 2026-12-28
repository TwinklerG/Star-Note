import http from '@ohos.net.http';
import { BusinessError } from '@kit.BasicServicesKit';
import { image } from '@kit.ImageKit';

@Component
export default struct RandomPicture {
  @Consume("WebPageStack") aboutPageStack: NavPathStack;
  @State image: PixelMap | undefined = undefined;
  private active: boolean = false;

  aboutToAppear(): void {
    this.active = true;
    this.getPicture()
  }

  aboutToDisappear(): void {
    this.active = false;
    this.image?.release().catch((error: BusinessError) => {
      console.error(`pixel map release failed: ${error.message}`);
    });
  }

  build() {
    NavDestination() {
      Text($r("app.string.2D_tip"))
        .width("90%")
        .fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Center)
      Image(this.image)
        .onClick(() => {
          this.getPicture()
          console.log("change picture")
        })
    }
    .hideTitleBar(true)
  }

  async getPicture(): Promise<void> {
    const request: http.HttpRequest = http.createHttp();
    try {
      const data: http.HttpResponse = await request.request("https://api.lypce.com/pe.php");
      if (!this.active || data.responseCode !== http.ResponseCode.OK) {
        return;
      }
      const source: image.ImageSource = image.createImageSource(data.result as ArrayBuffer);
      try {
        const pixelMap: PixelMap = await source.createPixelMap();
        const unused: PixelMap | undefined = this.active ? this.image : pixelMap;
        try {
          if (this.active) {
            this.image = pixelMap;
          }
        } finally {
          await unused?.release();
        }
      } finally {
        await source.release();
      }
    } catch (error) {
      const err: BusinessError = error as BusinessError;
      console.error(`picture load failed. Code: ${err.code}, message: ${err.message}`);
    } finally {
      request.destroy();
    }
  }
}