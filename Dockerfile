FROM gitea/gitea:1.14.5-rootless

USER root
COPY boot.sh /usr/local/bin/boot.sh
RUN chmod +x /usr/local/bin/boot.sh
USER git

