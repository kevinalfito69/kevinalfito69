#!/usr/bin/env bash
set -eu
png=$(mktemp)
trap 'rm -f "$png"' EXIT
curl -fsSL --max-time 25 https://tryhackme-badges.s3.amazonaws.com/kevinalfito.png -o "$png"
file "$png" | grep -q 'PNG image data'
cat > assets/tryhackme.svg <<SVG
<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="300" height="116" viewBox="0 0 300 116">
  <rect x=".5" y=".5" width="299" height="115" rx="14" fill="#151c2b" stroke="#344159"/>
  <g font-family="Verdana, sans-serif" font-size="14" font-weight="bold">
    <text x="25" y="28" fill="#f5f7ff">Try<tspan fill="#a3ea2a">Hack</tspan>Me</text>
    <path d="M262 18h11v11m0-11-12 12" stroke="#a3ea2a" stroke-width="1.8" fill="none" stroke-linecap="round"/>
  </g>
  <image x="25" y="41" width="249" height="58" xlink:href="data:image/png;base64,$(base64 < "$png" | tr -d '\n')"/>
</svg>
SVG
