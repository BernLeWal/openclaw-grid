# Dockerfile
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# Allow overriding the user and password at build/run time
ARG OPENCLAW_USERNAME=openclaw
ARG OPENCLAW_PASSWORD=changeme
ENV OPENCLAW_USERNAME=${OPENCLAW_USERNAME}
ENV OPENCLAW_PASSWORD=${OPENCLAW_PASSWORD}

# Install required packages
RUN apt-get update && \
apt-get install -y ca-certificates curl gnupg && \
apt-get install -y systemd systemd-sysv dbus openssh-server sudo && \
apt-get install -y git wget procps lsb-release jq lynx iputils-ping iproute2 && \
apt-get install -y build-essential 

# Install NodeJS
RUN mkdir -p /etc/apt/keyrings
RUN curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg
RUN echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_22.x nodistro main" | tee /etc/apt/sources.list.d/nodesource.list
RUN apt-get update && \
apt-get install -y nodejs
RUN node --version 
RUN npm --version

# Create a non-root user for openClaw and set up SSH access, Homebrew
#RUN mkdir /var/run/sshd
RUN useradd -m -d /home/$OPENCLAW_USERNAME -s /bin/bash "$OPENCLAW_USERNAME" && \
    echo "$OPENCLAW_USERNAME ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers && \
    mkdir -p /home/$OPENCLAW_USERNAME/.ssh && \
    chmod 700 /home/$OPENCLAW_USERNAME/.ssh && \
    # ensure ownership of the home directory and its contents
    chown -R $OPENCLAW_USERNAME:$OPENCLAW_USERNAME /home/$OPENCLAW_USERNAME && \
    # set the user's password from build arg / env var
    echo "$OPENCLAW_USERNAME:$OPENCLAW_PASSWORD" | chpasswd


# Add public key (will be mounted via volume or during build)
COPY secrets/ssh_keys/authorized_keys /home/$OPENCLAW_USERNAME/.ssh/authorized_keys
RUN chmod 600 /home/$OPENCLAW_USERNAME/.ssh/authorized_keys && \
    chown $OPENCLAW_USERNAME:$OPENCLAW_USERNAME /home/$OPENCLAW_USERNAME/.ssh/authorized_keys && \
    # ensure the home directory is owned by the user (fix cases where it's root-owned)
    chown -R $OPENCLAW_USERNAME:$OPENCLAW_USERNAME /home/$OPENCLAW_USERNAME

# Configure SSH to allow key auth and avoid pam issues
RUN sed -i 's/#\?PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config && \
    sed -i 's/#\?PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config && \
    sed -i 's/#\?PubkeyAuthentication.*/PubkeyAuthentication yes/' /etc/ssh/sshd_config && \
    sed -i 's/#\?Port.*/Port 22/' /etc/ssh/sshd_config && \
    sed -i 's@session\s*required\s*pam_loginuid.so@session optional pam_loginuid.so@g' /etc/pam.d/sshd && \
    mkdir -p /var/run/sshd

RUN systemctl enable ssh

RUN echo "-s" > .curlrc

# Install Google Chrome
ENV CHROME_DEB_URL=https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
RUN wget -O /tmp/chrome.deb "$CHROME_DEB_URL" \
 && apt-get update \
 && apt-get install -y /tmp/chrome.deb \
 && rm -f /tmp/chrome.deb
RUN ln -s /usr/bin/google-chrome /usr/bin/chromium-browser

EXPOSE 22

USER ${OPENCLAW_USERNAME}

# Install brew
RUN /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
RUN echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"' >> ~/.bashrc
RUN eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
RUN ls -al /home/linuxbrew/
RUN ls -al /home/linuxbrew/.linuxbrew/
RUN ls -al /home/linuxbrew/.linuxbrew/bin/

USER root

STOPSIGNAL SIGRTMIN+3
CMD ["/sbin/init"]