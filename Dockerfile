FROM ghcr.io/opentofu/opentofu:1.13.13-minimal@sha256:41003c2900281b8316fb246244fa868dff12163af24fc0d5a095fc318b62e068 AS tofu

FROM docker.io/library/python:3.15.3-slim@sha256:0f67aa500f18586fe4e9bb124c4431661e28e5254fddab76027fc8b8fc751b8a

ENV HOME=/work
ARG USERID=10000
ENV USERID=$USERID
ARG USERNAME=nonroot
ENV USERNAME=$USERNAME
# renovate: datasource=pypi depName=ansible
ARG ANSIBLE_VERSION=15.1.0


# création utilisateur de run
RUN set -e && \
    install -d -o $USERID -g root -m 0750 $HOME && \
    adduser -u $USERID --no-create-home --disabled-password --home $HOME --comment 'non root user' $USERNAME


# installation outils supplémentaires
RUN set -e && \
    DEBIAN_FRONTEND=noninteractive apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install --yes \
          curl git jq yq rsync && \
    DEBIAN_FRONTEND=noninteractive apt-get clean --yes

# installation tofu
COPY --from=tofu /usr/local/bin/tofu /usr/local/bin/tofu

# installation ansible
RUN pip3 install --root-user-action ignore --no-build --no-cache \
          ansible==$ANSIBLE_VERSION requests python-openstackclient

USER $USERID
VOLUME $HOME
WORKDIR $HOME
