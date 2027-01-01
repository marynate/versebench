using { /Verse.org/Native }

Fib(N:int)<computes>:int =
    if (N<2) then N else Fib(N-1)+Fib(N-2)

B09()<computes>:int = Fib(20)

bench_node := class:
    Id:int
    var A:?bench_node = false
    var B:?bench_node = false

B10()<transacts>:int = Graph(10000)

Graph(N:int)<transacts>:int =
    Nodes:[]bench_node = for (I:=0..N-1):
        bench_node{Id:=I}
    for (I:=0..N-1, V:=Nodes[I], J:=Mod[I+1,N], K:=Mod[I+7,N], A:=Nodes[J], B:=Nodes[K]):
        set V.A=option{A}
        set V.B=option{B}
    var Total:int=0
    for (V:Nodes, A:=V.A?, B:=V.B?):
        set Total+=A.Id+B.Id
    Total

bench_receiver := interface:
    Apply(I:int)<transacts>:int
receiver_zero := class(bench_receiver):
    Apply<override>(I:int)<transacts>:int = I
receiver_one := class(bench_receiver):
    Apply<override>(I:int)<transacts>:int = I+1
receiver_two := class(bench_receiver):
    Apply<override>(I:int)<transacts>:int = I+2
receiver_three := class(bench_receiver):
    Apply<override>(I:int)<transacts>:int = I+3

B12()<transacts>:int = Dispatch(100000)

Dispatch(N:int)<transacts>:int =
    Receivers:[]bench_receiver=array{receiver_zero{},receiver_one{},receiver_two{},receiver_three{}}
    var Total:int=0
    for (I:=0..N-1, K:=Mod[I,4], R:=Receivers[K]):
        set Total+=R.Apply(I)
    Total

bench_listener := class:
    Id:int
    var Total:int=0
    OnEvent(I:int)<transacts>:void =
        set Total+=I+Id

B13()<transacts>:int = Events(10000)

Events(N:int)<transacts>:int =
    Listeners:[]bench_listener=for (K:=0..7):
        bench_listener{Id:=K}
    Callbacks:[]type{_(:int)<transacts>:void}=for (L:Listeners):
        L.OnEvent
    for (I:=0..N-1, C:Callbacks):
        C(I)
    var Total:int=0
    for (L:Listeners):
        set Total+=L.Total
    Total

bench_agent := class:
    var Energy:int
    var State:int=0

B15()<transacts>:int = Behavior(1000)

Behavior(N:int)<transacts>:int =
    Agents:[]bench_agent=for (I:=0..N-1, E:=Mod[I,101]):
        bench_agent{Energy:=E}
    for (T:=1..60, A:Agents):
        if (A.Energy<20):
            set A.State=2
        else if (A.Energy>=80):
            set A.State=1
        D:=if (A.State=0) then -1 else if (A.State=1) then -3 else 5
        set A.Energy=Max(0,Min(100,A.Energy+D))
    var Total:int=0
    for (A:Agents):
        set Total+=A.Energy+101*A.State
    Total
