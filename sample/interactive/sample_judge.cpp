#include <bits/stdc++.h>

using namespace std;

int main() {
    int n;
    cin >> n;

    vector<int> v(n);
    for(int i = 0; i < n; i++) {
        cin >> v[i];
    }

    cout << n << endl;

    for(int i = 0; i < n; i++) {
        cout << v[i] << endl;
        int x;
        cin >> x;
        if(x != (v[i] % 2 == 0)) {
            cerr << "WA: at index " << i << " " << x << "\n";
            return 1;
        }
    }

    return 0;
}