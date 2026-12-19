import Endpoint
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics

/-! Two consequences in the notation with log n, including a limit statement.
The final section verifies positivity and finiteness of the geometric quantities.
Run `lake env lean LogN.lean` after building either edition of the project. -/

open Asymptotics Filter MeasureTheory Real Set
open scoped Topology

namespace FourCorner

/-- Start with the manuscript's interval, then take two copies of scale 1/4. -/
def stage : ℕ → Set ℝ
  | 0 => Icc 0 (1/3)
  | r+1 => (fun x => x/4) '' stage r ∪ (fun x => (x+1)/4) '' stage r

/-- Angle average of the projection lengths at generation n. -/
noncomputable def fav (n : ℕ) : ℝ :=
  (∫ θ in (0:ℝ)..π, volume.real
    ((fun p : ℝ × ℝ => p.1 * cos θ + p.2 * sin θ) '' (stage n ×ˢ stage n))) / π

private theorem log_shift (n : ℕ) (hn : 2 ≤ n) :
    log ((n:ℝ)+2) ≤ 2 * log (n:ℝ) := by
  have hn' : (2:ℝ) ≤ n := by exact_mod_cast hn
  have h : (n:ℝ) ≠ 0 := by linarith
  calc
    _ ≤ log ((n:ℝ)*n) := log_le_log (by positivity) (by nlinarith [sq_nonneg ((n:ℝ)-2)])
    _ = _ := by rw [log_mul h h, two_mul]

/-- The original form with log n. Start at two since log 1 vanishes. -/
theorem log26 :
    ∃ C : ℝ, 0 < C ∧ ∀ n : ℕ, 2 ≤ n → fav n ≤ C * log (n:ℝ)^26 / n := by
  obtain ⟨C,hC,h⟩ := Favard.Endpoint.four_corner_log26
  refine ⟨C * 2^26, by positivity, fun n hn => ?_⟩
  have ht : fav n ≤ C * log ((n:ℝ)+2)^26 / n :=
    h stage rfl (fun _ => rfl) n (by omega)
  refine ht.trans (div_le_div_of_nonneg_right ?_ (Nat.cast_nonneg n))
  rw [mul_assoc, ← mul_pow]
  exact mul_le_mul_of_nonneg_left
    (pow_le_pow_left₀ (log_nonneg (by linarith [Nat.cast_nonneg (α := ℝ) n]))
      (log_shift n hn) 26) hC.le

private theorem fav_eq (n : ℕ) : fav n = Favard.Endpoint.manuscriptFavard n := by
  have he : stage n = Favard.Endpoint.coordinate n := by
    induction n with
    | zero => rfl
    | succ n ih => rw [stage, ih, Favard.Endpoint.coordinate]
  rw [fav, he, Favard.Endpoint.manuscriptFavard, Favard.Endpoint.manuscriptSet_eq]
  rfl

/-- The spare 0.11 in the logarithmic exponent gives a strict asymptotic gain. -/
theorem little_o : fav =o[atTop] (fun n : ℕ => log (n:ℝ)^26 / n) := by
  obtain ⟨C,hC,h⟩ := Favard.Endpoint.manuscript_log2589
  have hf (n : ℕ) : 0 ≤ fav n := by
    rw [fav_eq, Favard.Endpoint.manuscriptFavard_eq]
    exact div_nonneg (Favard.BasicProof.favardLength_nonneg n) (by norm_num)
  let p : ℝ := 2589/100
  have hg : Tendsto (fun n : ℕ => log (n:ℝ) ^ (11/100 : ℝ)) atTop atTop :=
    (tendsto_rpow_atTop (by norm_num : (0:ℝ) < 11/100)).comp
      (tendsto_log_atTop.comp tendsto_natCast_atTop_atTop)
  apply isLittleO_iff.mpr
  intro ε hε
  filter_upwards [eventually_ge_atTop (2 : ℕ),
    hg.eventually_ge_atTop (C * (2:ℝ)^p / ε)] with n hn hlarge
  have hn' : (2:ℝ) ≤ n := by exact_mod_cast hn
  have hL : 0 < log (n:ℝ) := log_pos (by linarith)
  have hp : log ((n:ℝ)+2)^p ≤ (2:ℝ)^p * log (n:ℝ)^p := by
    rw [← Real.mul_rpow (by norm_num) hL.le]
    exact Real.rpow_le_rpow (log_nonneg (by linarith)) (log_shift n hn) (by norm_num [p])
  have he : log (n:ℝ)^p * log (n:ℝ)^(11/100:ℝ) = log (n:ℝ)^26 := by
    rw [← Real.rpow_add hL, show p + 11/100 = ((26:ℕ):ℝ) by norm_num [p],
      Real.rpow_natCast]
  rw [Real.norm_of_nonneg (hf n), Real.norm_of_nonneg (by positivity), fav_eq]
  refine (h n (by omega)).trans ?_
  rw [← mul_div_assoc]
  apply div_le_div_of_nonneg_right _ (Nat.cast_nonneg n)
  calc
    _ ≤ C * ((2:ℝ)^p * log (n:ℝ)^p) := mul_le_mul_of_nonneg_left hp hC.le
    _ = C * (2:ℝ)^p * log (n:ℝ)^p := (mul_assoc ..).symm
    _ ≤ (log (n:ℝ)^(11/100:ℝ) * ε) * log (n:ℝ)^p :=
      mul_le_mul_of_nonneg_right ((div_le_iff₀ hε).mp hlarge) (by positivity)
    _ = ε * log (n:ℝ)^26 := by rw [← he]; ring

/-- Normalizing the Favard length by the proposed upper bound gives a zero limit. -/
theorem ratio_tends_to_zero :
    Tendsto (fun n : ℕ => (n:ℝ) * fav n / log (n:ℝ)^26) atTop (𝓝 0) := by
  simpa only [div_div_eq_mul_div, mul_comm] using little_o.tendsto_div_nhds_zero

/-- info: 'FourCorner.log26' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms log26

/-- info: 'FourCorner.little_o' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms little_o

/-- info: 'FourCorner.ratio_tends_to_zero' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms ratio_tends_to_zero

end FourCorner

/-! At each finite stage, every projected image is compact and contains
an interval at least as long as the side of one square. Combining this
with angular integrability gives a strictly positive average. -/

open Real Set MeasureTheory
namespace Favard.Endpoint

private theorem origin_interval (n : ℕ) : Icc (0:ℝ) ((1/3)/4^n) ⊆ coordinate n := by
  induction n with
  | zero => simp [coordinate]
  | succ n ih =>
    intro x hx
    obtain ⟨hx₀,hx₁⟩ := hx
    rw [pow_succ,← div_div] at hx₁
    rw [coordinate]
    exact Or.inl ⟨4*x, ih ⟨by linarith, by linarith⟩, by ring⟩

theorem stage_projection_compact (n : ℕ) (θ : ℝ) :
    IsCompact (proj θ '' (coordinate n ×ˢ coordinate n)) := by
  rw [← manuscriptSet_eq]
  have hc : IsCompact (manuscriptSet n) := by
    rw [manuscriptSet]
    exact (BasicProof.isCompact_fourCorner n).image (by fun_prop)
  exact hc.image (BasicProof.continuous_proj θ)

theorem stage_projection_finite (n : ℕ) (θ : ℝ) :
    volume (proj θ '' (coordinate n ×ˢ coordinate n)) < ⊤ :=
  (stage_projection_compact n θ).measure_lt_top

/-- The segment of length d through the origin square's center, parallel
to the projection direction, lies in that square. -/
theorem stage_projection_lower (n : ℕ) (θ : ℝ) :
    (1/3:ℝ)/4^n ≤ volume.real (proj θ '' (coordinate n ×ˢ coordinate n)) := by
  let d : ℝ := (1/3)/4^n
  let m := d/2 * cos θ + d/2 * sin θ
  have hs : Icc (m-d/2) (m+d/2) ⊆ proj θ '' (coordinate n ×ˢ coordinate n) := by
    intro z hz
    have hr : |z-m| ≤ d/2 := abs_le.mpr ⟨by linarith [hz.1], by linarith [hz.2]⟩
    have h (a : ℝ) (ha : |a| ≤ 1) : d/2 + (z-m)*a ∈ coordinate n := by
      have hb : |(z-m)*a| ≤ d/2 := by
        rw [abs_mul]
        exact (mul_le_of_le_one_right (abs_nonneg _) ha).trans hr
      rw [abs_le] at hb
      apply origin_interval n
      change 0 ≤ d/2 + (z-m)*a ∧ d/2 + (z-m)*a ≤ d
      constructor <;> linarith
    refine ⟨(d/2 + (z-m)*cos θ, d/2 + (z-m)*sin θ),
      ⟨h _ (abs_cos_le_one θ), h _ (abs_sin_le_one θ)⟩, ?_⟩
    calc
      _ = m + (z-m)*(cos θ ^ 2 + sin θ ^ 2) := by simp only [proj,m]; ring
      _ = z := by rw [cos_sq_add_sin_sq]; ring
  refine le_trans ?_ (measureReal_mono hs (stage_projection_finite n θ).ne)
  rw [Real.volume_real_Icc, show m+d/2-(m-d/2) = d by ring]
  exact le_max_left d 0

theorem stage_angular (n : ℕ) :
    IntervalIntegrable (fun θ => volume.real (proj θ '' (coordinate n ×ˢ coordinate n)))
      volume 0 π ∧
    0 < (∫ θ in (0:ℝ)..π, volume.real (proj θ '' (coordinate n ×ˢ coordinate n))) := by
  have hi := projection_integrable n
  rw [manuscriptSet_eq] at hi
  refine ⟨hi, ?_⟩
  have hm : (∫ _ in (0:ℝ)..π, (1/3:ℝ)/4^n) ≤
      ∫ θ in (0:ℝ)..π, volume.real (proj θ '' (coordinate n ×ˢ coordinate n)) :=
    intervalIntegral.integral_mono_on pi_pos.le intervalIntegrable_const hi
      (fun θ _ => stage_projection_lower n θ)
  refine lt_of_lt_of_le ?_ hm
  rw [intervalIntegral.integral_const, sub_zero, smul_eq_mul]
  positivity

theorem manuscriptFavard_pos (n : ℕ) : 0 < manuscriptFavard n := by
  rw [manuscriptFavard, manuscriptSet_eq]
  exact div_pos (stage_angular n).2 pi_pos

/-- info: 'Favard.Endpoint.stage_projection_compact' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms stage_projection_compact

/-- info: 'Favard.Endpoint.stage_projection_finite' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms stage_projection_finite

/-- info: 'Favard.Endpoint.stage_projection_lower' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms stage_projection_lower

/-- info: 'Favard.Endpoint.stage_angular' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms stage_angular

/-- info: 'Favard.Endpoint.manuscriptFavard_pos' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms manuscriptFavard_pos

end Favard.Endpoint
