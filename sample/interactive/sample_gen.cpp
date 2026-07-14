#include <bits/stdc++.h>

using namespace std;

int main() {
    int seed;
    cin >> seed;

    srand(seed);

    int n = rand() % 101;
    cout << n << "\n";

    for(int i = 0; i < n; i++) {
        int x = rand() % 1000000001;
        cout << x << " ";
    }
    cout << "\n";
}