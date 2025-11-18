# Dockerfile para Cluster Open MPI
FROM ubuntu:22.04

# Evitar prompts interativos durante instalação
ENV DEBIAN_FRONTEND=noninteractive

# Atualizar sistema e instalar dependências
RUN apt-get update && apt-get install -y \
    openssh-server \
    openmpi-bin \
    openmpi-common \
    libopenmpi-dev \
    build-essential \
    gcc \
    g++ \
    make \
    cmake \
    htop \
    nano \
    vim \
    curl \
    wget \
    python3 \
    python3-pip \
    iputils-ping \
    net-tools \
    sshpass \
    && rm -rf /var/lib/apt/lists/*

# Configurar SSH
RUN mkdir /var/run/sshd
RUN echo 'root:openmpi123' | chpasswd
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config
RUN sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

# Criar usuário openmpi
RUN useradd -m -s /bin/bash openmpi
RUN echo 'openmpi:openmpi123' | chpasswd
RUN usermod -aG sudo openmpi

# Configurar chaves SSH para autenticação sem senha
# Criar diretório SSH do root
RUN mkdir -p /root/.ssh
RUN chmod 700 /root/.ssh

# Gerar chave SSH compartilhada para root (será copiada entre nós)
RUN ssh-keygen -t rsa -b 4096 -f /root/.ssh/id_rsa -N ""
RUN cat /root/.ssh/id_rsa.pub >> /root/.ssh/authorized_keys
RUN chmod 600 /root/.ssh/authorized_keys
RUN chmod 600 /root/.ssh/id_rsa

# Configurar chaves SSH para usuário openmpi
RUN mkdir -p /home/openmpi/.ssh
RUN chown openmpi:openmpi /home/openmpi/.ssh
RUN chmod 700 /home/openmpi/.ssh

# Gerar chave SSH para o usuário openmpi
USER openmpi
RUN ssh-keygen -t rsa -b 4096 -f /home/openmpi/.ssh/id_rsa -N ""
RUN cat /home/openmpi/.ssh/id_rsa.pub >> /home/openmpi/.ssh/authorized_keys
RUN chmod 600 /home/openmpi/.ssh/authorized_keys

# Voltar para root
USER root

# Configurar OpenMPI
RUN echo "openmpi ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Criar diretório de trabalho
RUN mkdir -p /opt/openmpi
RUN chown openmpi:openmpi /opt/openmpi

# Configurar variáveis de ambiente MPI
ENV OMPI_ALLOW_RUN_AS_ROOT=1
ENV OMPI_ALLOW_RUN_AS_ROOT_CONFIRM=1

# Expor porta SSH
EXPOSE 22

# Script de inicialização
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Definir usuário padrão
WORKDIR /opt/openmpi

ENTRYPOINT ["/entrypoint.sh"]
CMD ["tail", "-f", "/dev/null"]
