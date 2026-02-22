FROM ubuntu:24.04

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    fzf \
    git \
    locales \
    ripgrep \
    unzip \
    && rm -rf /var/lib/apt/lists/* \
    && sed -i '/en_US.UTF-8/s/^# //g' /etc/locale.gen \
    && locale-gen

RUN curl -fsSL https://github.com/01mf02/jaq/releases/latest/download/jaq-x86_64-unknown-linux-gnu -o /usr/local/bin/jaq && \
    chmod +x /usr/local/bin/jaq && \
    ln -s /usr/local/bin/jaq /usr/local/bin/jq

ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

RUN useradd -m -s /bin/bash opencode

COPY .build/opencode-binary /usr/local/bin/opencode
RUN chmod 755 /usr/local/bin/opencode

RUN mkdir -p /home/opencode/.config/opencode && \
    mkdir -p /home/opencode/.local/share/opencode && \
    chown -R opencode:opencode /home/opencode

COPY entrypoint.sh /entrypoint.sh
RUN chmod 755 /entrypoint.sh

WORKDIR /home/opencode
USER opencode

ENTRYPOINT ["/entrypoint.sh"]
CMD ["opencode"]
