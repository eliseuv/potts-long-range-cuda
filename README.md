# Potts Long Range CUDA

## Description

This project implements a simulation of the **2D Potts Model with Long Range Interactions**. It is designed to run on systems with CUDA-capable GPUs, leveraging CUDA for specific calculations (like energy and magnetization measurements) while the core Metropolis Monte Carlo evolution is currently implemented on the CPU.

## Physical System

The Potts Model is a generalization of the Ising model to more than two spin components.

- **Hamiltonian**:
  $$
  H = -J \sum_{i,j} \frac{\delta(s_i, s_j)}{|i - j|^{2+\sigma}}
  $$
  Where:
  - $s_i \in \{0, 1, \dots, q-1\}$ represents the spin state at site $i$.
  - $\delta(s_i, s_j)$ is the Kronecker delta (1 if spins are equal, 0 otherwise).
  - $J$ is the coupling constant.
  - $\sigma$ (`sig`) controls the range of the interaction.

## Directory Structure

- **`sys/PottsLongRange`**: Contains the source code for the Potts Model system, including:
  - `src/PottsLR2D.cu`: CUDA/C++ implementation of the model logic and kernels.
  - `inc/PottsLR2D.cuh`: Header file defining the `PottsLR2D` class.
- **`sim/MetMCEvo`**: Contains the main simulation program.
  - `src/MetMCEvo.cpp`: Entry point for the Metropolis Monte Carlo Evolution simulation.
- **`shared`**: Shared utility code (random number generation, timers, etc.).
- **`Makefile`**: script to compile the project.

## Prerequisites

- **CUDA Toolkit**: Required for compiling the `.cu` files (verified with CUDA 10.0, compatible with newer versions).
- **C++ Compiler**: `g++` with C++11 support.

## Compile and Run

The project uses a `Makefile` for building the system and simulation.

### 1. Compile

To compile the project, simply run:

```bash
make
```

This will build the object files and create the executable in `sim/MetMCEvo/bin/MetMCEvo_cuda`.

### 2. Run

To run the simulation (using `nvprof` by default):

```bash
make cuda_run
```

Or run the executable directly:

```bash
./sim/MetMCEvo/bin/MetMCEvo_cuda
```

## Configuration

To modify the simulation parameters, you currently need to edit `sim/MetMCEvo/src/MetMCEvo.cpp` and recompile.

Key parameters in `MetMCEvo.cpp`:

- `L`: Linear size of the 2D lattice.
- `q`: Number of Potts states.
- `T`: Temperature.
- `J`: Interaction strength.
- `sig`: Sigma parameter for long-range interaction.
- `MCsteps`: Number of Monte Carlo steps to perform.
