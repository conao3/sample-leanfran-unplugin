namespace BrokenProof

def twice (x : Nat) : Nat := x + x

theorem le_twice (x : Nat) : x ≤ twice x := rfl

end BrokenProof
