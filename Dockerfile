FROM docker.io/codercom/code-server:latest

# ビルド時に外部からリポジトリURLを受け取る変数
ARG REPO_URL=""
ARG BRANCH="main"
ARG USER ="user-name"
ARG EMAIL="dummy@dummy.dummy"

USER root

# どの環境でも共通して使う基本ツール・ネットワークツール
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    pkg-config \
    libssl-dev \
    cmake \
    git \
    curl \
    wget \
    unzip \
    jq \
    tree \
    htop \
    tmux \
    ripgrep \
    iputils-ping \
    dnsutils \
    net-tools \
    iproute2 \
    netcat-openbsd \
    traceroute \
    tcpdump \
    ca-certificates \
    sudo \
    && rm -rf /var/lib/apt/lists/*

# gitのユーザー名とメールアドレスの設定
RUN git config --global user.name  "$USER"
RUN git config --global user.email "$EMAIL"


# coderユーザーがパスワードなしでsudoを使えるように設定（setup.sh内でapt等を使うため）
RUN echo "coder ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

USER coder
ENV HOME=/home/coder
WORKDIR /home/coder/project

# 指定されたリポジトリをクローンし、setup.sh があれば実行する
RUN if [ -n "$REPO_URL" ]; then \
        git clone -b "$BRANCH" "$REPO_URL" . && \
        if [ -f "./setup.sh" ]; then \
            chmod +x ./setup.sh && ./setup.sh; \
        fi; \
    fi

# デフォルトの作業ディレクトリをプロジェクトに指定
CMD ["code-server", "--bind-addr", "0.0.0.0:8080", "/home/coder/project"]
