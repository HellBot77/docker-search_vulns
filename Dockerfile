FROM alpine/git AS base

ARG TAG=latest
RUN git clone https://github.com/ra1nb0rn/search_vulns.git && \
    cd search_vulns && \
    ([[ "$TAG" = "latest" ]] || git checkout ${TAG}) && \
    rm -rf .git
RUN [[ "$TAG" = "latest" ]] && \
    TAG=$(wget -qO- https://api.github.com/repos/ra1nb0rn/search_vulns/tags | sed -n 's/.*"name": "\(.*\)".*/\1/p' | head -n 1); \
    cd search_vulns/src/search_vulns && \
    wget -P modules/exploit_db https://github.com/ra1nb0rn/search_vulns/releases/download/${TAG}/cveid_to_edbid.json && \
    wget -P modules/cpe_search/resources https://github.com/ra1nb0rn/search_vulns/releases/download/${TAG}/deprecated-cpes.json && \
    wget -P resources https://github.com/ra1nb0rn/search_vulns/releases/download/${TAG}/productdb.db3 && \
    wget -P resources https://github.com/ra1nb0rn/search_vulns/releases/download/${TAG}/vulndb.db3

FROM ghcr.io/benoitc/gunicorn

WORKDIR /search_vulns
COPY --from=base --chown=gunicorn:gunicorn /git/search_vulns .
RUN pip install --no-cache-dir -e ".[web]" --break-system-packages

EXPOSE 8000
CMD [ "search_vulns.web_server:app", "--workers", "4" ]
