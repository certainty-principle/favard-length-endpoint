# Four-corner Favard length proof certificate

The four ZIP files together contain the original proof export. Part 1 also includes the two Lean source archives and their checksums. Each ZIP contains one piece of the certificate and these instructions.

## Recover the certificate on macOS or Linux

Download all four ZIPs into a fresh directory. Keep their filenames unchanged. Open a terminal in that directory and run the following commands. The first command creates a new directory so that an earlier copy stays intact.

```sh
mkdir Recovered && (
  set -e
  for i in 1 2 3 4
  do
    unzip -q "Favard-Certificate-${i}-of-4.zip" -d "Recovered/part${i}"
  done
  cd Recovered
  cp part1/LeanEndpoint-certified.zip part1/LeanEndpoint-compact.zip part1/SHA256SUMS.txt .
  cat part1/proof.001 part2/proof.002 part3/proof.003 part4/proof.004 > LeanEndpoint-proof-export.zip
  shasum -a 256 -c SHA256SUMS.txt
  unzip -q LeanEndpoint-proof-export.zip
)
```

All three checks should report `OK`. The SHA-256 of the reconstructed export ZIP is

```text
90e9d191d40457b816e7b1b521fbb1ad9077d858bd84250702261511cf59bcd0
```

## Verify the proof terms

With [Elan](https://lean-lang.org/install/) installed, start in the same directory as the four ZIP files. The supplied `lean-toolchain` selects Lean 4.35.0-rc2.

```sh
cd Recovered/FavardProof
"$(lean --print-prefix)/bin/leanchecker" --from-export endpoint.ndjson
"$(lean --print-prefix)/bin/nanoda_bin" nanoda.json
```

Both programs should exit successfully. Nanoda can finish silently. See `statement.lean.txt` for the theorem and `verification.log` for the checked declarations. This export was generated from the modular version. Its companion source archives in `Recovered` each contain a folder named `LeanEndpoint`, so extract them in separate directories.
