#!/bin/bash
# Driver de la grabación de terminal: "teclea" cada comando con ritmo humano y lo ejecuta de verdad
# en el nodo de acceso como alice. La salida que se ve es la real del clúster.
COMPOSE=$HOME/hyades-hpc/docker-compose.yml
run() {
  docker exec -u alice -w /home/alice/hyades-jobs \
    -e PI_INTERVALS=6000000000 -e MNIST_TRAIN=6000 -e MNIST_EPOCHS=3 \
    hyades-hpc-login-1 bash -c "$1"
}
prompt() { printf '\033[1;32malice@login\033[0m:\033[1;34m~/hyades-jobs\033[0m$ '; }
type_cmd() {
  local s=$1 i
  for ((i = 0; i < ${#s}; i++)); do
    printf '%s' "${s:i:1}"
    sleep "0.0$((2 + RANDOM % 4))"
  done
  sleep 0.25
  printf '\n'
}

clear
prompt; sleep 1.2

type_cmd "sinfo";                         run "sinfo";                       sleep 1.0; prompt
type_cmd "sbatch ai/mnist.sbatch";        run "sbatch ai/mnist.sbatch";      sleep 0.25; prompt
type_cmd "sbatch -N2 pi/pi_mpi.sbatch";   run "sbatch -N2 pi/pi_mpi.sbatch"; sleep 0.9; prompt
type_cmd "squeue";                        run "squeue";                      sleep 1.2; prompt
type_cmd "tail -f mnist-*.out"
run "sed -u '/epoch 3\/3/q' < <(tail -n +1 -f mnist-*.out 2>/dev/null); pkill -u alice -x tail; true"
sleep 0.8; prompt
type_cmd "sshare -a -o account,user,fairshare"; run "sshare -a -o account,user,fairshare"; sleep 1.2; prompt
type_cmd "sacctmgr show qos format=name,priority,maxtrespu"; run "sacctmgr show qos format=name,priority,maxtrespu"; sleep 2.2; prompt
sleep 1.0
