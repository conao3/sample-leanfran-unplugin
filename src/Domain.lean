namespace Domain

def twice (x : Nat) : Nat := x + x

theorem le_twice (x : Nat) : x ≤ twice x :=
  Nat.le_add_right x x

structure Discount where
  rate : Nat
  le_hundred : rate ≤ 100

def applyDiscount (price : Nat) (d : Discount) : Nat :=
  price * (100 - d.rate) / 100

theorem applyDiscount_le (price : Nat) (d : Discount) :
    applyDiscount price d ≤ price := by
  unfold applyDiscount
  have h : price * (100 - d.rate) ≤ price * 100 :=
    Nat.mul_le_mul_left price (by omega)
  omega

end Domain
