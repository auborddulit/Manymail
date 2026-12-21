#!/usr/bin/env node
// MailGyver — fabrique toutes les icônes à partir d'un seul dessin.
//
// Le dessin de référence est branding/arcticons/mailgyver.svg (48 × 48, trait
// blanc de 1 px, style Arcticons). Ce script en tire :
//
//   android/.../drawable/ic_launcher_foreground.xml   premier plan et calque
//                                                     monochrome (vectoriel)
//   android/.../mipmap-anydpi-v26/ic_launcher.xml     icône adaptative
//   android/.../values/ic_launcher_background.xml     couleur du fond
//   android/.../mipmap-*/ic_launcher.png              icône pour Android 7
//   docs/icon-160.png, docs/icon-512.png              README et site
//   fastlane/.../images/icon.png                      fiche F-Droid
//
// Usage : node tool/generate_icons.mjs
// Demande Playwright avec Chromium (pour dessiner les PNG).

import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
const { chromium } = require('playwright');

const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..');
const RES = join(ROOT, 'android/app/src/main/res');

// Sarcelle, l'accent par défaut du kit graphisme (thème clair).
const FOND = '#0F6E66';
// Sur l'icône d'appli, le trait est un peu plus épais que sur le dessin
// Arcticons, pour rester lisible sur l'écran d'accueil.
const TRAIT = 1.5;
// Centre du dessin et hauteur occupée, en unités du dessin (48 × 48).
const CENTRE = [24, 26.5];
const HAUTEUR = 38;

const svg = readFileSync(join(ROOT, 'branding/arcticons/mailgyver.svg'), 'utf8');

// Les tracés du dessin, cercles compris, sous forme de « d » de chemin.
const traces = [];
for (const [, attrs] of svg.matchAll(/<circle([^>]*)\/>/g)) {
  const n = (k) => Number(attrs.match(new RegExp(`\\b${k}="([^"]+)"`))[1]);
  const [cx, cy, r] = [n('cx'), n('cy'), n('r')];
  traces.push(`M${cx - r} ${cy} A${r} ${r} 0 1 0 ${cx + r} ${cy} A${r} ${r} 0 1 0 ${cx - r} ${cy} Z`);
}
for (const [, d] of svg.matchAll(/<path[^>]*\sd="([^"]+)"/g)) traces.push(d);

function ecrire(chemin, contenu) {
  mkdirSync(dirname(chemin), { recursive: true });
  writeFileSync(chemin, contenu);
}

// --- Icône adaptative (Android 8 et plus) -------------------------------
// Toile de 108 dp ; le dessin tient dans la zone sûre de 66 dp.
const echelle = 58 / HAUTEUR;
const tx = 54 - CENTRE[0] * echelle;
const ty = 54 - CENTRE[1] * echelle;
const r2 = (v) => Math.round(v * 100) / 100;

ecrire(join(RES, 'drawable/ic_launcher_foreground.xml'), `<?xml version="1.0" encoding="utf-8"?>
<!-- Fabriqué par tool/generate_icons.mjs depuis branding/arcticons/mailgyver.svg. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <group
        android:scaleX="${r2(echelle)}"
        android:scaleY="${r2(echelle)}"
        android:translateX="${r2(tx)}"
        android:translateY="${r2(ty)}">
${traces.map((d) => `        <path
            android:pathData="${d}"
            android:strokeColor="#FFFFFF"
            android:strokeWidth="${TRAIT}"
            android:strokeLineCap="round"
            android:strokeLineJoin="round" />`).join('\n')}
    </group>
</vector>
`);

ecrire(join(RES, 'mipmap-anydpi-v26/ic_launcher.xml'), `<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
`);

ecrire(join(RES, 'values/ic_launcher_background.xml'), `<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">${FOND}</color>
</resources>
`);

// --- Images PNG ---------------------------------------------------------
// Carré aux coins arrondis, fond Sarcelle, dessin centré.
const cote = HAUTEUR / 0.66;
const vb = [CENTRE[0] - cote / 2, CENTRE[1] - cote / 2, cote, cote].map(r2).join(' ');
const image = (px) => `<svg xmlns="http://www.w3.org/2000/svg" width="${px}" height="${px}" viewBox="${vb}">
<rect x="${r2(CENTRE[0] - cote / 2)}" y="${r2(CENTRE[1] - cote / 2)}" width="${r2(cote)}" height="${r2(cote)}" rx="${r2(cote * 0.22)}" fill="${FOND}"/>
${traces.map((d) => `<path d="${d}" fill="none" stroke="#FFFFFF" stroke-width="${TRAIT}" stroke-linecap="round" stroke-linejoin="round"/>`).join('\n')}
</svg>`;

const sorties = [
  ['mipmap-mdpi/ic_launcher.png', 48],
  ['mipmap-hdpi/ic_launcher.png', 72],
  ['mipmap-xhdpi/ic_launcher.png', 96],
  ['mipmap-xxhdpi/ic_launcher.png', 144],
  ['mipmap-xxxhdpi/ic_launcher.png', 192],
].map(([f, px]) => [join(RES, f), px]);
sorties.push(
  [join(ROOT, 'docs/icon-160.png'), 160],
  [join(ROOT, 'docs/icon-512.png'), 512],
  [join(ROOT, 'fastlane/metadata/android/en-US/images/icon.png'), 512],
);

const navigateur = await chromium.launch();
const page = await navigateur.newPage();
for (const [chemin, px] of sorties) {
  await page.setViewportSize({ width: px, height: px });
  await page.setContent(`<html><body style="margin:0;background:transparent">${image(px)}</body></html>`);
  mkdirSync(dirname(chemin), { recursive: true });
  await page.screenshot({ path: chemin, omitBackground: true, clip: { x: 0, y: 0, width: px, height: px } });
}
await navigateur.close();
console.log(`${sorties.length} images et 3 fichiers XML écrits.`);
