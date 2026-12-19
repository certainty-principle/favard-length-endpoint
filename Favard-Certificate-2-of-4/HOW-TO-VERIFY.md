# Verify the four-corner Favard length certificate

The proof archive is split into four files, one in each `Favard-Certificate-…-of-4` folder. Part 1 also contains the two Lean source archives and the checksums. You can check the proof terms without compiling mathlib or the project.

## 1. Get the repository

At the [repository home page](https://github.com/certainty-principle/favard-length-endpoint), select **Code → Download ZIP** and extract it once, or clone the repository. Install [Elan](https://lean-lang.org/install/) for Lean if needed. The included `lean-toolchain` selects Lean 4.35.0-rc2. The first run may download this toolchain.

## 2. Reassemble and check the archives

On macOS or Linux, open a terminal in the **repository root**, the directory containing all four certificate folders. Use a fresh copy so that `Recovered` does not already exist. These commands require `shasum` and `unzip`.

```sh
mkdir Recovered && (
  set -e
  cp Favard-Certificate-1-of-4/LeanEndpoint-certified.zip Favard-Certificate-1-of-4/LeanEndpoint-compact.zip Favard-Certificate-1-of-4/SHA256SUMS.txt Recovered/
  cat Favard-Certificate-1-of-4/proof.001 \
      Favard-Certificate-2-of-4/proof.002 \
      Favard-Certificate-3-of-4/proof.003 \
      Favard-Certificate-4-of-4/proof.004 > Recovered/LeanEndpoint-proof-export.zip
  cd Recovered
  shasum -a 256 -c SHA256SUMS.txt
  unzip -q LeanEndpoint-proof-export.zip
)
```

Continue only if all three archives report `OK` and extraction succeeds. If any check fails, obtain a fresh copy of all four parts from the same revision. The expected SHA-256 of `LeanEndpoint-proof-export.zip` is

```text
90e9d191d40457b816e7b1b521fbb1ad9077d858bd84250702261511cf59bcd0
```

## 3. Check the proof terms

From the same repository root, run both checkers.

```sh
(
  set -e
  cd Recovered/FavardProof
  "$(lean --print-prefix)/bin/leanchecker" --from-export endpoint.ndjson
  "$(lean --print-prefix)/bin/nanoda_bin" nanoda.json
  echo "Both proof checkers succeeded."
)
```

Lean should report that its kernel accepts the solution. Nanoda can finish silently. The final message appears only if both commands succeed. The supplied configuration permits just `propext`, `Classical.choice`, and `Quot.sound`.

The extracted folder contains `statement.lean.txt` and `verification.log`. Compare the [statement](../1-Upload-files/statement.lean.txt) with the intended mathematics. The [verification log](../1-Upload-files/tools/verification.log) lists the 17 exported declarations and the digest of the uncompressed export.

## Optional source builds

See the [source guide](../1-Upload-files/README.md) for the compact build. The certificate was exported from the modular edition. To inspect both source archives under `Recovered`, extract them into **separate** directories because each contains a folder named `LeanEndpoint`.
