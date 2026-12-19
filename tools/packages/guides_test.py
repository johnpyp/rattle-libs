"""Exercise the Markdown boundaries of extracted consumer programs."""

from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
import xml.etree.ElementTree as ET

from guides import code_blocks, examples, programs


class GuideFences(unittest.TestCase):
    def test_mermaid_inside_a_rattle_string(self):
        source = r'''fn main() {
    let mut stream = rattle_markdown::Stream::default();
    stream.push(b"```mermaid\nflowchart LR\nA --> B\n```\n");
    stream.finish();
}
'''
        self.assertEqual(list(code_blocks(f"````rattle\n{source}````")), [source])

    def test_shorter_or_other_markers_are_data(self):
        source = '''let note = r#"
```text
~~~~
```
"#;
'''
        self.assertEqual(list(code_blocks(f"````rust\n{source}`````  \n")), [source])

    def test_ignore_markdown_samples_and_inline_code(self):
        text = """Copy the ```rattle example``` into your guide.
````markdown
```rattle
fn placeholder() {}
```
````
  ~~~rust
  fn first() {}
  ~~~
```rattle
fn second() {}
```
"""
        self.assertEqual(list(code_blocks(text)), ["fn first() {}\n", "fn second() {}\n"])


class PublicGuide(unittest.TestCase):
    def test_complete_program_retains_the_authors_dialect(self):
        for header in ("", "#![dialect(Rattle)]\n", "#![dialect(Rust)]\n"):
            source = header + "fn main() { rattle_demo::run(); }\n"
            (program,) = programs([source], {"rattle_demo": "//lib/demo:rattle_demo"})
            self.assertEqual(program.source, source)

    def test_primary_needs_an_entry_point_but_chapters_can_use_helpers(self):
        label = "//lib/demo:rattle_demo"
        library = ET.fromstring(f"""
            <rule name="{label}" class="_library">
                <list name="visibility"><label value="//visibility:public"/></list>
            </rule>
        """)
        with TemporaryDirectory() as tmp:
            module = Path(tmp)
            package = module / "lib/demo"
            package.mkdir(parents=True)
            (package / "BUILD.bazel").touch()
            chapter = '```rust\nfn render() { rattle_demo::show("fn main()"); }\n```\n'
            (package / "chapter.md").write_text(chapter)
            readme = package / "README.md"
            readme.write_text(chapter + "## Caveats / Unsupported\n")
            direct, _, issues = examples(module, {label: library})
            self.assertFalse(direct)
            self.assertIn("complete fn main()", issues[0])

            readme.write_text(readme.read_text().replace("fn render()", "fn main()"))
            direct, extra, issues = examples(module, {label: library})
            self.assertFalse(issues)
            self.assertTrue(direct[label].complete)
            self.assertFalse(extra["lib/demo/chapter.md:1"].complete)


if __name__ == "__main__":
    unittest.main()
