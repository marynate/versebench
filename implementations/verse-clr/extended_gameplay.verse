using { /Verse.org/Native }

ParseItem(S:[]char)<transacts>:int =
    var Field:int=0
    var Value:int=0
    var Total:int=0
    for (C:S):
        if (C=':'):
            if (Field>0):
                set Total+=Value
            set Field+=1
            set Value=0
        else if (Field>0):
            if (D:= "0123456789".Find[C]):
                set Value=10*Value+D
            else:
                return -1
    if (Field=2) then Total+Value+1 else -1

B11()<transacts>:int = Strings(10000)

Strings(N:int)<transacts>:int =
    var Total:int=0
    for (I:=0..N-1, A:=Mod[I,1000], B:=Mod[I,97]):
        S:[]char="item:{A}:{B}"
        V:=ParseItem(S)
        if (V<0):
            return -1
        set Total+=V
    Total

bench_point := struct:
    Id:int
    X:int
    Y:int

bench_bucket := class:
    var Points:[]bench_point=array{}

B14()<transacts>:int = Spatial(10000)

Spatial(N:int)<transacts>:int =
    var Buckets:[int]bench_bucket=map{}
    for (I:=0..N-1, X:=Mod[I,256], Q:=Quotient[I,256], Y:=Mod[Q,256], BX:=Quotient[X,8], BY:=Quotient[Y,8]):
        K:=BX*32+BY
        P:=bench_point{Id:=I,X:=X,Y:=Y}
        if (B:=Buckets[K]):
            set B.Points+=array{P}
        else:
            if (set Buckets[K]=bench_bucket{Points:=array{P}}) {}
    var Total:int=0
    for (Q:=0..31, X:=Mod[13*Q,256], Y:=Mod[29*Q,256], LX:=Quotient[Max(0,X-12),8], HX:=Quotient[Min(255,X+12),8], LY:=Quotient[Max(0,Y-12),8], HY:=Quotient[Min(255,Y+12),8]):
        for (BX:=LX..HX, BY:=LY..HY, B:=Buckets[BX*32+BY], P:B.Points):
            DX:=P.X-X
            DY:=P.Y-Y
            if (DX*DX+DY*DY<=144):
                set Total+=P.Id+1
    Total

bench_bag := class:
    var Items:[int]int=map{}

B16()<transacts>:int = Inventory(1000)

Inventory(N:int)<transacts>:int =
    Bags:[]bench_bag=for (I:=0..N-1):
        bench_bag{}
    var Initial:int=0
    for (I:=0..N-1, B:=Bags[I], K:=0..15, V:=Mod[I+K,8]):
        if (set B.Items[K]=V) {}
        set Initial+=V
    for (R:=0..31, K:=Mod[R,16], I:=0..N-1, J:=Mod[I+1,N], A:=Bags[I], B:=Bags[J], V:=A.Items[K], V>0):
        if (set A.Items[K]=V-1, W:=B.Items[K], set B.Items[K]=W+1) {}
    var Total:int=0
    var After:int=0
    for (I:=0..N-1, B:=Bags[I], M:=Mod[I,17], K->V:B.Items):
        set After+=V
        set Total+=V*(1+M)*(1+K)
    if (After=Initial) then Total else -1
