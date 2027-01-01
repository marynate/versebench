using { /Verse.org/Native }

entry := struct:
    F:int
    H:int
    Id:int
    G:int

Less(A:entry,B:entry)<decides><transacts>:void =
    if (A.F = B.F):
        if (A.H = B.H):
            A.Id < B.Id
        else:
            A.H < B.H
    else:
        A.F < B.F

Heuristic(Id:int,Goal:int,W:int)<transacts>:int =
    if (X := Mod[Id,W], GX := Mod[Goal,W], Y := Quotient[Id,W], GY := Quotient[Goal,W]):
        Abs(X-GX)+Abs(Y-GY)
    else:
        0

Search(W:int,H:int,Blocked:[]logic,Start:int,Goal:int)<transacts>:int =
    var Costs:[]int = for (I := 1..W*H):
        -1
    # Fixed-capacity heap, with explicit logical length. Each directed edge can improve at most once after its source is settled.
    var Heap:[]entry = for (I := 1..4*W*H+1):
        entry{F:=0,H:=0,Id:=0,G:=0}
    HS := Heuristic(Start,Goal,W)
    var Count:int = 1
    if (set Costs[Start]=0, set Heap[0]=entry{F:=HS,H:=HS,Id:=Start,G:=0}) {}
    loop:
        if (Count=0):
            break
        if (E := Heap[0], Last := Heap[Count-1]):
            set Count -= 1
            var P:int = 0
            loop:
                var C:int = 2*P+1
                if (C >= Count):
                    break
                if (C+1<Count, L:=Heap[C], R:=Heap[C+1], Less[R,L]):
                    set C+=1
                if (Child:=Heap[C], Less[Child,Last]):
                    if (set Heap[P]=Child) {}
                    set P=C
                else:
                    break
            if (Count>0, set Heap[P]=Last) {}
            if (Costs[E.Id]=E.G):
                if (E.Id=Goal):
                    return E.G
                if (X:=Mod[E.Id,W], Y:=Quotient[E.Id,W]):
                    Neighbors := array{if (X+1<W) then E.Id+1 else -1, if (Y+1<H) then E.Id+W else -1, if (X>0) then E.Id-1 else -1, if (Y>0) then E.Id-W else -1}
                    for (N:Neighbors, N>=0, not Blocked[N]?, Old:=Costs[N], (Old<0 or E.G+1<Old)):
                        NG:=E.G+1
                        if (set Costs[N]=NG) {}
                        HN:=Heuristic(N,Goal,W)
                        New:=entry{F:=NG+HN,H:=HN,Id:=N,G:=NG}
                        var I:int=Count
                        set Count+=1
                        loop:
                            if (I=0):
                                break
                            if (Parent:=Quotient[I-1,2], PE:=Heap[Parent], Less[New,PE]):
                                if (set Heap[I]=PE) {}
                                set I=Parent
                            else:
                                break
                        if (set Heap[I]=New) {}
        else:
            return -2
    -1

B07()<transacts>:int =
    Blocked:[]logic = for (Y:=0..127, X:=0..127):
        if (Mod[X,8]=4, Mod[Y,16]<>0) then true else false
    var Total:int=0
    for (Q:=0..31, SY:=Mod[7*Q,128], GY:=Mod[11*Q+17,128]):
        set Total+=Search(128,128,Blocked,SY*128,GY*128+127)
    Total

vertex := struct:
    X:float
    Y:float
    Z:float

triangle := struct:
    A:int
    B:int
    C:int

B08()<transacts>:float =
    var Vertices:[]vertex = for (I:=0..99999, X:=Mod[I,256], Q:=Quotient[I,256], Y:=Mod[Q,256], Z:=Mod[I,17]):
        vertex{X:=X*1.0,Y:=Y*1.0,Z:=Z*1.0}
    Triangles:[]triangle = for (I:=1..99998):
        triangle{A:=0,B:=I,C:=I+1}
    for (I:=0..99999, V:=Vertices[I]):
        if (set Vertices[I]=vertex{X:=2.0*V.X+1.0,Y:=V.Y*0.5-2.0,Z:=V.Z+3.0}) {}
    var Total:float=0.0
    for (T:Triangles, I:array{T.A,T.B,T.C}, V:=Vertices[I]):
        set Total+=V.X+2.0*V.Y+V.Z
    Total
