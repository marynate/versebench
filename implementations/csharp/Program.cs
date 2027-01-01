using System.Diagnostics;
using System.Globalization;
class Program
{
    sealed record Record(long A, long B, long C, long D);
    struct Entity
    {
        public double X, Y, VX, VY;
    }
    static long F(long i) => 3 * i + 1;

    readonly record struct Entry(int F, int H, int Id, int G)
    {
        public bool Before(Entry other) => F != other.F   ? F < other.F
                                           : H != other.H ? H < other.H
                                                          : Id < other.Id;
    }
    sealed class BinaryHeap
    {
        readonly List<Entry> items = new();
        public void Push(Entry e)
        {
            int i = items.Count;
            items.Add(e);
            while (i > 0)
            {
                int parent = (i - 1) / 2;
                if (!e.Before(items[parent]))
                    break;
                items[i] = items[parent];
                i = parent;
            }
            items[i] = e;
        }
        public bool Pop(out Entry e)
        {
            if (items.Count == 0)
            {
                e = default;
                return false;
            }
            e = items[0];
            var last = items[^1];
            items.RemoveAt(items.Count - 1);
            if (items.Count == 0)
                return true;
            int i = 0;
            while (2 * i + 1 < items.Count)
            {
                int child = 2 * i + 1;
                if (child + 1 < items.Count && items[child + 1].Before(items[child]))
                    child++;
                if (!items[child].Before(last))
                    break;
                items[i] = items[child];
                i = child;
            }
            items[i] = last;
            return true;
        }
    }
    static int Search(int w, int h, bool[] blocked, int start, int goal)
    {
        int H(int i) => Math.Abs(i % w - goal % w) + Math.Abs(i / w - goal / w);
        var heap = new BinaryHeap();
        var g = new int[w * h];
        Array.Fill(g, -1);
        g[start] = 0;
        heap.Push(new Entry(H(start), H(start), start, 0));
        while (heap.Pop(out var e))
        {
            int i = e.Id, c = e.G;
            if (g[i] != c)
                continue;
            if (i == goal)
                return c;
            for (int k = 0; k < 4; k++)
            {
                int j = k == 0 ? i + 1 : k == 1 ? i + w : k == 2 ? i - 1 : i - w;
                bool ok = k == 0   ? i % w + 1 < w
                          : k == 1 ? i / w + 1 < h
                          : k == 2 ? i % w > 0
                                   : i / w > 0;
                if (ok && !blocked[j] && (g[j] < 0 || c + 1 < g[j]))
                {
                    g[j] = c + 1;
                    int hn = H(j);
                    heap.Push(new Entry(c + 1 + hn, hn, j, c + 1));
                }
            }
        }
        return -1;
    }
    static double Run(int b, int n, int[] distances = null)
    {
        long s = 0;
        switch (b)
        {
        case 1:
            for (int i = 0; i < n; i++)
                s += i % 2 == 0 ? i : -i;
            break;
        case 2:
            for (int i = 0; i < n; i++)
                s += F(i);
            break;
        case 3: {
            var a = new List<long>();
            for (int i = 0; i < n; i++)
                a.Add(i);
            for (int i = 0; i < n; i++)
                a[i] = 3 * a[i] + 1;
            foreach (var v in a)
                s += v;
            break;
        }
        case 4: {
            var m = new Dictionary<long, long>();
            for (int i = 0; i < n; i++)
                m[i] = F(i);
            for (int i = 0; i < n; i += 2)
                m[i] = i;
            for (int i = 1; i < n; i += 2)
                m.Remove(i);
            foreach (var v in m.Values)
                s += v;
            s += m.Count;
            break;
        }
        case 5:
            for (int start = 0; start < n; start += 1000)
            {
                var a = new List<Record>();
                for (long i = start; i < n && i < start + 1000; i++)
                    a.Add(new(i, i + 1, i + 2, i + 3));
                foreach (var r in a)
                    s += r.A + r.B + r.C + r.D;
            }
            break;
        case 6: {
            var a = new Entity[n];
            for (int i = 0; i < n; i++)
                a[i] = new() { X = i / 8.0, Y = -i / 8.0, VX = .25, VY = -.125 };
            for (int t = 0; t < 60; t++)
                for (int i = 0; i < n; i++)
                {
                    a[i].X += a[i].VX;
                    a[i].Y += a[i].VY;
                }
            double v = 0;
            foreach (var e in a)
                v += e.X - e.Y;
            return v;
        }
        case 7: {
            var blocked = new bool[128 * 128];
            for (int y = 0; y < 128; y++)
                for (int x = 0; x < 128; x++)
                    blocked[y * 128 + x] = x % 8 == 4 && y % 16 != 0;
            for (int q = 0; q < 32; q++)
            {
                int d =
                    Search(128, 128, blocked, (7 * q % 128) * 128, ((11 * q + 17) % 128) * 128 + 127);
                if (distances != null)
                    distances[q] = d;
                s += d;
            }
            break;
        }
        case 8: {
            var v = new(double X, double Y, double Z)[n];
            var t = new(int A, int B, int C)[n - 2];
            for (int i = 0; i < n; i++)
                v[i] = (i % 256, i / 256 % 256, i % 17);
            for (int i = 1; i < n - 1; i++)
                t[i - 1] = (0, i, i + 1);
            for (int i = 0; i < n; i++)
                v[i] = (2 * v[i].X + 1, v[i].Y / 2 - 2, v[i].Z + 3);
            long Scalar(int i) => (long)(v[i].X + 2 * v[i].Y + v[i].Z);
            foreach (var tri in t)
                s += Scalar(tri.A) + Scalar(tri.B) + Scalar(tri.C);
            break;
        }
        }
        return s;
    }

    static int Number(string s) =>
        int.TryParse(s, NumberStyles.None, CultureInfo.InvariantCulture, out int n) && n <= 1000000 ? n
                                                                                                    : -1;
    static int Main(string[] args)
    {
        if (args.Length == 1 && args[0] == "R01")
        {
            Console.WriteLine(42);
            return 0;
        }
        if (args.Length == 1 && args[0] == "--version")
        {
            Console.WriteLine(".NET " + Environment.Version);
            return 0;
        }
        if (args.Length != 2 && args.Length != 4)
            return 2;
        CultureInfo.CurrentCulture = CultureInfo.InvariantCulture;
        string id = args[0], arg = args[1];
        if (id.Length != 3 || id[0] != 'B' || id[1] != '0' || id[2] < '1' || id[2] > '8')
            return 2;
        int b = id[2] - '0';
        if (b == 7 && args.Length == 2 && arg == "edges")
        {
            var grid = new bool[9];
            int same = Search(3, 3, grid, 0, 0);
            grid[1] = grid[4] = grid[7] = true;
            Console.WriteLine(
                string.Join(" ", same, Search(3, 3, grid, 0, 2), Search(3, 3, new bool[9], 0, 8)));
            return 0;
        }
        if (b == 7 && args.Length == 2 && arg == "distances")
        {
            var ds = new int[32];
            double total = Run(7, 1, ds);
            Console.WriteLine(string.Join(" ", ds) + " " + total);
            return 0;
        }
        int n = b == 7 && arg == "checksum" ? 1 : Number(arg);
        if (n < 1 || (b == 7 && n != 1) || (b == 8 && n < 3))
            return 2;
        if (args.Length == 2)
        {
            Console.WriteLine(Run(b, n));
            return 0;
        }
        int warm = Number(args[2]), samples = Number(args[3]);
        if (warm < 0 || samples < 1)
            return 2;
        var rows = new(long Ns, double Value)[warm + samples];
        for (int i = 0; i < rows.Length; i++)
        {
            long a = Stopwatch.GetTimestamp();
            double v = Run(b, n);
            long end = Stopwatch.GetTimestamp();
            rows[i] = ((long)((end - a) * 1e9 / Stopwatch.Frequency), v);
        }
        Console.Write('[');
        for (int i = 0; i < rows.Length; i++)
        {
            if (i > 0)
                Console.Write(',');
            Console.Write("[{0},{1:R}]", rows[i].Ns, rows[i].Value);
        }
        Console.WriteLine("]");
        return 0;
    }
}
