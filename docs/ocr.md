# Review a law PDF with OCRia-nano-1

Use [LlamaIndex's OCRia-nano-1](https://www.llamaindex.ai/blog/introducing-ocria-nano-1)
through [LiteParse](https://developers.llamaindex.ai/liteparse/guides/ocria-nano/)
for a local first pass. LiteParse uses native PDF text where available and
OCR for scans. A correct source hash says which file was parsed. It says
nothing about transcription accuracy.

## One-time setup

Read the [model license](https://huggingface.co/llamaindex/OCRia-nano-1/blob/main/LICENSE)
before downloading. LlamaIndex licenses the weights separately from LiteParse
and this project. The model installer includes the license with the unmodified
weights. Use Python 3.10 or newer in a separate environment.

```sh
python3 -m venv .ocr/venv
. .ocr/venv/bin/activate
python -m pip install liteparse==2.23.3
lit models pull ocria-nano@1.5.0
```

## Extract the Pasal 9 example

From the project root with the environment active, fetch the public Ministry
of Finance PDF once. Parsing then runs locally without an API key or upload.

```sh
curl -fL 'https://jdih.kemenkeu.go.id/api/download/7ba0c9a6-d0dd-4d7f-a8a8-b4099b3c321c/42TAHUN2009UU.pdf' -o .ocr/uu42-2009.pdf
python3 scripts/ocr_law.py corpus/tax/ppn-2009.json .ocr/uu42-2009.pdf --out .ocr/pasal9
```

The [source record](../corpus/tax/ppn-2009.json) supplies the SHA-256 and the
pages to inspect. The script checks the bytes before calling `lit`, requests
`ocria-nano` explicitly, and rejects missing, duplicate, or empty pages.
Use a fresh output directory for each run. In a new shell, reactivate the
environment with `. .ocr/venv/bin/activate`.

- Open `review.txt` beside the PDF. Follow the 1-based PDF links. For example,
  PDF page 51 is printed page 26 of the explanation. Check the May credit,
  June shortfall and amount carried to July against both pages 50 and 51.
- Use `review.json` to inspect page geometry, text items, layout blocks,
  parser and model versions. Both files are unreviewed. Check each heading,
  number, exception, and continuation against the rendered page. Even the
  national heading on the HPP scan was misread in a test run.
- Keep raw extractions under the ignored `.ocr/` directory. Record verified
  pinpoints, dates and independently derived examples separately in the
  [batch ledger](lean-batches.md). No extraction updates Lean, the provision
  registry, or legal review status.

For another pinned PDF, supply a JSON file with the same `source` fields and
either a `pages` map or an explicit ascending list. For example, with the
[HPP enactment](https://pajak.go.id/berkas/peraturan/BG15zk0dVk/naskah) saved locally, run

```sh
python3 scripts/ocr_law.py corpus/tax/hpp-2021-amendments.json .ocr/hpp.pdf --pages 56 57 --out .ocr/hpp
```

If a hash changes, compare the official editions before creating a new pin.
Routine checks use synthetic pages and need neither LiteParse nor the weights.
