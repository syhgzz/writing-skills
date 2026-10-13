---
name: chen-write-skill
description: >-
  Use when drafting or revising IEEE Transactions/Journal-style full research
  papers — system model, MDP-style problem formulation, algorithm design with
  lemmas/theorems and appendix proofs, numerical experiments with baselines —
  in wireless communications, mobile-edge computing, or reinforcement learning,
  following the writing style of Chen et al. (IEEE IoT Journal, 2019).
---

# Chen Write Skill

## Overview

Writing-style playbook distilled from one source artifact:

- `async_work/doc/Chen 等 - 2019 - Optimized Computation Offloading Performance
  in Virtual Edge Computing Systems Via Deep Reinforcemen.pdf` — X. Chen et al.,
  "Optimized Computation Offloading Performance in Virtual Edge Computing
  Systems via Deep Reinforcement Learning," IEEE Internet of Things Journal,
  vol. 6, no. 3, Jun. 2019.

This is the **model-driven IEEE Transactions research-paper** genre (unlike the
magazine "challenges and opportunities" genre): system model → formal problem →
algorithms with lemmas/theorems → simulations. Reproduce its moves and reuse its
sentence templates rather than inventing new phrasing.

## Paper skeleton

Abstract — Index Terms — I. Introduction (ends with a numbered contributions
list + organization paragraph) — II. System Descriptions and Assumptions —
III. Problem Formulation — IV. Approaching the Optimal Policy (algorithms) —
V. Numerical Experiments — VI. Conclusion — Appendices (one per proof) —
References.

## Abstract: seven moves in one paragraph

1. **Motivation with "To …"** — "To improve the quality of computation
   experience for mobile devices, mobile-edge computing (MEC) is a promising
   paradigm by providing computing capabilities in close proximity within a
   sliced radio access network (RAN), which supports both traditional
   communication and MEC services."
2. **Challenge with "Nevertheless" + "Specifically"** — "Nevertheless, the
   design of computation offloading policies for a virtual MEC system remains
   challenging. Specifically, whether to execute a computation task at the
   mobile device or to offload it for MEC server execution should adapt to the
   time-varying network dynamics."
3. **Scope** — "This paper considers MEC for a representative mobile user in an
   ultradense sliced RAN, where multiple base stations (BSs) are available to be
   selected for computation offloading."
4. **Formal modeling** — "The problem of solving an optimal computation
   offloading policy is modeled as a Markov decision process, where our
   objective is to maximize the long-term utility performance whereby an
   offloading decision is made based on the task queue state, the energy queue
   state as well as the channel qualities between mobile user and BSs."
5. **First method** — "To break the curse of high dimensionality in state space,
   we first propose a double deep Q-network (DQN)-based strategic computation
   offloading algorithm to learn the optimal policy without knowing a priori
   knowledge of network dynamics."
6. **Second method** — "Then motivated by the additive structure of the utility
   function, a Q-function decomposition technique is combined with the double
   DQN, which leads to a novel learning algorithm for the solving of stochastic
   computation offloading."
7. **Result claim, no numbers** — "Numerical experiments show that our proposed
   learning algorithms achieve a significant improvement in computation
   offloading performance compared with the baseline policies."

Close with "Index Terms—" listing the paper's key concepts.

## Introduction: five moves plus contributions

- **¶1 — application tension.** Open "With the proliferation of smart mobile
  devices, a multitude of mobile applications are emerging and gaining
  popularity, such as … [1]. However, mobile devices are in general
  resource-constrained …". Name the tension explicitly: "The tension between
  computation-intensive applications and resource-constrained mobile devices
  creates a bottleneck for having a satisfactory quality-of-service (QoS) and
  QoE, and is hence driving a revolution in computing infrastructure [2]."
- **¶2 — paradigm by contrast, then related work.** "In contrast to cloud/fog
  computing [3], [4], mobile-edge computing (MEC) is envisioned as a promising
  paradigm, which provides …". Benefit with "not only …, but …". Then "Recently,
  lots of efforts have been put to the design of computation offloading
  policies." followed by citation-as-subject sentences: "Wang et al. [7]
  developed … Hu et al. [8] proposed … Wang et al. [9] leveraged …".
- **¶3 — second-layer challenge + scope sentence.** Introduce the complicating
  technology ("Network slicing is a key enabler for RAN sharing, with which
  …"), cite existing efforts, then anchor the paper: "In this paper, we focus on
  designing optimal stochastic computation offloading policies in a sliced RAN,
  where a centralized network controller (CNC) is responsible for …".
- **¶4 — gap analysis.** One summary indictment first: "The computation
  offloading policy designs in previous works [7], [8], [13]–[16] are mostly
  based on one-shot optimization and fail to characterize long-term computation
  offloading performance." Then walk the closest prior works one by one, each
  with its specific weakness: "Liu et al. [17] formulated … However, the
  challenge lies in the dependence on statistical information of …" / "The
  Lyapunov optimization can only construct an approximately optimal solution."
- **¶5 — the new difficulty.** "When the MEC meets an ultradense sliced RAN, …
  In this context, the explosion in state space makes the conventional
  reinforcement learning algorithms [21]–[23] infeasible. Moreover, in this
  paper, wireless charging [24] is integrated into an MEC system, which on one
  hand achieves sustained computation performance but, on the other hand, makes
  the design of a stochastic computation offloading policy even more
  challenging."
- **Contributions list.** Announce with "The main contributions in this paper
  are fourfold." and number them "1) … 4)". Each item is 2–4 lines and says
  *what was done + why it matters*. Stake novelty inside an item: "To the best
  knowledge of the authors, this is the first work to combine a Q-function
  decomposition technique with the double DQN." The last item covers
  experiments, naming the toolchain: "Numerical experiments based on TensorFlow
  [27] are conducted to verify the theoretical studies in this paper."
- **Organization paragraph.** "The rest of this paper is organized as follows.
  In the next section, we describe the system model and the assumptions made
  throughout this paper. In Section III, we formulate … We detail the derived
  online learning algorithms … in Section IV. To validate the proposed studies,
  we provide numerical experiments under various settings in Section V. Finally,
  we draw the conclusions in Section VI."

## System model section

- **Open through the figure.** "As illustrated in Fig. 1, we shall consider in
  this paper an ultradense service area covered by a virtualized RAN with a set
  B = {1, …, B} of BSs."
- **Notation discipline.** Introduce every symbol with "Let W (in Hz) denote
  the frequency bandwidth …" / "We denote a_j^(t) ∈ {0, 1} as the task arrival
  indicator, that is, a_j^(t) = 1 if … and otherwise a_j^(t) = 0." Units always
  in parentheses: "(in seconds)", "(in bits)".
- **Discretize time explicitly.** "The time horizon is discretized into decision
  epochs, each of which is of equal duration δ (in seconds) and is indexed by an
  integer j ∈ N+."
- **State assumptions as sentences.** "This paper assumes that the mobile device
  of the MU is wireless charging enabled …"; push side-justifications into
  numbered footnotes (e.g. why the result-download delay is neglected).
- **Interleave equations with prose.** "… the allocated CPU-cycle frequency with
  e_j > 0 energy units can be calculated as [eq.] where τ is the effective
  switched capacitance that depends on chip architecture of the mobile device
  [28]."
- **Package supporting claims as lemmas** with the proof offloaded: "Lemma 1:
  Given the computation offloading decision c_j ∈ B and the allocated energy
  units e_j > 0 at a decision epoch j, the optimal transmission policy achieving
  the minimum transmission time is a policy with which the rate of transmitting
  task input data remains a constant. Proof: The proof is given as Appendix A."
- **Declare scope boundaries.** "The focus of this paper is to optimize
  computation performance from a perspective of the MUs, while the design of
  joint … is left for our next-step investigation."

## Problem formulation section

- **Section preamble.** "In this section, we shall first formulate the problem
  of stochastic computation offloading within the MDP framework and then discuss
  the optimal solutions."
- **Metric before model.** Define the performance indicator in words before any
  equation: "The experienced delay is the key performance indicator for
  evaluating the quality of a task computing experience. The delay of a
  computation task is defined as the period of time from when the task arrives
  to the computation task queue to when the task is successfully removed from
  the task queue."
- **Build the objective piece by piece.** Derive each cost/utility component
  separately (execution delay, queueing delay, drops, penalty, payment), then
  combine: "In line with the discussions, we define an immediate utility at
  epoch j to quantify the task computation experience for the MU", with the
  where-clause explaining the weights "combine different types of function with
  different units into a universal utility function."
- **Formal environments.** Use named, numbered statements:
  "Definition 1 (Joint Task Offloading and Energy Allocation Control Policy): A
  stationary … control policy Φ is defined as a mapping: Φ : X → Y. More
  specifically, …" and "Problem 1: The MU aims to design an optimal stationary
  control policy Φ∗ … which can be formally formulated as in the following:".
- **Remarks carry the discussion.** "Remark 2: The traditional solutions to (8)
  are based on the value iteration or the policy iteration [23], which need
  complete knowledge of …" / "Remark 3: From (11), we can find that the standard
  Q-learning rule suffers from poor scalability."
- **Motivate with concrete numbers.** Quantify the blow-up, don't just claim it:
  "Suppose there is an MEC system with six BSs … If we set q(t)_max = q(e)_max =
  4, the MU has to update in total X · Y = 2.44944 · 10^8 Q-function values
  during the learning process, which is impossible for the Q-learning process to
  converge within limited number of decision epoches."
- **End with a bridge sentence.** "The next section thereby focuses on
  developing practically feasible and computationally efficient algorithms to
  approach the optimal control policy."

## Algorithm section

- **Plan sentence opener.** "In this section, we proceed to approach the optimal
  control policy by developing practically feasible algorithms based on recent
  advances in deep reinforcement learning and a linear Q-function decomposition
  technique."
- **Credit the inspiration, then specialize.** "Inspired by the success of
  modeling an optimal state-action Q-function with a deep neural network [25],
  we adopt a double DQN to address the massive network state space X [26].
  Specifically, the Q-function expressed as in (9) is approximated by …".
- **Numbered sub-subsections that argue.** "1) Linear Q-Function Decomposition:
  It can be found that the utility function in (6) is of an additive structure,
  which motivates us to linearly decompose the state-action Q-function …".
- **Theorems assert, appendices prove.** "Theorem 1: The linear Q-function
  decomposition approach as in (14) asserts the optimal computation offloading
  performance. Proof: The proof is given in Appendix C."
- **Forward-reference the payoff.** "We will see in Theorem 1 that the linear
  Q-function decomposition technique achieves the optimal solution to
  problem 1."
- **Emphasize subtle points.** "We emphasize that the optimal joint control
  action in (15) of an agent k across the time horizon should reflect the
  optimal control policy implemented by the MU. In other words, …".
- **Algorithm floats** with `input` / `initialize` / `repeat` / `until` /
  `return`, each step a full English sentence, and anchored from the text:
  "Algorithm 1 summarizes the implementation of the online DARLING algorithm by
  the MU for stochastic computation offloading in our considered MEC system."

## Numerical experiments section

- **Preamble names the algorithms.** "In this section, we proceed to evaluate
  the stochastic computation offloading performance achieved from our derived
  online learning algorithms, namely, DARLING and Deep-SARL."
- **"A. General Setup".** "Throughout the experiments, we suppose there are
  B = 6 BSs in the system connecting the MU with the MEC server. The channel
  gain states … are from a common finite set {−11.23, −9.37, −7.8, −6.3, −4.68,
  −2.08} (dB) …". Overflow parameters go to a table: "Other parameter values
  used in experiments are listed in Table I." Justify design choices by
  citation: "Based on the works [39] and [40], we use a single hidden layer
  consisting of 200 neurons … and select tanh as the activation function [42]
  and Adam as the optimizer."
- **Baselines as a formal numbered list.** "For the purpose of performance
  comparisons, we simulate three baselines as follows. 1) Mobile Execution: …
  2) Server Execution: According to Lemma 2, … 3) Greedy Execution: …" — each
  baseline fully specified, citing earlier lemmas where they apply.
- **Numbered experiments, each with a goal statement.** "1) Experiment
  1—Convergence Performance: Our goal in this experiment is to validate the
  convergence property of our proposed algorithms …". "2) Experiment
  2—Performance Under Various λ(t): In this experiment, we try to demonstrate
  the average computation offloading performance per epoch in terms of …".
- **Walk the figure explicitly.** "The results are exhibited in Fig. 5.
  Fig. 5(a) illustrates the average utility performance … Fig. 5(b)–(f)
  illustrates the average task execution delay, …".
- **Observation language.** "From Fig. 5, it can be observed that both the
  proposed schemes achieve a significant gain in average utility." / "Similar
  observations can be made from the curves in other plots, though …" / "We can
  clearly see from Fig. 6 that as the available energy units increase, the
  overall computation offloading performance improves."
- **Explain mechanisms, admit anomalies.** "This can be explained by the reason
  that with the network settings by increasing the task arrival probability in
  this experiment, more tasks are scheduled for execution at the MEC server
  …". Chain causes: "As the computation task arrival probability increases, the
  average utility performances decrease due to the increases in … Since there
  are not enough energy units …, only a portion of the queued energy units are
  allocated …, hence leading to more queued tasks, i.e., an increased average
  task queueing delay."

## Conclusion

One dense paragraph, no bullets: "In this paper, we put our emphasis to
investigate the design of a stochastic computation offloading policy for a
representative MU in an ultradense sliced RAN by taking into account the
dynamics generated from …". Then restate problem + methods ("The problem of
stochastic computation offloading is formulated as an MDP, for which we propose
two double DQN-based online strategic computation offloading algorithms,
namely, DARLING and Deep-SARL."), the key properties ("Both learning algorithms
survive the curse of high dimensionality in state space and need no a priori
information of dynamics statistics."), and the experimental verdict ("We find
from numerical experiments that compared to three baselines, our derived
algorithms can achieve much better long-term utility performance, which
indicates an optimal tradeoff among …"). End on the comparative edge:
"Moreover, the Deep-SARL algorithm outperforms the DARLING algorithm by taking
the advantage of the additive utility function structure."

## Appendix proofs

Proofs are prose arguments around one displayed deduction: "Suppose there
exists a new transmission policy with which the MU changes its transmission rate
… Consider using r̄_j as the only transmission rate during the whole period of
task input data transmission, we construct the deduction as in (19) …, where the
inequality originates from the concavity of a logarithmic function. From (19),
we can find that … This completes the proof."

## Language micro-patterns

- Formal "shall" for intent: "we shall consider in this paper", "we shall first
  formulate".
- Present tense throughout; clarifiers: "namely,", "that is,", "i.e.,", "In
  other words,".
- Impersonal observation frames: "It can be found that …", "It can be observed
  that …", "it is easy to see that …", "It has been proven that if: 1) …; 2)
  …; and 3) …, the Q-learning process converges".
- Balanced trade-offs: "which on one hand achieves … but, on the other hand,
  makes …".
- Citations as sentence subjects ("Mao et al. [18] investigated …") for close
  related work; bracket citations at statement ends ([28]) for supporting facts;
  ranges for batch indictments ([13]–[16]).
- Hyphenated compound modifiers: "a double deep Q-network (DQN)-based strategic
  computation offloading algorithm", "a finite-state discrete-time Markov
  chain".
- Connectors: "Nevertheless,", "Moreover,", "Specifically,", "In this
  context,", "Consequently,", "Hence,", "Thus,", "Therefore,".

## Quick reference

| Situation | Template phrase |
|---|---|
| Abstract motivation | "To improve …, X is a promising paradigm by providing …" |
| Abstract challenge | "Nevertheless, the design of … remains challenging. Specifically, …" |
| Abstract scope | "This paper considers …, where …" |
| Abstract modeling | "The problem of … is modeled as a Markov decision process, where our objective is to …" |
| Intro gap indictment | "The … designs in previous works […] are mostly based on … and fail to …" |
| Contributions | "The main contributions in this paper are fourfold." |
| Novelty claim | "To the best knowledge of the authors, this is the first work to …" |
| System model opening | "As illustrated in Fig. 1, we shall consider in this paper …" |
| Introducing notation | "Let W (in Hz) denote …" / "We denote … as …, that is, …" |
| Stating assumptions | "This paper assumes that …" |
| Lemma/Theorem proof | "Proof: The proof is given in Appendix A." |
| Complexity motivation | "Suppose there is …, the MU has to update in total … values, which is impossible for …" |
| Section bridge | "The next section thereby focuses on …" |
| Algorithm inspiration | "Inspired by the success of … [25], we adopt … Specifically, …" |
| Experiment goal | "Our goal in this experiment is to validate …" |
| Figure walkthrough | "The results are exhibited in Fig. 5. Fig. 5(a) illustrates …" |
| Observation | "From Fig. 5, it can be observed that …" |
| Anomaly explanation | "This can be explained by the reason that …" |
| Conclusion opening | "In this paper, we put our emphasis to investigate …" |
| Proof closing | "This completes the proof." |
