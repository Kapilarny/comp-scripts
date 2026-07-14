#include <bits/stdc++.h>

using namespace std;

int main() {
    int seed;
    cin >> seed;

    srand(seed);

    int n = rand() % 101;
    cout << n << "\n";
}