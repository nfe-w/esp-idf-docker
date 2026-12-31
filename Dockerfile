FROM ubuntu:24.04 AS base
ENV IDF_PATH=/opt/esp/idf IDF_TOOLS_PATH=/opt/esp \
    IDF_TARGET=esp32s3 IDF_PYTHON_CHECK_CONSTRAINTS=no \
    PYTHONDONTWRITEBYTECODE=1 LANG=C.UTF-8
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates git python3 cmake ninja-build make libusb-1.0-0 \
    && apt-get clean && find /var/lib/apt/lists -type f -delete

FROM base AS builder
ARG IDF_COMMIT=25fe69f946311abdaf9ad56591f25fedbc20ac98
RUN apt-get update && apt-get install -y --no-install-recommends python3-venv xz-utils
WORKDIR /opt/esp/idf
RUN git init -q && git remote add origin https://github.com/espressif/esp-idf.git \
    && git fetch --depth=1 origin "$IDF_COMMIT" && git checkout --detach FETCH_HEAD \
    && test "$(git rev-parse HEAD)" = "$IDF_COMMIT" \
    && git submodule update --init --recursive --depth 1 --jobs 4 \
    && printf 'v6.2-dev-%.12s\n' "$IDF_COMMIT" > version.txt

# 只安装编译器和构建依赖，跳过模拟器、调试器和语言服务器
RUN python3 tools/idf_tools.py --non-interactive install \
      xtensa-esp-elf riscv32-esp-elf esp32ulp-elf esp-idf-configdep \
    && python3 tools/idf_tools.py --non-interactive install-python-env
SHELL ["/bin/bash", "-eo", "pipefail", "-c"]
RUN mkdir /out && cd /opt/esp && tar \
    --exclude=.git --exclude=.github --exclude=examples --exclude=docs \
    --exclude=__pycache__ --exclude='*.pyc' --exclude='idf/tools/test_apps' \
    -cf - idf tools python_env | tar -xf - -C /out \
    && cd /out && ln -s python_env/*_env venv \
    && mkdir bin && for dir in tools/*/*/*/bin tools/*/*/bin; do \
      if [[ -d "$dir" ]]; then ln -s /opt/esp/"$dir"/* bin/; fi; done

FROM base
LABEL org.opencontainers.image.source="https://github.com/nfe-w/esp-idf-docker"
COPY --from=builder /out/ /opt/esp/
ENV ESP_IDF_VERSION=6.2.0 IDF_PYTHON_ENV_PATH=/opt/esp/venv \
    PATH="/opt/esp/venv/bin:/opt/esp/bin:/opt/esp/idf/tools:${PATH}"
WORKDIR /project
CMD ["idf.py", "--version"]
