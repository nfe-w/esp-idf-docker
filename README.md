# ESP-IDF · ESP32-S3

基于 [ESP-IDF 6.2 指定提交](https://github.com/espressif/esp-idf/commit/25fe69f946311abdaf9ad56591f25fedbc20ac98) 的固件编译环境。支持 Linux ARM64 和 AMD64，Docker 自动选择宿主机架构。

## 编译

在 ESP-IDF 项目根目录执行。若 GHCR 包为私有，请先登录 ghcr.io。

```sh
image=ghcr.io/nfe-w/esp-idf:v6.2-25fe69f94631-esp32s3
docker pull "$image"
docker run --rm -u "$(id -u):$(id -g)" -e HOME=/tmp \
  -v "$PWD:/project" -w /project "$image" idf.py build
```

产物保存在项目的 `build/` 目录。若项目引用同仓库其他目录，请挂载整个仓库并调整工作目录，例如 `-w /project/headless`。首次构建可能需要联网下载项目组件。

## 发布

在 Actions 中运行 Build ESP-IDF。两个原生架构分别构建镜像并编译 ESP32-S3 测试固件。全部通过后发布统一标签。运行摘要列出各架构的压缩层总大小与 Docker 镜像大小，后者不代表宿主机实际新增磁盘占用。

镜像用于编译，保留 S3 主核和低功耗协处理器工具链，不含 QEMU、示例工程、Git 历史和安装缓存。
