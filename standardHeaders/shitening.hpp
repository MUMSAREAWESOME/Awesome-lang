#pragma once
#include <random>

inline int randomNumberRange(int a, int b){
  /*
       Gets a random number in the defined range (inclusive)
  */
  std::random_device rd; // obtain a random number from hardware
  std::mt19937 gen(rd()); // seed the generator
  std::uniform_int_distribution<> distr(a, b); // define the range
  return distr(gen);
}
