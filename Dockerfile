FROM ghcr.io/pixlcore/xyops@sha256:b4fae4b6dd261befc7c76d5eef7f94893bc7a6a2ebf85e9286b83a87ab5b0145

# Copia i file JS tradotti in italiano e l'HTML del menu
COPY htdocs/js/ /opt/xyops/htdocs/js/
COPY index.html /opt/xyops/htdocs/index.html

# Copia i file di documentazione tradotti in italiano
COPY docs/ /opt/xyops/docs/

# Sovrascrive ui.json con i titoli della sidebar tradotti
COPY ui.json /opt/xyops/internal/ui.json

# Sovrascrive i template email con quelli tradotti in italiano
COPY emails/ /opt/xyops/conf/emails/

# Patch sidebar: traduce i nomi dei menu di ricerca in italiano
COPY patch-sidebar.py /tmp/patch-sidebar.py
RUN python3 /tmp/patch-sidebar.py /opt/xyops/internal/setup.json && \
    python3 /tmp/patch-sidebar.py /opt/xyops/conf/config.json && \
    rm /tmp/patch-sidebar.py

# Rigenera index.html.gz
RUN gzip -k -f /opt/xyops/htdocs/index.html

# Rigenera _combo.js con le stringhe italiane
# Usa index-dev.html come lista ordinata dei sorgenti (esclude /api/app/config)
RUN cd /opt/xyops && \
    echo "/* Copyright (c) PixlCore LLC. */" > htdocs/js/_combo.js && \
    grep -oP '(?<=src=")[^"]+(?=")' htdocs/index-dev.html | grep -v '^/api/' | while read src; do \
        file="htdocs${src}"; \
        [ -f "$file" ] && cat "$file" >> htdocs/js/_combo.js || echo "SKIP: $file" >&2; \
    done && \
    gzip -k -f htdocs/js/_combo.js
