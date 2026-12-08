FROM ghcr.io/opentofu/opentofu:1.13.11-minimal@sha256:fce931922d07c5073dd1a3c533179d24958e699ef1a4cf33d190e61f779c68cf AS tofu

FROM docker.io/library/python:3.15.2-slim@sha256:08a4c22c92b79ec821a7ad49768480039ee5b7accac3955228e75366e30abc8e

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
