using { /Verse.org/Native }

F(I:int)<computes>:int = 3 * I + 1

B02()<transacts>:int =
    var Total:int = 0
    for (I := 0..999999):
        set Total += F(I)
    Total

B04()<transacts>:int =
    var Values:[int]int = map{}
    for (I := 0..9999):
        if (set Values[I] = 3 * I + 1) {}
    for (I := 0..9999, Mod[I,2] = 0):
        if (set Values[I] = I) {}
    # Verse map deletion is expressed as reconstruction, not in-place erase.
    var Remaining:[int]int = map{}
    for (K -> V : Values, Mod[K,2] = 0):
        if (set Remaining[K] = V) {}
    var Total:int = 0
    for (K -> V : Remaining):
        set Total += V + 1
    Total

record := class:
    A:int
    B:int
    C:int
    D:int

B05()<transacts>:int =
    var Total:int = 0
    for (Batch := 0..99):
        Records:[]record = for (Offset := 0..999):
            I := Batch * 1000 + Offset
            record{A := I, B := I+1, C := I+2, D := I+3}
        for (R : Records):
            set Total += R.A + R.B + R.C + R.D
    Total
