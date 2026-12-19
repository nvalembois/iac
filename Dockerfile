FROM ghcr.io/opentofu/opentofu:1.13.12-minimal@sha256:7f465733709967a3b2cfb424edffcaf65ce6f9500428e389d4c074501973680e AS tofu

FROM docker.io/library/python:3.15.3-slim@sha256:614f36057c9e5cc2d5e0f537d9e6986170e27bc010d05aefe969ab3e11da9f5f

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
