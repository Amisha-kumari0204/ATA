const parser = require("@babel/parser");
const fs = require("fs");
const path = require("path");

function listSourceFiles(dir) {
  const entries = fs.readdirSync(dir, { withFileTypes: true });
  const files = [];
  for (const entry of entries) {
    const fullPath = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      files.push(...listSourceFiles(fullPath));
    } else if (
      entry.isFile() &&
      (entry.name.endsWith(".js") || entry.name.endsWith(".jsx"))
    ) {
      files.push(fullPath);
    }
  }
  return files;
}

describe("Syntax validation", () => {
  const srcDir = path.join(__dirname, "..", "..");
  const files = listSourceFiles(srcDir).filter((p) => !p.includes("__tests__"));

  test.each(files)("parses %s without syntax errors", (filePath) => {
    const code = fs.readFileSync(filePath, "utf8");
    expect(() => {
      parser.parse(code, {
        sourceType: "unambiguous",
        plugins: [
          "jsx",
          "classProperties",
          "dynamicImport",
          "optionalChaining",
          "nullishCoalescingOperator",
          "topLevelAwait",
        ],
      });
    }).not.toThrow();
  });
});
