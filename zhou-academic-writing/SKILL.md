---
name: zhou-academic-writing
description: >-
  Use when drafting, revising, or polishing Zhuo Zhou's IEEE-style academic
  manuscripts (IEEEtran journal or magazine papers, especially wireless
  communications and distributed/federated learning topics) or when writing
  point-by-point response letters, rebuttals, or revision replies to editors
  and reviewers in his established personal style.
---

# Zhou Academic Writing

## Overview

Personal academic-writing playbook distilled from two source artifacts:

- `dml_work/main.tex` — IEEE Communications Magazine paper, "Wireless Deep Mutual
  Learning: Challenges and Opportunities"
- `dml_work/r1.tex` — its point-by-point response letter (COMMAG-25-00728)

It covers two genres: the IEEEtran journal/magazine manuscript and the reviewer
response letter. Apply these patterns whenever producing text in this author's
voice; prefer the quoted template sentences over inventing new phrasings.

## Manuscript Writing (IEEEtran journal/magazine)

### Workflow habit: plan-in-comments first

Before writing English prose, state each paragraph's intent as a `%` comment
block directly above it in the `.tex` source (a brief note in any language,
e.g. `% Paragraph 1: importance of knowledge exchange in wireless settings`).
Then write the prose under the comment. Delete or keep the comments per venue.

### Abstract: the nine-move arc

Follow this fixed move sequence, roughly one sentence per move:

1. **Context trend** — "The rapid proliferation of intelligent mobile devices has
   spurred the increasing interest in {\textit{collaborative learning}} (CL)."
2. **Existing methods' limitation**, with a parallel triple — "Existing CL methods
   rely on direct algebraic averaging of model parameters for knowledge transfer
   across devices, which faces communication bottlenecks, struggles to scale into
   distributed settings, and has difficulty in handling model and data
   heterogeneity."
3. **Proposed framework** — "To address these challenges, building upon the
   single-device {\textit{deep mutual learning}} (DML), we propose a novel
   communication framework that …"
4. **Mechanism contrast** — "Unlike the classic CL, multi-device DML utilizes a
   distillation loss term to enable models to mutually and indirectly influence
   each other, thereby …"
5. **Benefit enumeration** — "This mechanism enhances the distributed scalability,
   fully leverages on-device communication and computation resources, and
   effectively addresses model and data heterogeneity."
6. **System integration** — "We explore the integration of our proposed … into a
   wireless system, termed {\textit{wireless DML}} (WDML)."
7. **Challenge analysis** — "Since knowledge sharing is hampered by communication
   bottlenecks, we analyze the corresponding challenges and opportunities for …"
8. **Case-study validation** — "Through a case study on a device-to-device based
   synchronous peer-to-peer system, we validate the advantages of WDML in energy
   efficiency and generalization."
9. **Open-issues outlook** — "We conclude by discussing open issues that guide
   future research towards a more efficient, lower latency, more flexible WDML
   system."

### Introduction: five-paragraph skeleton

- **Paragraph 1 — trends + example + definition.** Open with "The past decade has
  witnessed two convergent trends: 1) …; and 2) …". Anchor with a concrete
  application example tied to Fig. 1 ("In a traffic management example as in
  Fig. \ref{DML_system}, a fleet of unmanned aerial vehicles (UAVs) …"). Define
  the core concept with a citation: "As in \cite{hinton2015distilling}, knowledge
  is a learned mapping from input to output, along with the rules of generalizing
  beyond the training data."
- **Paragraph 2 — numbered challenge enumeration.** "In general, … confronts the
  following challenges: 1) …; 2) …; …; and 6) …". Close with the consequence:
  "This shift requires new performance evaluation metrics …, as well as novel
  scheduling and resource allocation mechanisms tailored to …".
- **Paragraph 3 — related work, one limitation per technique.** Introduce each
  technique, cite it, then attach its limitation with "However, …" /
  "Nevertheless, …". Close the paragraph with one summary sentence: "Existing CL
  methods still primarily rely on performing algebraic averaging of model
  parameters to transfer knowledge across devices. This approach, however, faces
  the difficulties in handling model heterogeneity, non-IID data, and significant
  communication overhead …".
- **Paragraph 4 — the proposal.** Open with "In line with the above discussions,
  we concentrate our focus on …". State the extension: "We extend this principle
  from single device to multiple devices and derive a novel distributed DML
  framework, which we term {\it{multi-device DML}}." Then the differentiators:
  "Diverging from existing CL frameworks, multi-device DML eliminates the need
  for homogeneous models and data distributions while reducing communication
  overhead by avoiding inter-round transmissions."
- **Paragraph 5 — section map.** "The rest of this article is organized as
  follows. In the next section, … In Section \ref{sec_x}, … Finally,
  Section \ref{sec_y} draws the conclusions."

### Terminology, citation, and enumeration conventions

- Define a term at first use in italics with the acronym in parentheses:
  `{\textit{deep mutual learning}} (DML)`. Use the acronym thereafter.
- Cite with "As in \cite{…}" when borrowing a definition or observation.
- Enumerate inline as "1) …; 2) …; …; and N) …" and procedures as an
  `\begin{enumerate}` list of imperative steps.
- Open each body section with a connective sentence: "In this section, we
  introduce the basics of … and propose a … framework."

### Body sections: architecture → challenge → solution cycle

Every technical subsection repeats the same rhetorical cycle: present the
architecture or setting, name the challenge, then offer the solution.

- Challenge openers: "The key challenge, therefore, lies in the selection of
  appropriate neighboring devices to maximize knowledge sharing efficiency …" /
  "A major challenge in ad hoc networks stems from their fully distributed
  resource allocation."
- Solution openers: "A feasible solution leverages the …" / "A promising approach
  utilizes the self-organizing properties of …" / "One promising solution involves
  using {\it{graph neural networks}} (GNN) or {\it{online reinforcement
  learning}} to …".

### Case study section

- Give a complete reproducibility parameter block in prose: "The system uses the
  5.8 GHz unlicensed band with totally 10 MHz bandwidth. Devices transmit at up
  to 24 dBm power with 1 s latency constraints. The channel model … follows a
  free-space path loss model given by $PL(d) = PL(d_0) - 10\nu\log_{10}(d/d_0)$,
  where the path loss exponent $\nu$ is 2.2. A log-normal shadow fading with a
  standard deviation of 6 dB is also incorporated."
- Scope assumptions with "Without loss of generality, the devices are randomly
  located …".
- Report results with exact numbers, per device, before and after: "initial
  pre-training on local datasets yields Top-1 accuracy of 47.18%, 45.83%, …;
  After 4 rounds of knowledge exchange, their Top-1 accuracy increases to
  56.05%, …".
- Add interpretive notes that tie observations back to theory: "It is worth
  noting that each DML pair consists of two unidirectional transmission links …
  Due to channel symmetry, their energy consumption and communication time
  converge to identical values, which is consistent with theoretical analysis."

### Open Issues section

Use bold run-in headers, each framing one concrete research question:

```latex
{\bf{Metric of Knowledge Disparity:}} Knowledge is an abstract property …
```

### Conclusion

Two moves: "This article presents a novel communication framework that extends
…" followed by a verb-chain of contributions ("It enables full utilization of
computational resources, eliminates central device bottlenecks, …, and supports
heterogeneity in both model architecture and data distribution."). Close with a
recap of the open issues.

### Figures, tables, and procedures

- Reference figures inline with "As in Fig. \ref{…}" / "As shown in Fig. \ref{…},
  …"; introduce procedures with "…, as in the following:".
- Put experimental footnotes in `threeparttable` + `tablenotes`, not in the
  caption.

## Response Letter

### Document skeleton

```latex
\documentclass[12pt,onecolumn,draftclsnofoot]{IEEEtran}
\usepackage{soul}   % \ul{} for underlining key claims

\title{Response to Review of Paper:\\\emph{<Paper Title>}}
```

### Opening and per-reviewer framing

Opening paragraph, fixed wording: "We sincerely thank the editors and anonymous
reviewers for the thorough reviews and constructive comments. … Based on the
suggestions, we have carefully revised the manuscript. … Below are our
point-by-point responses to the comments. The corresponding changes made to the
original version of the article (<manuscript ID>) are highlighted in blue color
in the revised manuscript."

Then `\newpage`-separated sections: `\section{Response to Editor}`,
`\section{Response to Reviewer 1}`, etc. Each reviewer section opens with: "The
authors would like to thank the reviewer for the valuable comments and
constructive suggestions. Please kindly find beneath the detailed responses to
the comments, and the rationale for each modification made to the manuscript as
well."

Tag each comment with a one-line `%` topic note above it (same plan-in-comments
habit as the manuscript).

### Per-comment format

```latex
\emph{\textbf{Comment 1.1:}}
\emph{``<verbatim reviewer comment>''}

\textbf{Response 1.1:}
```

### The response formula

Every response follows the same three beats:

1. **Thank** — "We sincerely thank the reviewer for the valuable comment."
2. **Locate the change** — "In Section I of the revised manuscript, we have now
   introduced the full terms alongside their acronyms …"
3. **Quote the revised passage verbatim** in LaTeX double quotes, so the
   reviewer never has to open the manuscript — e.g. the response quotes:
   ``D2D communication is a cellular network-underlaid technology that …''

### Reusing quoted revision blocks with `\newcommand`

Define each quoted revision passage once and reuse it across multiple responses
(and paste the same block into the manuscript), keeping every quote consistent:

```latex
\newcommand{\experiment}{``The system uses the 5.8GHz unlicensed band with
totally 10MHz bandwidth. Devices transmit at up to 24dBm power …''}

\experiment
```

### Multi-part comments

Split the response into numbered sub-responses matching the comment's parts:
"We address each of the reviewer's concerns in details as below: 1) Comparative
experiments: … 2) The scalability of WDML: … 3) About asynchronous scenarios: …".

### Defending against hard or novelty-challenging comments

When a comment challenges novelty or feasibility, do not concede the core claim;
restructure the defense:

1. Open politely, then state the fundamental difference up front: "First of all,
   WDML and DFL differ fundamentally in their key mechanisms for inter-device
   knowledge transfer."
2. Underline the decisive claims with `\ul{…}` inside quoted text.
3. Give numbered advantage points "(1) … (2) … (3) …", each with its own short
   mechanistic argument.
4. Back the argument with a new comparative experiment run "under settings as
   close as possible to those in our manuscript", presented as table + figure,
   and state the takeaway explicitly: "The results demonstrate that: 1) WDML
   achieves comparable (slightly outperforms) average accuracy to DFL; 2) WDML
   incurs significantly lower communication overhead than DFL; 3) …".
5. Mirror the same added passages into the manuscript and say where:
   "Furthermore, to emphasize the necessity of WDML, we have added the following
   discussions in Section II.B of the revised manuscript:".

### When the criticism targets a genuinely open problem

Acknowledge the attempt made, admit the limitation honestly, and relocate the
issue to the Open Issues section: "Although we attempted this approach in our
experiments, there should be more than one way to define and quantify knowledge
disparity. … In Section V of the revised manuscript, we have addressed this
issue as one of the open issues."

### Closing formula

Close every reviewer section with: "Once again, we would like to thank the
reviewer for the constructive suggestions that helped improve the quality of the
paper. We hope that we have been able to satisfactorily clarify all the points."

## Quick reference

| Situation | Template phrase |
|---|---|
| Abstract opening | "The rapid proliferation of … has spurred the increasing interest in …" |
| Limiting prior work | "Existing … rely on …, which faces …, struggles …, and has difficulty …" |
| Proposing | "To address these challenges, building upon …, we propose …" |
| Proposal paragraph | "In line with the above discussions, we concentrate our focus on …" |
| Section map | "The rest of this article is organized as follows." |
| Naming a challenge | "The key challenge, therefore, lies in …" |
| Offering a solution | "A feasible solution leverages …" / "A promising approach utilizes …" |
| Scoping assumptions | "Without loss of generality, …" |
| Interpretive note | "It is worth noting that …, which is consistent with theoretical analysis." |
| Response opening | "We sincerely thank the reviewer for the valuable comment." |
| Change location | "In Section X of the revised manuscript, we have …" |
| Sub-responses | "We address each of the reviewer's concerns in details as below: 1) …" |
| Rebuttal opening | "First of all, … differ fundamentally in their key mechanisms for …" |
| Experiment takeaway | "The results demonstrate that: 1) …; 2) …; 3) …" |
| Reviewer closing | "Once again, we would like to thank the reviewer …" |
