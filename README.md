# pep-wasm

A compact WebAssembly decoder for the [PEP (Prediction-Encoded Pixels)](https://github.com/ENDESGA/pep) *0.6* image format. Decode `.pep` files in the browser or Node.js with a ~1.0 KB WASM module (~1.7 KB uncompressed).

## Install

```bash
npm install pep-wasm
# or
pnpm add pep-wasm
```

The package includes the prebuilt `pep.wasm` binary and a small JavaScript wrapper (`index.js`).

## Quick start

```javascript
import { init, decode, decodeToImageData } from 'pep-wasm';

// Load the WASM module once (fetch, ArrayBuffer, or WebAssembly.Module)
await init(fetch('/path/to/pep.wasm'));

// Decode a .pep file
const pepData = new Uint8Array(await (await fetch('image.pep')).arrayBuffer());
const { width, height, data } = decode(pepData);
// data is a Uint8ClampedArray of RGBA pixels (width × height × 4)
```

### Node.js

```javascript
import { readFile } from 'node:fs/promises';
import { init, decode } from 'pep-wasm';

const wasm = await readFile(new URL('pep-wasm/pep.wasm', import.meta.url));
await init(wasm);

const pepData = await readFile('image.pep');
const { width, height, data } = decode(pepData);
```

### Canvas / browser

```javascript
import { init, decodeToImageData } from 'pep-wasm';

await init(fetch('pep.wasm'));

const pepData = new Uint8Array(await file.arrayBuffer());
const imageData = decodeToImageData(pepData);

const canvas = document.querySelector('canvas');
canvas.width = imageData.width;
canvas.height = imageData.height;
canvas.getContext('2d').putImageData(imageData, 0, 0);
```

## API

### `init(source)`

Initialize the decoder. Must be called once before `decode` or `decodeToImageData`.

| Parameter | Type | Description |
|-----------|------|-------------|
| `source` | `WebAssembly.Module` \| `ArrayBuffer` \| `ArrayBufferView` \| `Response` \| `Promise<…>` | WASM module or bytes to compile |

Returns `Promise<void>`.

### `decode(pepData)`

Decode PEP-encoded bytes to RGBA pixels.

| Parameter | Type | Description |
|-----------|------|-------------|
| `pepData` | `Uint8Array` \| `ArrayBuffer` \| `ArrayBufferView` | Raw `.pep` file contents |

Returns `{ width: number, height: number, data: Uint8ClampedArray }`.

Throws if WASM is not initialized, input is invalid, or the file is not valid PEP data.

### `decodeToImageData(pepData)`

Same as `decode`, but returns a browser [`ImageData`](https://developer.mozilla.org/en-US/docs/Web/API/ImageData) object ready for canvas rendering.

## Development

```bash
pnpm install
pnpm build    # compile src/pep.wat → pep.wasm and optimize
pnpm serve    # open index.html demo at http://localhost:8080
```

The WASM build is optimized with Binaryen (`wasm-opt`) and reports size after each build (~1.7 KB raw, ~1 KB gzipped).

## License

MIT
