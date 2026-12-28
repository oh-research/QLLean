import Mathlib

open Finset

/-! ## Quick Look sample: 한글 주석 -/

namespace Sample

/- A comment /- with a nested one -/ still a comment. -/

/-- 짝수의 합은 짝수이다. -/
@[simp]
theorem even_add_even' {m n : ℕ} (hm : Even m) (hn : Even n) : Even (m + n) := by
  obtain ⟨a, rfl⟩ := hm
  obtain ⟨b, rfl⟩ := hn
  exact ⟨a + b, by ring⟩

structure Point (α : Type*) where
  x : α
  y : α
  deriving Repr

def greet (name : String) : String := s!"Hello, {name}\n"

#eval greet "Lean" -- line comment

theorem unfinished : ∀ n : ℕ, ∃ p, n ≤ p ∧ p.Prime := by
  sorry

end Sample
