FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:1

# Solo lo estrictamente necesario
RUN apt-get update && apt-get install -y --no-install-recommends \
    xvfb \
    x11vnc \
    novnc \
    websockify \
    openbox \
    curl \
    gnupg2 \
    ca-certificates \
    fonts-liberation \
    libasound2t64 \
    libgbm1 \
    libgtk-3-0t64 \
    libnss3 \
    libxss1 \
    libxtst6 \
    dbus-x11 \
    supervisor \
    && rm -rf /var/lib/apt/lists/*

# Instalar Spotify
RUN curl -sS https://download.spotify.com/debian/pubkey_5384CE82BA52C83A.gpg \
    | gpg --dearmor > /etc/apt/trusted.gpg.d/spotify.gpg && \
    echo "deb [signed-by=/etc/apt/trusted.gpg.d/spotify.gpg] http://repository.spotify.com stable non-free" \
    > /etc/apt/sources.list.d/spotify.list && \
    apt-get update && \
    apt-get install -y --no-install-recommends spotify-client && \
    rm -rf /var/lib/apt/lists/*

# Usuario sin root
RUN useradd -m -s /bin/bash spotify

# Fondo oscuro al iniciar Openbox
RUN mkdir -p /home/spotify/.config/openbox && \
    printf '#!/bin/bash\nxsetroot -solid "#121212" &\n' \
    > /home/spotify/.config/openbox/autostart && \
    chmod +x /home/spotify/.config/openbox/autostart && \
    chown -R spotify:spotify /home/spotify

COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

RUN printf '#!/bin/bash\nrm -f /tmp/.X1-lock /tmp/.X11-unix/X1\nexec supervisord -c /etc/supervisor/conf.d/supervisord.conf\n' \
    > /start.sh && chmod +x /start.sh

EXPOSE 6080

CMD ["/start.sh"]
