#!/bin/bash
# Carga real para que el panel de Grafana se mueva: trabajos en ejecución y en cola.
as() { docker exec -u "$1" -w "/home/$1/hyades-jobs" -e PI_INTERVALS=30000000000 -e MNIST_TRAIN=20000 -e MNIST_EPOCHS=5 hyades-hpc-login-1 bash -c "$2"; }
as bob   "sbatch ai/mnist.sbatch"
as bob   "sbatch ai/mnist.sbatch"
as alice "sbatch -N1 pi/pi_mpi.sbatch"
as bob   "sbatch ai/mnist.sbatch"     # este espera: tope de 4 CPUs por usuario en la QoS batch
as alice "sbatch ai/mnist.sbatch"
