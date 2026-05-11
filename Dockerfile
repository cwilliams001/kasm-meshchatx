FROM kasmweb/ubuntu-noble-desktop:1.18.0
USER root

ENV HOME=/home/kasm-default-profile
ENV STARTUPDIR=/dockerstartup
ENV INST_SCRIPTS=$STARTUPDIR/install
WORKDIR $HOME

ARG MESHCHATX_VERSION
ENV MESHCHATX_VERSION=${MESHCHATX_VERSION}

######### Customize Container Here ###########
# System dependencies. Noble ships Python 3.12, which satisfies MeshChatX's >=3.11 requirement.
RUN apt-get update && apt-get install -y --no-install-recommends \
        python3 \
        python3-pip \
        python3-venv \
        ca-certificates \
        curl \
    && rm -rf /var/lib/apt/lists/*

# Install MeshChatX from the official pre-built wheel published with each GitHub release.
# Using an isolated venv keeps it off the system Python (PEP 668).
RUN python3 -m venv /opt/meshchatx \
    && /opt/meshchatx/bin/pip install --no-cache-dir --upgrade pip \
    && WHEEL="reticulum_meshchatx-${MESHCHATX_VERSION}-py3-none-any.whl" \
    && curl -fSL -o "/tmp/${WHEEL}" \
        "https://github.com/Quad4-Software/MeshChatX/releases/download/v${MESHCHATX_VERSION}/${WHEEL}" \
    && /opt/meshchatx/bin/pip install --no-cache-dir "/tmp/${WHEEL}" \
    && rm "/tmp/${WHEEL}" \
    && ln -s /opt/meshchatx/bin/meshchatx /usr/local/bin/meshchatx

# Persistent data lives under the user's home so KASM's persistent profile mount picks it up.
RUN mkdir -p $HOME/.reticulum $HOME/meshchatx-storage \
    && chown -R 1000:1000 $HOME/.reticulum $HOME/meshchatx-storage

# Custom Reticulum config (TCP interfaces to public testnet nodes by default).
COPY config $HOME/.reticulum/config
RUN chown 1000:1000 $HOME/.reticulum/config

# Startup script: launch MeshChatX in headless mode over HTTP on localhost, then open in Chrome.
# --no-https avoids the self-signed cert warning when Chrome auto-loads the page.
RUN printf '%s\n' \
    '#!/bin/bash' \
    'set -e' \
    'mkdir -p "$HOME/.reticulum" "$HOME/meshchatx-storage"' \
    'meshchatx \' \
    '    --headless \' \
    '    --no-https \' \
    '    --host 127.0.0.1 \' \
    '    --port 8000 \' \
    '    --storage-dir "$HOME/meshchatx-storage" \' \
    '    --reticulum-config-dir "$HOME/.reticulum" &' \
    'sleep 5' \
    'google-chrome --new-window http://localhost:8000' \
    > /usr/local/bin/start-meshchatx.sh \
    && chmod +x /usr/local/bin/start-meshchatx.sh

# Desktop launcher
RUN printf '%s\n' \
    '[Desktop Entry]' \
    'Version=1.0' \
    'Name=Reticulum MeshChatX' \
    'Comment=Reticulum MeshChatX Web Interface' \
    'Exec=/usr/local/bin/start-meshchatx.sh' \
    'Icon=utilities-terminal' \
    'Terminal=false' \
    'Type=Application' \
    'Categories=Network;' \
    > /usr/share/applications/meshchatx.desktop \
    && cp /usr/share/applications/meshchatx.desktop $HOME/Desktop/ \
    && chmod +x $HOME/Desktop/meshchatx.desktop \
    && chown 1000:1000 $HOME/Desktop/meshchatx.desktop

# KASM custom startup hook
RUN echo "/usr/bin/desktop_ready && /usr/local/bin/start-meshchatx.sh" > $STARTUPDIR/custom_startup.sh \
    && chmod +x $STARTUPDIR/custom_startup.sh

######### End Customizations ###########

RUN chown -R 1000:0 $HOME
RUN $STARTUPDIR/set_user_permission.sh $HOME

ENV HOME=/home/kasm-user
WORKDIR $HOME
RUN mkdir -p $HOME && chown -R 1000:0 $HOME

USER 1000
