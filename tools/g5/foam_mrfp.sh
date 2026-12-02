#!/bin/bash
set -e
out=${1:-/case/solver}
app=${2:-rhoSimpleFoam}
work=$(mktemp -d /tmp/mrfp.XXXXXX)
cp -r "$FOAM_SOLVERS/compressible/$app"/. "$work"
cd "$work"
rm -rf overPimpleDyMFoam overRhoPimpleDyMFoam rhoPorousSimpleFoam rhoPimpleAdiabaticFoam
grep -q 'EEqn += fvc::div(MRF.phi(), p);' EEqn.H
sed -i 's|EEqn += fvc::div(MRF.phi(), p);|EEqn += fvc::div(MRF.phi(), p) - fvc::div(MRF.phi())*p;|' EEqn.H
grep -q 'fvc::div(MRF.phi())\*p' EEqn.H
grep -q 'constrainPressure(p, rho, U, phiHbyA, rhorAUf, MRF);' pEqn.H
sed -i '/constrainPressure(p, rho, U, phiHbyA, rhorAUf, MRF);/a forAll(phiHbyA.boundaryField(), patchi) { if (mesh.boundaryMesh()[patchi].type() == "wall") { phiHbyA.boundaryFieldRef()[patchi] = Zero; } }' pEqn.H
grep -q 'boundaryMesh()\[patchi\].type() == "wall"' pEqn.H
sed -i "s|^EXE = .*|EXE = $work/bin/${app}MRFp|" Make/files
wmake > "$work/wmake.log" 2>&1 || { tail -30 "$work/wmake.log"; exit 1; }
mkdir -p "$out/bin"
cp "$work/bin/${app}MRFp" "$out/bin/"
cp EEqn.H "$out/EEqn.H"
cp pEqn.H "$out/pEqn.H"
sha256sum "$out/EEqn.H" "$out/pEqn.H" "$out/bin/${app}MRFp"
rm -rf "$work"
