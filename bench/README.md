# Benchmark scripts

Run against a live server (default port 18086):

```powershell
pwsh -File .\bench\speed.ps1                 # code, prose, rewrite-a-file
pwsh -File .\bench\speed.ps1 -LongFile big.txt  # adds a long-prompt test from any large text/code file
```

Each test runs twice at temperature 0 with thinking off and prints tok/s and draft acceptance.
Use long outputs: speculative decoding looks slower on 256-token answers than on 1,000+.
