const fs = require("fs");
const path = require("path");
const parser = require("@babel/parser");

function listSourceFiles(dir) {
  const entries = fs.readdirSync(dir, { withFileTypes: true });
  const files = [];
  for (const entry of entries) {
    const fullPath = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      files.push(...listSourceFiles(fullPath));
    } else if (entry.isFile() && entry.name.endsWith(".js")) {
      files.push(fullPath);
    }
  }
  return files;
}

describe("Syntax validation", () => {
  const srcDir = path.join(__dirname, "..", "..");
  const jsFiles = listSourceFiles(srcDir).filter(
    (p) => !p.includes("__tests__")
  );

  test.each(jsFiles)("parses %s without syntax errors", (filePath) => {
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
