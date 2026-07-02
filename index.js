/**
 * PEP image format decompressor
 * WebAssembly wrapper module
 */

let wasm;
let memory;

/**
 * Initialize the PEP decoder
 * @param {WebAssembly.Module|ArrayBuffer|ArrayBufferView|Response|Promise<Response|ArrayBuffer|ArrayBufferView>} source - WASM source
 * @returns {Promise<void>}
 */
export async function init(source) {
  const resolved = await source;
  let module;
  if (resolved instanceof WebAssembly.Module) {
    module = resolved;
  } else if (resolved instanceof ArrayBuffer || ArrayBuffer.isView(resolved)) {
    module = await WebAssembly.compile(resolved);
  } else if (typeof Response !== 'undefined' && resolved instanceof Response) {
    module = await WebAssembly.compileStreaming(Promise.resolve(resolved));
  } else {
    throw new Error('Invalid source type');
  }

  memory = new WebAssembly.Memory({ initial: 1 });
  const instance = await WebAssembly.instantiate(module, {
    '': { '': memory }
  });
  
  wasm = instance.exports;
}

/**
 * Decode a PEP image
 * @param {Uint8Array|ArrayBuffer|ArrayBufferView} pepData - PEP encoded image data
 * @returns {{width: number, height: number, data: Uint8ClampedArray}} - Decoded RGBA image
 */
export function decode(pepData) {
  if (!wasm) {
    throw new Error('WASM not initialized. Call init() first.');
  }
  
  const input = pepData instanceof Uint8Array
    ? pepData
    : pepData instanceof ArrayBuffer
      ? new Uint8Array(pepData)
      : ArrayBuffer.isView(pepData)
        ? new Uint8Array(pepData.buffer, pepData.byteOffset, pepData.byteLength)
        : null;

  if (!input) {
    throw new TypeError('PEP data must be an ArrayBuffer or ArrayBufferView');
  }

  // Ensure memory is large enough for input
  const inputSize = input.length;
  const currentPages = memory.buffer.byteLength / 65536;
  const neededPages = Math.ceil(inputSize / 65536);
  
  if (neededPages > currentPages) {
    memory.grow(neededPages - currentPages);
  }
  
  // Copy input to WASM memory at offset 0
  // Refresh buffer reference after grow (buffer gets detached on grow)
  new Uint8Array(memory.buffer).set(input, 0);
  
  // Decode (may grow memory internally for output)
  const [width, height, outputPtr] = wasm[''](0);

  if (width === 0 || height === 0 || outputPtr === 0) {
    throw new Error('Invalid PEP data');
  }
  
  // Copy output from WASM memory
  // CRITICAL: Get fresh buffer reference - decoding may have grown memory
  const outputSize = width * height * 4;
  const buffer = memory.buffer;
  if (outputPtr + outputSize > buffer.byteLength) {
    throw new Error('Decoded PEP output exceeds WASM memory');
  }
  const data = new Uint8ClampedArray(
    buffer.slice(outputPtr, outputPtr + outputSize)
  );
  
  return { width, height, data };
}

/**
 * Decode PEP to ImageData (for use with Canvas)
 * @param {Uint8Array} pepData - PEP encoded image data
 * @returns {ImageData} - Decoded image as ImageData
 */
export function decodeToImageData(pepData) {
  const { width, height, data } = decode(pepData);
  return new ImageData(data, width, height);
}

export default { init, decode, decodeToImageData };
