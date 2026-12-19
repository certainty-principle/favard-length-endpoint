# Four-corner Favard length

This is the single-file edition of the Lean proof. It uses the same pinned dependencies as the modular project. The complete development, including the 255 axiom checks, is in [Endpoint.lean](Endpoint.lean). It does not depend on any compiled module from the modular edition.

Read the [theorem statement](statement.lean.txt) or download the [modular Lean project](LeanEndpoint-certified.zip) for the individual estimates and their proof dependencies.

The **Releases** section contains the proof certificate, `LeanEndpoint-proof-export.zip`. It comes from the modular project and includes the proofs of 17 selected theorems and their dependencies. To check it without rebuilding the project, extract the archive and run these commands in `FavardProof` with [Elan](https://lean-lang.org/install/) installed.

```sh
"$(lean --print-prefix)/bin/leanchecker" --from-export endpoint.ndjson
"$(lean --print-prefix)/bin/nanoda_bin" nanoda.json
```

Both commands should exit successfully. Nanoda can finish silently. The [verification log](tools/verification.log) lists the statements and the checksum of the exported proof.

## Build

The [verification summary](tools/verified-release.log) covers both editions and the downloadable proof archive. The seventeen statements printed by [CompareTypes.lean](tools/CompareTypes.lean) agree across the editions with implicit arguments made explicit.

Install [Elan](https://lean-lang.org/install/) if needed, then run `sh check` in this folder. This calls `lake build`. In the archived logs, `.tools/` refers to the directory named `tools/` here. The first build may download the pinned Lean toolchain and dependencies. A compressed proof export is available separately for checking without building the project.

For a machine with limited memory, try `LEAN_NUM_THREADS=1 sh check`. The validation of this edition used one Lean worker, fresh compilation of the consolidated source and the pinned external dependencies. See [tools/verified-compact.log](tools/verified-compact.log).

## Read the theorem

Search [Endpoint.lean](Endpoint.lean) for `theorem four_corner_log26`. This statement specifies the initial interval, its two scaled translates, and the integral of the lengths of the projections of the Cartesian square. For every positive integer $N$ it gives

$$
\operatorname{Fav}(\mathcal K_N) \le C\,\frac{\log^{26}(N+2)}{N}.
$$

The formal proof uses $\log(N+2)$ throughout, including $N=1$. The development also gives the sharper fractional exponent $2589/100$ and the power-law corollary for all positive $\varepsilon$.

After building, in a **separate** file next to `Endpoint.lean`, use

```lean
import Endpoint

#check Favard.Endpoint.four_corner_log26
#check Favard.Endpoint.manuscript_log2589
#check Favard.Endpoint.manuscript_epsilon
#print axioms Favard.Endpoint.four_corner_log26
```

The expected axiom list consists of `propext`, `Classical.choice`, and `Quot.sound`. To replay the declarations starting with the external imports, run `lake env lean --run tools/ReplayEndpoint.lean`.

## Using log n without the shift

[LogN.lean](LogN.lean) is a short supplement. It defines the stage sets by the two maps $x\mapsto x/4$ and $x\mapsto (x+1)/4$ and writes the projection integral in full. After building, run `lake env lean LogN.lean` to check it. The [supplement log](tools/verified-logn.log) records validation with both editions.

* `FourCorner.log26` gives $\operatorname{Fav}(\mathcal K_N)\le C (\log N)^{26}/N$ for **every $N\ge 2$**. The shift can be removed because $N+2\le N^2$ in this range.
* `FourCorner.little_o` and `FourCorner.ratio_tends_to_zero` use the extra $11/100$ in the exponent. For $N\ge 2$ the normalized quantity is nonnegative and bounded by $C\,2^{25.89}(\log N)^{-0.11}$. In particular,

$$
\lim_{N\to\infty}\frac{N\,\operatorname{Fav}(\mathcal K_N)}{(\log N)^{26}}=0.
$$

The shift in the main theorem lets it cover $N=1$, where the unshifted logarithm vanishes.

### Positivity and finiteness of the geometric quantities

The last part of [LogN.lean](LogN.lean) also verifies that the lengths and averages in the theorem are genuine finite, positive quantities. At stage $N$ the set contains the square $[0,d]^2$ with $d=(1/3)4^{-N}$. Every line through its center contains a segment of length $d$ in the square. Choosing that line parallel to the direction of projection gives a projected interval of length $d$. Compactness gives finite measure.

In `Favard.Endpoint`, see `stage_projection_lower` for the uniform lower bound, `stage_projection_finite` for finiteness and `stage_angular` for interval integrability and strict positivity of the integral. The theorem `manuscriptFavard_pos` covers every finite stage, including zero.

## Relationship to the modular version

The modular source project contains the proof guide, export tooling and the script `tools/Bundle.py` used to generate this edition. It visits the files in dependency order. This version collects imports at the top and gives each source file its own section. It spells out a few namespace qualifications needed when private declarations share a file and simplifies one proof of measure preservation using a lemma already in scope. Original filenames appear as comments so that the two editions can be compared. The downloadable proof export comes from the modular edition.

## Independent check of this edition

After building, run `lake env python3 tools/CheckExport.py`. This compiles the supplement, exports the same seventeen statements from this edition and checks them with Nanoda and Lean’s `leanchecker`. Both checkers accepted this export with only the three standard axioms listed above. See the [compact export log](tools/verified-compact-export.log). Private declarations and proof details change when the modules are combined, so the modular and compact exports have distinct hashes.

