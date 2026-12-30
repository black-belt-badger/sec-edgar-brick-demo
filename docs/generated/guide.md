<!-- Generated from design/Model.hs and design/Interaction.hs. -->
# Find a filing in the offline sample

EXAMPLE CO    CIK 0000000042 · 4 synthetic filings

Run `./play --generated` from the repository root. Add `--mono` to remove color.
Ctrl+C exits at any time.
The `>` points to the selected filing. The vertical cursor marks the active input.

## Browse

| Key | Effect |
| --- | --- |
| `Up` | Move up one filing. Stop at the first. |
| `Down` | Move down one filing. Stop at the last. |
| `Home` | Select the first filing. |
| `End` | Select the last filing. |
| `/` | Open Find with an empty form field. Keep the current row as the return point. |
| `q` | Close the mockup. |
| `Esc` | Close the mockup. |

## Find

| Key | Effect |
| --- | --- |
| `Text` | You can type up to 20 characters using ASCII letters, digits, space, slash and hyphen. |
| `Enter` | Select the first exact form in display order, ignoring case. On a miss, keep editing. |
| `Backspace` | Remove the last character. |
| `Esc` | Discard the draft and restore the previous filing. |

In Find, printable shortcuts like `q` are text. A blank query has no match.
Use the accession to check which filing you reached.

| Form | First filing date | Accession |
| --- | --- | --- |
| `10-K/A` | 2025-12-03 | `0000000099-25-000018` |
| `10-K` | 2025-11-14 | `0000000099-25-000017` |
| `8-K` | 2025-11-06 | `0000000099-25-000016` |

“Unavailable” means this sample supplies no filename. A shared period alone
does not establish what an amendment changed.
