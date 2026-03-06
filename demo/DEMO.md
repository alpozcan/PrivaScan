# PrivaScan Demo — Privacy Audit Scenario

All documents belong to a fictional employee, **Sarah Mitchell Johnson**. They contain realistic PII scattered across 4 files — the kind of sensitive documents you'd never want to upload to a cloud API.

## The "Wow" Demo

After installing PrivaScan, open Claude Code and run this single prompt:

```
Audit the files in demo/ for personal information and sensitive data.
For each document, identify what PII is present and assess the privacy risk.
Give me a summary report at the end.
```

Claude will autonomously:
1. Scan each file using the right PrivaScan tool (OCR for images, PDF extraction for PDFs)
2. Identify PII across all documents
3. Cross-reference data between files (same SSN, same address, same employer)
4. Produce a comprehensive privacy risk report

**All processing happens on-device. Nothing leaves your Mac.**

## What Claude Will Find

| Document | PII Present |
|----------|-------------|
| `medical_intake_form.png` | SSN, DOB, address, phone, email, insurance IDs, medications, medical history, emergency contact |
| `tax_w2_2025.png` | SSN, EIN, salary, address, tax withholdings |
| `employment_contract.pdf` | SSN (partial), salary, signing bonus, equity, bank routing/account numbers, emergency contact, EIN |
| `bank_statement.png` | Account number, routing number, transaction history, spending patterns, balance, employer name |

## Sample Files

| File | Type | Size | Tool Used |
|------|------|------|-----------|
| `medical_intake_form.png` | Scanned medical form | ~85K | `recognize_text` or `scan_document` |
| `tax_w2_2025.png` | W-2 tax document | ~30K | `recognize_text` |
| `employment_contract.pdf` | 3-page employment agreement | ~29K | `extract_pdf_text` |
| `bank_statement.png` | Monthly bank statement | ~50K | `recognize_text` |

## Other Demo Prompts

After the main audit, try these follow-ups:

```
Which documents contain Sarah's SSN? Is it consistently the same number?
```

```
Extract just page 2 of the employment contract — the one with banking details.
```

```
What medical conditions and medications are listed in the intake form?
```

```
Cross-reference the salary in the W-2 with the employment contract. Do they match?
```

## Setup

1. Build: `swift build -c release`
2. Add to Claude Code (`~/.claude.json`):
```json
{
  "mcpServers": {
    "privascan": {
      "command": "/path/to/PrivaScan/.build/release/PrivaScan"
    }
  }
}
```
3. Restart Claude Code

## Regenerating Assets

```bash
cd demo && swift generate_assets.swift .
```
