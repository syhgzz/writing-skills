---
name: ieee-references
description: >-
  Use when formatting, checking, abbreviating, or proofreading IEEE-style
  reference lists and bibliographies — conference papers, journal articles,
  books, BibTeX entries for IEEEtran — including IEEE word abbreviations,
  conference-name abbreviation rules, and journal-title abbreviation.
---

# IEEE References

## Overview

Reference skill distilled from the *IEEE Reference Style Guide for Authors*
(V 3.28.2025; source PDF at the repo root, `IEEE Reference Style Guide for
Authors.pdf`). It gives the exact rules for formatting IEEE reference entries,
with complete coverage of:

- **Conference citations** (Section II.C) — all formats + the conference-name
  abbreviation method, inline below.
- **Word abbreviations** (Section IV.A) — the full official table lives in
  [abbreviations.md](abbreviations.md); consult it whenever abbreviating
  journal or conference names.

Core principle: **abbreviate only what the official tables abbreviate; write
out everything else.** Never invent an abbreviation.

## When to Use

- Writing or fixing an IEEE reference list entry (any source type).
- Abbreviating a periodical title (`IEEE Trans. Wireless Commun.`) or a
  conference name (`Proc. IEEE Int. Conf. Commun.`).
- Checking a bibliography against IEEE style before submission.

## General Rules for All References

- Author given names reduce to initials and precede the surname:
  `J. K. Author`. No commas around Jr., Sr., III (`Michael Smith Jr.`).
- List **up to six** author names; if more, use the first author + "et al."
- In-text citations sit on the line, in square brackets, inside punctuation:
  "as shown in [2]". Use "et al." in text when 3+ names. **No en-dash ranges**:
  write "[1], [2], [3], [4]", never "[1]–[4]".
- Citing parts of a reference: `[3, Thm. 1]; [3, Lemma 2]; [3, pp. 5–10];
  [3, eq. (2)]; [3, Fig. 1]; [3, Appendix I]; [3, Sect. 4.5]; [3, Ch. 2,
  pp. 5–10]; [3, Algorithm 5]`. Eliminate "ibid."/"op. cit." — cite the
  original number.
- Every reference ends with a period **except** when it ends with a URL. If
  both DOI/accessed date and URL appear: DOI or accessed date first + period,
  then `[Online]. Available: URL` (no final period).
- Every reference needs a date with at least the year. No date → `(n.d.).`
  where the date would appear.
- Two months on one issue are slash-separated: `Jul./Aug. 1994`.
- Months abbreviate to: Jan. Feb. Mar. Apr. May Jun. Jul. Aug. Sep. Oct. Nov.
  Dec. (May stays whole; September is `Sep.`).
- One reference per number — never combine references.
- Article titles go in quotes, sentence case; journal and book titles italic.
- Apparatus abbreviations inside entries: `vol.`, `no.`, `pp.`, `ch.`,
  `sect.`, `ed.` (edition) vs `Ed.`/`Eds.` (editor), `Art. no.`, `doi:`,
  `Tech. Rep.`, `trans.`

## Abbreviating Titles: The Method

1. **Look up each word in [abbreviations.md](abbreviations.md).** If the word
   is there, use exactly that abbreviation (period included).
2. **Derivation rules** for words not listed:
   - `-ology` words end after `-ol.`: Endocrinology → `Endocrinol.`
   - `-graphy` words end after `-gr.`: Oceanography → `Oceanogr.`
   - Compound words take the last word's abbreviation: Bioengineering →
     `Bioeng.`, Nanobioscience → `Nanobiosci.`
   - One abbreviation may serve several words: Mathematical/Mathematics →
     `Math.`; Medical/Medicine → `Med.`
3. **Otherwise spell the word out unchanged.** E.g., "Wireless", "Meshing",
   "Roundtable", "Learning"-type forms not in the table — do not improvise
   ("Wirel.", "Mesh.") — write them in full. (`Learning` → `Learn.` is listed.)
4. **One-word periodical titles are never abbreviated**: *Science*, *Nature*.
5. Never change the word itself: keep singular/plural and exact form
   ("Circuit" stays `Circuit`, do not pluralize to "Circuits").

Worked examples from the guide:

| Full title | Abbreviated |
|---|---|
| Proceedings of the 1996 Robotics and Automation Conference | Proc. 1996 Robot. Automat. Conf. |
| IEEE Transactions on Automatic Control (pre-1988) | IEEE Trans. Autom. Control, vol. AC-26 |
| Journal of Lightwave Technology | J. Lightw. Technol. |
| International Journal of Antennas and Propagation | Int. J. Antennas Propag. |
| Proceedings of the Institution of Electrical Engineers | Proc. Inst. Elect. Eng. (**never** "Proc. IEE" — that U.K. journal must not be confused with Proc. IEEE) |

## Conferences and Conference Proceedings (complete)

### Step-by-step conference-name abbreviation

1. Replace conference-structure words with the fixed abbreviations in the
   table below.
2. Replace all remaining content words using the common table in
   [abbreviations.md](abbreviations.md) (`Robotics` → `Robot.`,
   `Communications` → `Commun.`, `Electromagnetic` → `Electromagn.` …).
3. **Omit most articles and prepositions** — "of the", "on", "and" (between
   title words): "Proceedings of the 1996 Robotics and Automation Conference"
   → `Proc. 1996 Robot. Automat. Conf.`
4. **Ordinals always numeric**: First → 1st, Second → 2nd, Third → 3rd,
   Fourth/nth → 4th/nth — never spell them out.
5. **Write out whatever is left**, unchanged. Do not abbreviate words that
   have no table entry.
6. Include the location if given. For U.S. locations, "USA" follows city and
   state (`Chicago, IL, USA`); otherwise city + country (`London, U.K.`,
   `Noordwijk, The Netherlands`).
7. Keep a year that is part of the conference name in the name itself
   (`presented at the 1989 Int. Conf. Med. Biol. Eng.`, `in 1987 Proc.
   INTERMAG Conf.`); in an `in …` proceedings citation the year may then be
   omitted from the end (`in Conf. Rec. 1995 IEEE Int. Conf. Commun., pp.
   3–8.`).

Fixed conference-word abbreviations:

| Word | Abbrev. | Word | Abbrev. |
|---|---|---|---|
| Annals | Ann. | Proceedings | Proc. |
| Annual | Annu. | Record | Rec. |
| Colloquium | Colloq. | Symposium | Symp. |
| Conference | Conf. | Technical Digest | Tech. Dig. |
| Congress | Congr. | Technical Paper | Tech. Paper |
| Convention | Conv. | Workshop | Workshop |
| Digest | Dig. | Meeting | Meeting |
| Exposition | Expo. | National | Nat. |
| International | Int. | First/Second/Third/nth | 1st/2nd/3rd/nth |

Note: **Workshop and Meeting are never abbreviated.**

**All published conference or proceedings papers have page numbers** — obtain
them if missing.

### Conference citation formats (all variants)

**Paper presented at a conference** (not published in proceedings):
```
J. K. Author, "Title of paper," presented at the Abbrev. Name of Conf.,
    City, Abbrev. State, Country, Month day(s), year, Paper number.
```
- `J. G. Kreifeldt, "An analysis of surface-detected EMG as an
  amplitude-modulated noise," presented at the 1989 Int. Conf. Med. Biol.
  Eng., Chicago, IL, USA, Nov. 9–12, 1989.`
- `G. W. Juette and L. E. Zeffanella, "Radio noise currents on short sections
  on bundle conductors," presented at the IEEE Summer Power Meeting, Dallas,
  TX, USA, Jun. 22–27, 1990, Paper 90 SM 690-0 PWRS.`

**Proceedings in print:**
```
J. K. Author, "Title of paper," in Abbrev. Name of Conf., (location
    optional), (Month day(s) if provided) year, pp. xxx–xxx.
```
- `A. Amador-Perez and R. A. Rodriguez-Solis, "Analysis of a CPW-fed annular
  slot ring antenna using DOE," in Proc. IEEE Antennas Propag. Soc. Int.
  Symp., Jul. 2006, pp. 4301–4304.`
- `G. R. Faulhaber, "Design of service systems with priority reservation," in
  Conf. Rec. 1995 IEEE Int. Conf. Commun., pp. 3–8.` (year already in the
  conference title, so omitted at the end)
- `S. P. Bingulac, "On the compatibility of adaptive controllers," in Proc.
  4th Annu. Allerton Conf. Circuit Syst. Theory, New York, NY, USA, 1994,
  pp. 8–16.`
- `W. D. Doyle, "Magnetization reversal in films with biaxial anisotropy," in
  1987 Proc. INTERMAG Conf., pp. 2.2-1–2.2-6.`
- `C. T. Meadow and D. W. Waugh, "Computer assisted interrogation," in 1991
  Fall Joint Comput. Conf., Proc. AFIPS Conf., vol. 29. Washington, DC, USA:
  Spartan, 1991, pp. 381–394.`
- `T. S. Hsia, "System identification," in IEDM Tech. Dig., 1993, vol. 2,
  no. 8, pp. 6–13.`

**Proceedings with DOI:**
```
J. K. Author, "Title of paper," in Abbrev. Name of Conf., (location
    optional), year, pp. xxx–xxx, doi: xxx.
```
- `G. Veruggio, "The EURON roboethics roadmap," in Proc. Humanoids '06: 6th
  IEEE-RAS Int. Conf. Humanoid Robots, 2006, pp. 612–617, doi:
  10.1109/ICHR.2006.321337.`
- `J. Zhao, G. Sun, G. H. Loh, and Y. Xie, "Energy-efficient GPU design with
  reconfigurable in-package graphics memory," in Proc. ACM/IEEE Int. Symp.
  Low Power Electron. Design (ISLPED), Jul. 2012, pp. 403–408, doi:
  10.1145/2333660.2333752.`

**Proceedings with editors:** add `X. Editor, Ed.` / `Eds.` after the
conference name:
- `P. Funes, B. Orme, and E. Bonabeau, "Evolving emergent group behaviors for
  simple human agents," in Proc. 7th Eur. Conf. Artif. Life, P. Dittrich and
  J. T. Kim, Eds. Sep. 2003, pp. 76–89.`

**Proceedings with location:**
```
J. K. Author, "Title of paper," in Abbrev. Name of Conf., City, State,
    Country, year, pp. xxx–xxx.
```
- `L. S. Carmichael et al., "Characterization and comparison of modern
  layer-2 Ethernet survivability protocols," in Proc. 37th Southeastern Symp.
  Syst. Theory (SSST 2005), Tuskegee, AL, USA, Mar. 20–22, 2005,
  pp. 124–129.`
- `D. Sarkar and K. V. Srivastava, "SRR-loaded antipodal Vivaldi antenna for
  UWB applications with tunable notch function," in Proc. Int. Symp.
  Electromagn. Theory, Hiroshima, Japan, 2013, pp. 466–469.`

**Proceedings with series/volume/edition:**
- `A. Amador-Perez and R. A. Rodriguez-Solis, "Analysis of a CPW-fed annular
  slot ring antenna using DOE," in Proc. IEEE Antennas Propag. Soc. Int.
  Symp., in Slot Ring Antennas II, vol. 3, 2nd ed., Jul. 2006,
  pp. 4301–4304.`

**Conference paper online:**
```
J. K. Author. (Date). Title. Presented at Abbrev. Conf. title. [Online].
    Available: URL
```
- `J. A. Taylor. (Nov. 2006). Assessment: A tool for development and
  engagement in the first year of university study. Presented at Engaging
  Students: 9th Pacific Rim in Higher Education (FYHE) Conf., Griffith,
  Australia. [Online]. Available: http://www.fyhe.com.au/...`

**Proceedings online:** print format + `[Online]. Available: URL` at the end:
- `T. Schubert, "Real challenges and solutions for validating system-on-chip
  high level formal verification of next-generation microprocessors," in
  Proc. 40th Design Automat. Conf. (DAC'03), Jun. 2–6, 2003. [Online].
  Available: https://www.dac.com/content/40th-dac`

## Periodicals (journal articles)

```
J. K. Author, "Name of paper," Abbrev. Title of Periodical, vol. x, no. x,
    pp. xxx–xxx, Abbrev. Month, year, doi: xxx.
```

- One-word titles spell out (*Science*, *Nature*); all others abbreviate per
  [abbreviations.md](abbreviations.md).
- Pre-1988 IEEE Transactions carry the journal acronym in the volume:
  `IEEE Trans. Autom. Control, vol. AC-26, no. 1, pp. 1–34, Jan. 1981.`
  Exception: *Proceedings of the IEEE* never carried an acronym.
- Article ID instead of pages: `vol. 5, no. 2, Apr. 2013, Art. no. 2600111.`
  A "page range" that looks wrong (one long number, non-sequential, 1–XX) is
  probably an article ID.
- Early access: `F. Vatta, A. Soranzo, and F. Babich, "...," IEEE Commun.
  Lett., early access, Dec. 11, 2018, doi: 10.1109/LCOMM.2018.2886261.` —
  always include the DOI (cite this version, not the arXiv one).
- Accepted but not published: `..., to be published.` (never "to appear in").
  Not yet accepted: `..., submitted for publication.`
- Other language: `E. P. Wigner, "...," (in German), Math. Naturwiss. Anz.
  Ungar. Akad. Wiss., vol. 53, p. 475, 1935.`

## Other Source Types (quick reference)

| Type | Basic format |
|---|---|
| Book | J. K. Author, "Title of chapter," in *Title of Book*, xth ed. City, State (U.S. only), Country: Abbrev. Publisher, year, pp. xxx–xxx. |
| Book online | Same + `Accessed: date. [Online]. Available: URL` |
| Translated book | `..., trans. J. K. Translator. City: Publisher, year.` Foreign untranslated: append `(in Language)` after publisher. |
| Report | J. K. Author, "Title," Abbrev. Co., City, State, Country, Rep. xxx, year. |
| Thesis | J. K. Author, "Title," Ph.D. dissertation (or M.S. thesis), Abbrev. Dept., Abbrev. Univ., City, State, year. (Keep author's "thesis"/"dissertation" wording.) |
| Patent | J. K. Author, "Title," U.S. Patent x xxx xxx, Abbrev. Month day, year. |
| Standard | *Title of Standard*, Standard number, Corporate author, location, date. |
| Unpublished | J. K. Author, private communication, Mon. year. / J. K. Author, "Title," unpublished. |
| arXiv preprint | J. K. Author, "Title," year, arXiv:xxxx.xxxxx. |
| Website | J. Smith. "Page Title." Website Title. Accessed: Mon. day, year. [Online]. Available: URL |
| Dataset | Author, Date, "Title of Dataset," distributed by Publisher, URL or `doi: xxx.` |
| Software | J. K. Author. *Title of Software*. (version or year). Publisher. Accessed: date. [Online]. Available: URL |

The guide also contains a full publisher list (Section IV.B, e.g. "MIT Press,
Cambridge, MA, USA") and non-English periodical abbreviations (Section IV.C,
e.g. `Zh. Eksp. Teor. Fiz.`, `Elektronika`) — consult the source PDF for
those.

## Online Reference Details

- Accessed-date style: `Accessed: Abbrev. month day, year.` Placement matches
  the author-submitted version.
- Allowed endings: `Accessed date. DOI. [Online]. Available: URL` (no final
  period) · `DOI.` (period) · `URL` (no period).
- URL breaking: break after a slash/double slash/period; break *before* a
  hyphen, tilde, underscore, `?`, `%`; break before or after `=` or `&`.
  Never add hyphens or let URLs hyphenate.

## Common Mistakes

| Mistake | Correct |
|---|---|
| Dropping the year embedded in a presented-at conference name | Keep it: `presented at the 1989 Int. Conf. Med. Biol. Eng., …, Nov. 9–12, 1989.` |
| Inventing abbreviations for unlisted words ("Wirel.", "Mesh.") | Spell out: `IEEE Wireless Commun. Netw. Conf.`, `Int. Meshing Roundtable` |
| Changing the word's form (Circuit → Circuits, System → Systs.) | Abbreviate the word exactly as it appears in the title |
| Abbreviating *Science*, *Nature* | One-word titles never abbreviate |
| "Intl.", "Conf" without period, "Sympos." | Only the table forms: `Int.`, `Conf.`, `Symp.` |
| Abbreviating Workshop/Meeting | Both stay whole |
| Spelling out ordinals (Fourth Conference) | `4th` (1st, 2nd, 3rd, …) |
| Missing `USA` after U.S. city+state | `New York, NY, USA`; non-U.S.: `Hiroshima, Japan` |
| "to appear in" | `to be published` / `submitted for publication` |
| `Proc. IEE` for the U.K. institution journal | `Proc. Inst. Elect. Eng.` |
| `[1]–[4]` in text | `[1], [2], [3], [4]` |
| et al. with 4–6 authors in the reference list | List all up to six; et al. only for 7+ (reference list) or 3+ (in-text) |
| Period after a final URL | URLs end with no period |
| Omitting page numbers for published proceedings | All published conference papers have pages — find them |

## Quick Reference

| Task | Rule |
|---|---|
| Abbreviate any title word | Look up [abbreviations.md](abbreviations.md); else `-ol.`/`-gr.`/compound rules; else spell out |
| Conference name | Fixed conf-word table + word table + drop "of the"/"on" + numeric ordinals + location |
| Presented-at paper | `presented at the <Abbrev. Conf.>, City, State, Country, Mon. day(s), year, Paper n.` |
| Proceedings paper | `in <Abbrev. Conf.>, (location), year, pp. xx–xx, doi: xx.` |
| Journal paper | `<Abbrev. Journal>, vol. x, no. x, pp. xx–xx, Mon. year, doi: xx.` |
| Authors | initials + surname; ≤6 names; Jr./Sr./III without commas |
| Months | Jan. Feb. Mar. Apr. May Jun. Jul. Aug. Sep. Oct. Nov. Dec.; `Jul./Aug.` |
| Endings | period everywhere except a final URL; DOI before URL |
