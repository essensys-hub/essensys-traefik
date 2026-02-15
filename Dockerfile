FROM essensyshub/essensys-base:raspberry.2026.02

ARG TRAEFIK_VERSION=v2.11.3

# Detecter l'architecture et telecharger Traefik
RUN ARCH=$(case "$(uname -m)" in \
        aarch64|arm64) echo "arm64" ;; \
        x86_64|amd64) echo "amd64" ;; \
        armv7l) echo "armv7" ;; \
        *) echo "amd64" ;; \
    esac) && \
    wget -q "https://github.com/traefik/traefik/releases/download/${TRAEFIK_VERSION}/traefik_${TRAEFIK_VERSION}_linux_${ARCH}.tar.gz" \
        -O /tmp/traefik.tar.gz && \
    tar -xzf /tmp/traefik.tar.gz -C /usr/local/bin/ traefik && \
    chmod +x /usr/local/bin/traefik && \
    rm /tmp/traefik.tar.gz

# Configs par defaut
COPY traefik.yml /etc/traefik/traefik.yml
COPY dynamic/ /etc/traefik/dynamic/

RUN mkdir -p /var/log/traefik /var/lib/traefik && \
    touch /etc/traefik/acme.json && chmod 600 /etc/traefik/acme.json && \
    touch /etc/traefik/users.htpasswd && chmod 600 /etc/traefik/users.htpasswd

EXPOSE 443 8080 8081

VOLUME ["/etc/traefik", "/var/log/traefik"]

ENTRYPOINT ["traefik"]
CMD ["--configFile=/etc/traefik/traefik.yml"]
