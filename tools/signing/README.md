# The example's signing keys

**These keys protect nothing.** J. Alvarez and Priya Natarajan are
invented, and their approval keys are published here with their passphrase,
`neuropulse example`, so that anyone can re-sign this example. In a real
project a key never leaves its signer's computer: `provenance sign keygen`
writes it outside any repository, and `sign` refuses one inside.

`sign.sh` makes every signature the example has. It asks the timestamp
authority `.component` names, so it needs the network. Commit the files it
adds to `.signatures/`.
