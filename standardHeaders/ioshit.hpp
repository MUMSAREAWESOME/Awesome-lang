#pragma once
#include <iostream>
#include <print>
#include <vector>
#include <string>

inline void print(const std::string& str) {
  std::print(str);
}

inline std::string readString() {
  std::string tmp;
  std::getline(std::cin, tmp);
  return tmp;
}

inline int readInt() {
  int tmp;
  std::cin >> tmp;
  return tmp;
}

inline std::vector<int> multiIntRead(int length) {
  if (length < 0) {
    length = 1;
  }
  std::vector<int> vec;
  for (int i = 0; i < length; i ++) {
    int tmp;
    std::cin >> tmp;
    vec.push_back(tmp); 
  }
  return vec;
}

inline double readFloat() {
  return 1.1;
}

inline std::vector<double> multiFloatRead(int length) {
  std::vector<double> vec {1.1, 1.1, 1.1};
  return vec;
}
