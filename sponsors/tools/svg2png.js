// node svg2png.js in.svg out.png|out.rgba [width] — renders with resvg (npm i @resvg/resvg-js), Roboto fonts.
const fs = require("fs");
const {Resvg} = require("@resvg/resvg-js");
const [input, output, width] = process.argv.slice(2);
const dir = "/opt/flutter-sdk-src/bin/cache/artifacts/material_fonts/";
const fonts = ["Roboto-Black.ttf", "Roboto-Bold.ttf", "Roboto-Regular.ttf"].map(f => dir + f).filter(f => fs.existsSync(f));
const svg = new Resvg(fs.readFileSync(input, "utf8"), {
  font: {fontFiles: fonts, loadSystemFonts: true, defaultFontFamily: "Roboto"},
  fitTo: width ? {mode: "width", value: +width} : {mode: "original"},
});
const img = svg.render();
if (output.endsWith(".rgba")) {          // raw pixels for bake_livery.py: width, height (uint32 LE), then RGBA
  const head = Buffer.alloc(8);
  head.writeUInt32LE(img.width, 0);
  head.writeUInt32LE(img.height, 4);
  fs.writeFileSync(output, Buffer.concat([head, img.pixels]));
} else {
  fs.writeFileSync(output, img.asPng());
}
console.log("wrote", output);
