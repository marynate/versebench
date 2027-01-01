#include <array>
#include <chrono>
#include <cstdlib>
#include <iostream>
#include <memory>
#include <queue>
#include <string>
#include <unordered_map>
#include <vector>
using I = long long;
I f(I i)
{
    return 3 * i + 1;
}
struct Record
{
    I a, b, c, d;
};
struct Entity
{
    double x, y, vx, vy;
};
int search(int w, int h, const std::vector<char> &blocked, int start, int goal)
{
    using E = std::array<int, 4>;
    std::priority_queue<E, std::vector<E>, std::greater<E>> heap;
    auto heuristic = [&](int i) { return std::abs(i % w - goal % w) + std::abs(i / w - goal / w); };
    std::vector<int> g(w * h, -1);
    g[start] = 0;
    heap.push({heuristic(start), heuristic(start), start, 0});
    while (!heap.empty())
    {
        auto e = heap.top();
        heap.pop();
        int i = e[2], c = e[3];
        if (g[i] != c)
            continue;
        if (i == goal)
            return c;
        int js[] = {i + 1, i + w, i - 1, i - w};
        bool ok[] = {i % w + 1 < w, i / w + 1 < h, i % w > 0, i / w > 0};
        for (int k = 0; k < 4; k++)
        {
            int j = js[k];
            if (ok[k] && !blocked[j] && (g[j] < 0 || c + 1 < g[j]))
            {
                g[j] = c + 1;
                int hn = heuristic(j);
                heap.push({c + 1 + hn, hn, j, c + 1});
            }
        }
    }
    return -1;
}
double run(int b, int n, int *distances = nullptr)
{
    I s = 0;
    if (b == 1)
    {
        for (int i = 0; i < n; i++)
            s += (i % 2 ? -i : i);
    }
    else if (b == 2)
    {
        for (int i = 0; i < n; i++)
            s += f(i);
    }
    else if (b == 3)
    {
        std::vector<I> a;
        for (int i = 0; i < n; i++)
            a.push_back(i);
        for (auto &v : a)
            v = 3 * v + 1;
        for (auto v : a)
            s += v;
    }
    else if (b == 4)
    {
        std::unordered_map<I, I> m;
        for (int i = 0; i < n; i++)
            m[i] = f(i);
        for (int i = 0; i < n; i += 2)
            m[i] = i;
        for (int i = 1; i < n; i += 2)
            m.erase(i);
        for (auto &p : m)
            s += p.second;
        s += m.size();
    }
    else if (b == 5)
    {
        for (int base = 0; base < n; base += 1000)
        {
            std::vector<std::unique_ptr<Record>> a;
            for (I i = base; i < n && i < base + 1000; i++)
                a.push_back(std::make_unique<Record>(Record{i, i + 1, i + 2, i + 3}));
            for (auto &r : a)
                s += r->a + r->b + r->c + r->d;
        }
    }
    else if (b == 6)
    {
        std::vector<Entity> a;
        for (int i = 0; i < n; i++)
            a.push_back({i / 8.0, -i / 8.0, .25, -.125});
        for (int t = 0; t < 60; t++)
            for (auto &e : a)
            {
                e.x += e.vx;
                e.y += e.vy;
            }
        double v = 0;
        for (auto &e : a)
            v += e.x - e.y;
        return v;
    }
    else if (b == 7)
    {
        std::vector<char> blocked(128 * 128);
        for (int y = 0; y < 128; y++)
            for (int x = 0; x < 128; x++)
                blocked[y * 128 + x] = x % 8 == 4 && y % 16 != 0;
        for (int q = 0; q < 32; q++)
        {
            int d = search(128, 128, blocked, (7 * q % 128) * 128, ((11 * q + 17) % 128) * 128 + 127);
            if (distances)
                distances[q] = d;
            s += d;
        }
    }
    else if (b == 8)
    {
        std::vector<std::array<double, 3>> v;
        std::vector<std::array<int, 3>> t;
        for (int i = 0; i < n; i++)
            v.push_back({double(i % 256), double(i / 256 % 256), double(i % 17)});
        for (int i = 1; i < n - 1; i++)
            t.push_back({0, i, i + 1});
        for (auto &p : v)
        {
            p[0] = 2 * p[0] + 1;
            p[1] = p[1] / 2 - 2;
            p[2] += 3;
        }
        for (auto &tri : t)
            for (int i : tri)
                s += static_cast<I>(v[i][0] + 2 * v[i][1] + v[i][2]);
    }
    return s;
}

#include <charconv>
#include <cstring>
#include <iomanip>
int number(const char *s)
{
    int value = 0;
    auto end = s + std::strlen(s);
    auto result = std::from_chars(s, end, value);
    return result.ec == std::errc{} && result.ptr == end && value >= 0 && value <= 1000000 ? value : -1;
}
int main(int argc, char **argv)
{
    if (argc < 2)
        return 2;
    std::string id = argv[1];
    if (argc == 2 && id == "R01")
    {
        std::cout << 42 << '\n';
        return 0;
    }
    if (argc == 2 && id == "--version")
    {
        std::cout << "MSVC " << _MSC_FULL_VER << '\n';
        return 0;
    }
    if ((argc != 3 && argc != 5) || id.size() != 3 || id.substr(0, 2) != "B0" || id[2] < '1' ||
        id[2] > '8')
        return 2;
    int b = id[2] - '0';
    std::string arg = argv[2];
    if (b == 7 && argc == 3 && arg == "edges")
    {
        std::vector<char> grid(9);
        std::cout << search(3, 3, grid, 0, 0) << ' ';
        grid[1] = grid[4] = grid[7] = 1;
        std::cout << search(3, 3, grid, 0, 2) << ' ' << search(3, 3, std::vector<char>(9), 0, 8) << '\n';
        return 0;
    }
    if (b == 7 && argc == 3 && arg == "distances")
    {
        int ds[32];
        auto sum = run(7, 1, ds);
        for (auto d : ds)
            std::cout << d << ' ';
        std::cout << sum << '\n';
        return 0;
    }
    int n = b == 7 && arg == "checksum" ? 1 : number(argv[2]);
    if (n < 1 || (b == 7 && n != 1) || (b == 8 && n < 3))
        return 2;
    std::cout << std::setprecision(17);
    if (argc == 3)
    {
        std::cout << run(b, n) << '\n';
        return 0;
    }
    int warm = number(argv[3]), samples = number(argv[4]);
    if (warm < 0 || samples < 1)
        return 2;
    std::vector<std::pair<I, double>> rows(warm + samples);
    for (auto &row : rows)
    {
        auto a = std::chrono::steady_clock::now();
        auto v = run(b, n);
        auto end = std::chrono::steady_clock::now();
        row = {std::chrono::duration_cast<std::chrono::nanoseconds>(end - a).count(), v};
    }
    std::cout << '[';
    bool first = true;
    for (auto [ns, v] : rows)
    {
        std::cout << (first ? "" : ",") << '[' << ns << ',' << v << ']';
        first = false;
    }
    std::cout << "]\n";
}
