# How to Independently Verify Just Volleyball Mods Binaries

> **This does not affect regular online play.** Gameplay mods are automatically disabled in Ranked and unmodded/official public lobbies.

Every official compiled binary is **dual-signed** with:
1. **OpenSSH Ed25519 (SSHSIG)** — verify/jv-mod-signing.pub (SHA256:jEhgVULIh5Bz3Fxcf4zYpGp3YcWCe3NKCNV2Mzv3syY)
2. **Post-Quantum FIPS 204 ML-DSA-87** — verify/jv-mod-signing-mldsa87.pub (SHA256:VZbV60PBllYCz3MGFRW2y2ADLI5mYv05um2GrHr1uJY, keyid 5596d5eb43c19656)

## Step 1: Verify File SHA-256
Compare the file SHA-256 against verify/SHA256SUMS.txt and verify/SBOM.json (Get-FileHash .\JVModInstaller.exe -Algorithm SHA256).

## Step 2: Verify Ed25519 SSHSIG
Extract the 4-line jv-mod-statement-v1 header and SSHSIG block from the .sig file and run ssh-keygen -Y verify -n jv-mod against verify/jv-mod-signing.pub.

## Step 3: Verify FIPS 204 ML-DSA-87
The ML-DSA-87 block encodes base64(JVMLDSA1 || sha256(pk)[0..7] || mldsa87_sig[4627]) over the exact same 4-line statement with context jv-filesig-v1:jv-mod.
