#!/bin/bash

# Script de inicialização para containers Open MPI

# Configurar /etc/hosts para resolução de nomes
cat > /etc/hosts << EOF
127.0.0.1       localhost
::1             localhost ip6-localhost ip6-loopback
fe00::0         ip6-localnet
ff00::0         ip6-mcastprefix
ff02::1         ip6-allnodes
ff02::2         ip6-allrouters

# Cluster Open MPI
172.20.0.10     master
172.20.0.11     slave1
172.20.0.12     slave2
172.20.0.13     slave3
172.20.0.14     slave4
EOF

# Configurar SSH para aceitar conexões
sed -i 's/#StrictHostKeyChecking ask/StrictHostKeyChecking no/' /etc/ssh/ssh_config
sed -i 's/#UserKnownHostsFile \/dev\/null/UserKnownHostsFile \/dev\/null/' /etc/ssh/ssh_config

# Iniciar SSH daemon
service ssh start

# Configurar SSH para todos os nós
# Aguardar outros containers iniciarem
sleep 15

# Configurar known_hosts para todos os nós
echo "Configurando SSH para $HOSTNAME..."
for node in master slave1 slave2 slave3 slave4; do
    if [ "$node" != "$HOSTNAME" ]; then
        ssh-keyscan -H "$node" >> /root/.ssh/known_hosts 2>/dev/null || true
    fi
done

# Se for o master, configurar chaves SSH em todos os nós
if [ "$HOSTNAME" = "master" ]; then
    echo "Configurando master node e distribuindo chaves SSH..."
    
    # Obter chave pública do master
    MASTER_PUBKEY=$(cat /root/.ssh/id_rsa.pub)
    
    # Aguardar mais um pouco para garantir que todos os slaves estão prontos
    sleep 10
    
    # Copiar chave pública do master para authorized_keys de todos os nós (incluindo o próprio master)
    # Usar sshpass ou senha para primeira conexão
    for node in master slave1 slave2 slave3 slave4; do
        echo "Configurando $node..."
        # Tentar copiar chave usando senha
        sshpass -p 'openmpi123' ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 root@$node "echo '$MASTER_PUBKEY' >> /root/.ssh/authorized_keys && chmod 600 /root/.ssh/authorized_keys" 2>/dev/null || \
        ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 -o PreferredAuthentications=password root@$node "echo '$MASTER_PUBKEY' >> /root/.ssh/authorized_keys && chmod 600 /root/.ssh/authorized_keys" 2>/dev/null || \
        echo "Não foi possível configurar $node ainda, tentando novamente..."
    done
    
    # Aguardar um pouco mais
    sleep 5
    
    # Criar arquivo de hosts MPI
    cat > /opt/openmpi/mpi_hosts << EOF
master slots=1
slave1 slots=1
slave2 slots=1
slave3 slots=1
slave4 slots=1
EOF
    
    echo "Master configurado com sucesso!"
fi

# Manter container rodando
echo "Container iniciado com sucesso!"
tail -f /dev/null
