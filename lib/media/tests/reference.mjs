// Optional differential tests against ImageMagick and Bun.Image.
// Run after bazelisk build //lib/media/tests:exchange. No network or user files.
import assert from "node:assert/strict";

const peer = process.argv[2] ?? "bazel-bin/lib/media/tests/exchange";

function run(args, input) {
  const result = Bun.spawnSync(args, { stdin: input });
  assert.equal(result.exitCode, 0, result.stderr.toString());
  return result.stdout;
}

const convert = (data, ...args) =>
  run(["magick", "-limit", "thread", "1", ...args], data);
const rattle = (data, ...args) => run([peer, ...args], data);
const rgba = (data) => convert(data, "-", "-depth", "8", "rgba:-");

function compare(label, a, b, tolerance = 0) {
  assert.equal(a.length, b.length);
  let max = 0;
  let error = 0;
  for (let i = 0; i < a.length; ++i) {
    const delta = Math.abs(a[i] - b[i]);
    max = Math.max(max, delta);
    error += delta;
  }
  console.log(label.padEnd(28), "max", max, "mean", (error / a.length).toFixed(4));
  assert(max <= tolerance, label + " differs by " + max);
}

const w = 127;
const h = 103;
const original = Buffer.alloc(w * h * 4);
for (let y = 0; y < h; ++y) {
  for (let x = 0; x < w; ++x) {
    const i = (y * w + x) * 4;
    original[i] = (x * 13 + y) & 255;
    original[i + 1] = (x + y * 5) & 255;
    original[i + 2] = (x ^ y) * 2;
    original[i + 3] = 255;
  }
}
const input = ["-size", w + "x" + h, "-depth", "8", "rgba:-"];
const png = convert(original, ...input, "PNG32:-");
for (const extension of ["BMP3:-", "BMP:-", "GIF:-", "PNG32:-"]) {
  const file = convert(original, ...input, "-interlace", "plane", extension);
  const reference = rgba(file);
  compare("read " + extension, rattle(file, "rgba"), reference);
  const back = await new Bun.Image(file).png().bytes();
  compare("Bun " + extension, rattle(file, "rgba"), rgba(back));
}
for (const kind of ["bmp", "gif", "png", "indexed"]) {
  const encoded = rattle(png, kind);
  compare("write " + kind, rattle(encoded, "rgba"), rgba(encoded));
}
compare("rotation", rattle(png, "rotate"), rgba(await new Bun.Image(png).rotate(90).png().bytes()));
for (const filter of ["nearest", "bilinear", "mitchell", "cubic", "lanczos2", "lanczos3", "mks2013", "mks2021"]) {
  const expected = await new Bun.Image(png).resize(43, 51, {filter}).png().bytes();
  // Rattle retains full-precision premultiplied intermediates. Bun quantizes
  // each pass separately. Ringing at high-contrast edges can differ.
  compare(filter, rattle(png, "resize", "43", "51", filter), rgba(expected), filter === "nearest" ? 0 : 12);
}


// Check JPEG against a separately installed CPU codec, then inject
// Orientation=6 into an APP1 marker and check the scaled upright dimensions.
const jpeg = convert(original, ...input, "-sampling-factor", "4:4:4", "-quality", "96", "JPEG:-");
compare("JPEG decode", rattle(jpeg, "rgba"), rgba(jpeg), 1);
const tiff = Buffer.from("49492a0008000000010012010300010000000600000000000000", "hex");
const marker = Buffer.concat([Buffer.from([255,225,0,tiff.length + 8]), Buffer.from("Exif\0\0"),tiff]);
const tagged = Buffer.concat([jpeg.subarray(0,2), marker, jpeg.subarray(2)]);
compare("JPEG orientation",rattle(tagged,"rgba"),rattle(jpeg,"rotate"));
const thumb = rattle(tagged, "thumbnail");
assert.equal(thumb.readUInt32BE(16),25);
assert.equal(thumb.readUInt32BE(20),31);

for (const mode of ["jpeg","progressive"]) {
  const encoded = rattle(png,mode);
  compare(mode+" output",rattle(encoded,"rgba"),rgba(encoded),2);
}
const tiny = convert(original,...input,"-resize","73x59!", "PNG32:-");
const placeholder = await new Bun.Image(tiny).placeholder();
const expected = rgba(Buffer.from(placeholder.split(",")[1],"base64"));
compare("ThumbHash placeholder",rattle(tiny,"placeholder"),expected,1);

for (const mode of ["webp","vp8","tiff"]) {
  const encoded = rattle(png,mode);
  compare(mode+" output",rattle(encoded,"rgba"),rgba(encoded));
}
for (const method of ["None","Zip","RLE","LZW"]) {
  for (const order of ["LSB","MSB"]) {
    const compressed = convert(original,...input,"-compress",method,
      "-define","tiff:endian="+order,"-define","tiff:rows-per-strip=7","tiff:-");
    compare("TIFF "+order+" "+method,rattle(compressed,"rgba"),rgba(compressed));
  }
}
