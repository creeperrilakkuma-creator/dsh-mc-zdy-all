import fs from 'node:fs'

/** Bump the patch version of a package.json: 1.0.0 -> 1.0.1. */
const target = process.argv[2] !== undefined ? process.argv[2] : 'package.json'
const raw = fs.readFileSync(target, 'utf8').replace(/^\uFEFF/, '')
const pkg = JSON.parse(raw)
const parts = String(pkg.version).split('.').map((value) => Number.parseInt(value, 10) || 0)
while (parts.length < 3) parts.push(0)
parts[2] += 1
pkg.version = parts.join('.')
fs.writeFileSync(target, JSON.stringify(pkg, null, 2) + '\n', 'utf8')
console.log(pkg.version)