#!/usr/bin/env bash
set -euo pipefail
log() { printf '[policyguard-ci] %s\n' "$*"; }
log "node-df: add jest testURL to avoid old jsdom opaque-origin error"
npm ci || npm install --no-audit --no-fund
node -e "const fs=require('fs');const p=JSON.parse(fs.readFileSync('package.json','utf8'));p.jest=Object.assign({},p.jest,{testURL:'http://localhost'});fs.writeFileSync('package.json',JSON.stringify(p,null,2))"
npm test
if command -v syft >/dev/null 2>&1; then
  log "generating SBOM"
  syft dir:. -o cyclonedx-json=sbom.cdx.json
else
  log "syft not installed; SBOM step skipped"
fi
log "done"
