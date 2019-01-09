#include "metcomp.cuh"

int main(int argc, char const *argv[]) {
  CUDA_queryDevices("CUDAdevices.dat");
  return 0;
}
