using { /Verse.org/Native }

NumericProbe()<transacts>:int =
    var Total:int = 0
    for (I := 0..999):
        set Total += I
    Total

B01()<transacts>:int =
    var Total:int = 0
    for (I := 0..999999):
        if (Mod[I, 2] = 0):
            set Total += I
        else:
            set Total -= I
    Total

B03()<transacts>:int =
    var Values:[]int = for (I := 0..99999):
        I
    for (I := 0..99999):
        if (set Values[I] = 3 * I + 1) {}
    var Total:int = 0
    for (Value : Values):
        set Total += Value
    Total

entity := struct:
    X:float
    Y:float
    VX:float
    VY:float

B06()<transacts>:float =
    var Entities:[]entity = for (I := 0..9999):
        entity{X := I * 0.125, Y := -I * 0.125, VX := 0.25, VY := -0.125}
    for (Tick := 1..60):
        for (I := 0..9999):
            if (E := Entities[I], set Entities[I] = entity{X := E.X + E.VX, Y := E.Y + E.VY, VX := E.VX, VY := E.VY}) {}
    var Total:float = 0.0
    for (E : Entities):
        set Total += E.X - E.Y
    Total
