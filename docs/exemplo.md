$ cd "/home/diogo/Área de trabalho/GRID" && sleep 30 && sudo docker ps
CONTAINER ID   IMAGE         COMMAND                  CREATED          STATUS          PORTS     NAMES
6799e27ac6d2   grid-master   "/entrypoint.sh /usr…"   35 seconds ago   Up 34 seconds   22/tcp    beowulf-master
d2ea4e54a1f2   grid-slave4   "/entrypoint.sh /usr…"   35 seconds ago   Up 34 seconds   22/tcp    beowulf-slave4
d8fee8738b3f   grid-slave2   "/entrypoint.sh /usr…"   35 seconds ago   Up 34 seconds   22/tcp    beowulf-slave2
325fab665421   grid-slave3   "/entrypoint.sh /usr…"   35 seconds ago   Up 35 seconds   22/tcp    beowulf-slave3
ec65b6cd010a   grid-slave1   "/entrypoint.sh /usr…"   35 seconds ago   Up 34 seconds   22/tcp    beowulf-slave1
$ sudo docker exec beowulf-master ping -c 2 slave1
OCI runtime exec failed: exec failed: unable to start container process: exec: "ping": executable file not found in $PATH: unknown
$ sudo docker exec beowulf-master ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no slave1 "echo 'SSH OK'"
Permission denied, please try again.
Permission denied, please try again.
root@slave1: Permission denied (publickey,password).
$ sudo docker logs beowulf-master
 * Starting OpenBSD Secure Shell server sshd
   ...done.
Configurando master node...
Configurando slave1...
Configurando slave2...
Configurando slave3...
Configurando slave4...
Master configurado com sucesso!
Container iniciado com sucesso!
$ sudo docker exec -u beowulf beowulf-master ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no slave1 "echo 'SSH OK'"
Warning: Permanently added 'slave1' (ED25519) to the list of known hosts.
SSH OK
$ sudo docker exec -u beowulf beowulf-master mpirun -np 5 --hostfile /opt/beowulf/mpi_hosts hostname
Host key verification failed.
--------------------------------------------------------------------------
ORTE was unable to reliably start one or more daemons.
This usually is caused by:

* not finding the required libraries and/or binaries on
  one or more nodes. Please check your PATH and LD_LIBRARY_PATH
  settings, or configure OMPI with --enable-orterun-prefix-by-default

* lack of authority to execute on one or more specified nodes.
  Please verify your allocation and authorities.

* the inability to write startup files into /tmp (--tmpdir/orte_tmpdir_base).
  Please check with your sys admin to determine the correct location to use.

*  compilation of the orted with dynamic libraries when static are required
  (e.g., on Cray). Please check your configure cmd line and consider using
  one of the contrib/platform definitions for your system type.

* an inability to create a connection back to mpirun due to a
  lack of common network interfaces and/or no route found between
  them. Please check network connectivity (including firewalls
  and network routing requirements).
--------------------------------------------------------------------------
--------------------------------------------------------------------------
ORTE does not know how to route a message to the specified daemon
located on the indicated node:

  my node:   master
  target node:  slave1

This is usually an internal programming error that should be
reported to the developers. In the meantime, a workaround may
be to set the MCA param routed=direct on the command line or
in your environment. We apologize for the problem.
--------------------------------------------------------------------------
[master:00046] 2 more processes have sent help message help-errmgr-base.txt / no-path
[master:00046] Set MCA parameter "orte_base_help_aggregate" to 0 to see all help / error messages
$ sudo docker exec beowulf-master bash -c "echo 'Host *' >> /home/beowulf/.ssh/config && echo '    StrictHostKeyChecking no' >> /home/beowulf/.ssh/config && echo '    UserKnownHostsFile /dev/null' >> /home/beowulf/.ssh/config"
$ sudo docker exec -u beowulf beowulf-master mpirun -np 5 --hostfile /opt/beowulf/mpi_hosts hostname
Warning: Permanently added 'slave1' (ED25519) to the list of known hosts.
Warning: Permanently added 'slave2' (ED25519) to the list of known hosts.
Warning: Permanently added 'slave4' (ED25519) to the list of known hosts.
Warning: Permanently added 'slave3' (ED25519) to the list of known hosts.
master
slave3
slave1
slave2
slave4
$ sudo docker exec -u beowulf beowulf-master bash -c "cd /opt/beowulf/benchmarks && gcc -fopenmp -O3 -o benchmark_standalone benchmark_standalone.c -lm"
$ sudo docker exec -u beowulf beowulf-master bash -c "cd /opt/beowulf/benchmarks && mpicc -O3 -o benchmark_mpi benchmark_mpi.c -lm"
$ sudo docker exec -u beowulf beowulf-master bash -c "cd /opt/beowulf/benchmarks && ./benchmark_standalone"
=== BENCHMARK STANDALONE - CLUSTER BEOWULF ===
Testando performance em container único

Threads disponíveis: 4
Tamanho da matriz: 1000x1000
Iterações: 100

Inicializando matrizes...

1. TESTE: Multiplicação de Matrizes
Tempo total: 787.76 segundos
Tempo por iteração: 7.8776 segundos
Operações por segundo: 253.88 MFLOPS

2. TESTE: Cálculo de Números Primos
Números primos até 100000: 9592
Tempo de execução: 0.0124 segundos

3. TESTE: Cálculo de Séries Matemáticas
Série (1/n²) com 1000000 termos: inf
Tempo de execução: 0.0033 segundos

4. TESTE: Operações de Ponto Flutuante
Resultado: 21081849486.69
Tempo de execução: 0.3354 segundos
MFLOPS: 29.81

=== BENCHMARK STANDALONE CONCLUÍDO ===
$ sudo docker exec -u beowulf beowulf-master bash -c "cd /opt/beowulf/benchmarks && mpirun -np 5 --hostfile /opt/beowulf/mpi_hosts ./benchmark_mpi"
Warning: Permanently added 'slave1' (ED25519) to the list of known hosts.
Warning: Permanently added 'slave3' (ED25519) to the list of known hosts.
Warning: Permanently added 'slave2' (ED25519) to the list of known hosts.
Warning: Permanently added 'slave4' (ED25519) to the list of known hosts.
=== BENCHMARK MPI - CLUSTER BEOWULF ===
Testando performance distribuída em 5 nós
Tamanho da matriz: 1000x1000
Iterações: 50

Inicializando matrizes...

1. TESTE: Multiplicação de Matrizes Distribuída
Tempo total: 74.50 segundos
Tempo por iteração: 1.4899 segundos
Operações por segundo: 1342.33 MFLOPS

2. TESTE: Cálculo Distribuído de Números Primos
Números primos até 100000: 9592
Tempo de execução: 0.0397 segundos

3. TESTE: Cálculo Distribuído de Séries Matemáticas
Série (1/n²) com 1000000 termos: inf
Tempo de execução: 0.0004 segundos

4. TESTE: Operações de Ponto Flutuante Distribuídas
Resultado: 21081849486.69
Tempo de execução: 0.1545 segundos
MFLOPS: 64.72

=== BENCHMARK MPI CONCLUÍDO ===
$ sudo docker stats --no-stream
CONTAINER ID   NAME             CPU %     MEM USAGE / LIMIT   MEM %     NET I/O         BLOCK I/O         PIDS
6799e27ac6d2   beowulf-master   0.00%     3.547MiB / 4GiB     0.09%     321MB / 337MB   69.6kB / 8.58MB   3
d2ea4e54a1f2   beowulf-slave4   0.00%     3.234MiB / 2GiB     0.16%     337MB / 321MB   4.1kB / 8.44MB    3
d8fee8738b3f   beowulf-slave2   0.00%     3.227MiB / 2GiB     0.16%     337MB / 337MB   8.19kB / 8.44MB   3
325fab665421   beowulf-slave3   0.00%     3.223MiB / 2GiB     0.16%     337MB / 337MB   0B / 8.44MB       3
ec65b6cd010a   beowulf-slave1   0.00%     3.27MiB / 2GiB      0.16%     337MB / 337MB   45.1kB / 8.45MB   3
$ chmod +x "/home/diogo/Área de trabalho/GRID/demo_cluster.sh"
$ cd "/home/diogo/Área de trabalho/GRID" && ./demo_cluster.sh
==========================================
    DEMONSTRAÇÃO - CLUSTER BEOWULF
==========================================

1. STATUS DOS CONTAINERS:
------------------------
NAMES            STATUS          PORTS
beowulf-master   Up 23 minutes   22/tcp
beowulf-slave4   Up 23 minutes   22/tcp
beowulf-slave2   Up 23 minutes   22/tcp
beowulf-slave3   Up 23 minutes   22/tcp
beowulf-slave1   Up 23 minutes   22/tcp

2. USO DE RECURSOS:
------------------
NAME             CPU %     MEM USAGE / LIMIT   MEM %
beowulf-master   0.00%     3.547MiB / 4GiB     0.09%
beowulf-slave4   0.00%     3.234MiB / 2GiB     0.16%
beowulf-slave2   0.00%     3.227MiB / 2GiB     0.16%
beowulf-slave3   0.00%     3.223MiB / 2GiB     0.16%
beowulf-slave1   0.00%     3.27MiB / 2GiB      0.16%

3. TESTE DE CONECTIVIDADE SSH:
------------------------------
Testando SSH do master para slaves...
Master -> Slave1: ✓ Conectado
Master -> Slave2: ✓ Conectado
Master -> Slave3: ✓ Conectado
Master -> Slave4: ✓ Conectado

4. TESTE DE MPI:
----------------
Executando comando MPI em 5 nós...
Warning: Permanently added 'slave3' (ED25519) to the list of known hosts.
Warning: Permanently added 'slave4' (ED25519) to the list of known hosts.
Warning: Permanently added 'slave1' (ED25519) to the list of known hosts.
Warning: Permanently added 'slave2' (ED25519) to the list of known hosts.
master
slave4
slave2
slave1
slave3

5. BENCHMARK RÁPIDO:
-------------------
Executando benchmark de multiplicação de matrizes...
Benchmark Standalone (1 processo):
Benchmark MPI (5 processos):
Warning: Permanently added 'slave4' (ED25519) to the list of known hosts.
Warning: Permanently added 'slave2' (ED25519) to the list of known hosts.
Warning: Permanently added 'slave1' (ED25519) to the list of known hosts.
Warning: Permanently added 'slave3' (ED25519) to the list of known hosts.
--------------------------------------------------------------------------
WARNING: Open MPI failed to TCP connect to a peer MPI process.  This
should not happen.

Your Open MPI job may now hang or fail.

  Local host: slave2
  PID:        109
  Message:    connect() to 172.20.0.10:1024 failed
  Error:      Operation now in progress (115)
--------------------------------------------------------------------------

6. INFORMAÇÕES DO SISTEMA:
-------------------------
Host: diogo-Inspiron-13-7378
CPU: 
RAM: 
Docker: Docker version 27.5.1, build 27.5.1-0ubuntu3~24.04.2

7. COMANDOS ÚTEIS:
------------------
Ver logs: sudo docker logs beowulf-master
Entrar no master: sudo docker exec -it beowulf-master bash
Parar cluster: sudo /usr/local/bin/docker-compose down
Reiniciar cluster: sudo /usr/local/bin/docker-compose up -d

==========================================
    CLUSTER BEOWULF FUNCIONANDO!
==========================================
$ 