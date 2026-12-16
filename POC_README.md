# Gemara Dogfooding Proof of Concept (`feat/dogfooding-poc`)

This directory contains the pre-mentorship Proof of Concept for **Dogfooding Gemara's Onboarding** on `gemaraproj/gemara`.

## What This POC Demonstrates

1. **Newcomer Friction Log (`poc/FRICTION_LOG.md`)**: Real onboarding, Windows/Linux build, and documentation issues observed on `gemaraproj/gemara`, ranked by severity.
2. **End-to-End Self-Describing Chain**: Validated Gemara YAML artifacts modeling `gemaraproj/gemara` itself:
   - `examples/gemara-dogfooding-poc/gemara-capability-catalog.yaml` (`#CapabilityCatalog`)
   - `examples/gemara-dogfooding-poc/gemara-control-catalog.yaml` (`#ControlCatalog` with OSPS Baseline mappings)
   - `examples/gemara-dogfooding-poc/gemara-policy.yaml` (`#Policy`)
   - `examples/gemara-dogfooding-poc/gemara-evaluation-log.yaml` (`#EvaluationLog` demonstrating `Passed` and `Not Run` assessment states)

## Quick Verification (1-Minute Demo)

Run the verification script from the repository root:

```powershell
.\poc\verify-poc.ps1
```

Or run the individual checks manually:

```powershell
# 1. Validate every dogfooded artifact against the root CUE schemas
cue vet -c -d '#CapabilityCatalog' . examples/gemara-dogfooding-poc/gemara-capability-catalog.yaml
cue vet -c -d '#ControlCatalog'    . examples/gemara-dogfooding-poc/gemara-control-catalog.yaml
cue vet -c -d '#Policy'            . examples/gemara-dogfooding-poc/gemara-policy.yaml
cue vet -c -d '#EvaluationLog'     . examples/gemara-dogfooding-poc/gemara-evaluation-log.yaml

# 2. Run Go schema & manifest tests and CLI & diff tests
cd test; go test ./...
cd ..\cmd; go test ./...
```
