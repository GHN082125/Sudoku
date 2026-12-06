# Algorithms and Implementation

This document describes the mathematical foundations, algorithms
and data structures used by the Sudoku application.

## Table of Contents

1. [Board representation](#1-board-representation)
2. [Constraint validation](#2-constraint-validation)
3. [Recursive backtracking](#3-recursive-backtracking)
4. [Solution uniqueness](#4-solution-uniqueness)
5. [Puzzle generation](#5-puzzle-generation)
6. [Logical deduction](#6-logical-deduction)
7. [Difficulty classification](#7-difficulty-classification)
8. [Hybrid puzzle generation](#8-hybrid-puzzle-generation)
9. [Candidate optimisation](#9-candidate-optimisation)
10. [Performance evaluation](#10-performance-evaluation)

## 1. Board representation

A Sudoku board is represented by a matrix

$$
B \in \{0,1,\ldots,9\}^{9\times9}.
$$

A value of zero represents an empty cell.

Let

$$
D=\{1,2,\ldots,9\}
$$

denote the set of permissible digits.

For each cell $(r,c)$, define the following sets.

- $R_r$ contains the nonzero digits in row $r$.
- $C_c$ contains the nonzero digits in column $c$.
- $Q_{r,c}$ contains the nonzero digits in the corresponding box.

The candidate set of an empty cell is

$$
A_{r,c} =
D \setminus (R_r \cup C_c \cup Q_{r,c}).
$$

Filled cells are assigned empty candidate sets.

Logical deduction may subsequently eliminate additional candidates.

## 2. Constraint validation

A valid partial board contains no repeated nonzero digits within
any row, column or box.

A completed Sudoku board must satisfy

$$
R_r=D
\qquad \forall r\in D,
$$

$$
C_c=D
\qquad \forall c\in D,
$$

and

$$
Q_{r,c}=D
\qquad \forall (r,c)\in D^2.
$$

A valid partial board may still have no solution. Establishing
solvability requires additional reasoning or search.

## 3. Recursive backtracking

The solver constructs a solution incrementally by assigning
candidate digits to empty cells.

Whenever an assignment creates a contradiction, the solver
backtracks and explores another candidate.

### Minimum Remaining Values

The solver uses the Minimum Remaining Values heuristic to determine
which cell should be processed next.

Let

$$
E=\{(r,c)\mid B_{r,c}=0\}
$$

denote the set of empty cells.

The selected cell satisfies

$$
(r^*,c^*)\in
\underset{(r,c)\in E}{\operatorname{argmin}}
\lvert A_{r,c}\rvert.
$$

This prioritises the most constrained cells.

If an empty cell has no candidates, the current branch cannot
produce a valid solution.

### Pseudocode

```text
Search(board):
    if board is complete:
        return success

    cell = select the empty cell with the fewest candidates

    if cell has no candidates:
        return failure

    for each candidate digit:
        assign the digit to the selected cell

        if Search(board) succeeds:
            return success

        undo the assignment

    return failure
```

### Complexity

Let $k$ denote the number of empty cells.

A straightforward upper bound on the number of nodes in the
search tree is

$$
O(9^k).
$$

The maximum recursion depth is $O(k)$.

The actual search space is frequently much smaller due to
constraint elimination and variable ordering.

For a standard 9 × 9 board, $k$ is bounded by 81.

## 4. Solution uniqueness

A generated puzzle must have exactly one valid solution.

Let $S(B)$ denote the number of valid solutions of a board $B$.

A puzzle is accepted only if

$$
S(B)=1.
$$

Determining uniqueness does not require enumerating every solution.

The search terminates after finding the second solution and
therefore computes

$$
\min(S(B),2).
$$

| Returned value | Interpretation |
|:---:|:---|
| 0 | No solution |
| 1 | Unique solution |
| 2 | Multiple solutions |

This early termination avoids unnecessary exploration of boards
that already have multiple solutions.

## 5. Puzzle generation

### Completed board generation

A completed board is constructed through randomised recursive
backtracking.

Randomisation is applied during cell selection and candidate
ordering to produce variation between solutions.

This procedure generates valid completed boards without requiring
a fixed cyclic construction.

### Clue removal

Starting with a completed board, the generator considers cells
in a random order.

For each selected cell, the generator performs the following steps.

1. Temporarily remove the digit.
2. Count solutions up to a limit of two.
3. Retain the removal if the solution remains unique.
4. Otherwise, restore the original digit.

### Uniqueness invariant

The initial completed board has exactly one solution.

Every accepted removal preserves this property.

Consequently, by induction, the resulting puzzle retains exactly
one solution.

The procedure does not guarantee a globally minimum number of clues.

## 6. Logical deduction

The logical solver maintains candidate sets and applies deduction
techniques to place digits or eliminate impossible candidates.

A unit refers to a row, column or 3 × 3 box.

### 6.1 Naked single

If a cell has exactly one candidate,

$$
\lvert A_{r,c}\rvert=1,
$$

the remaining candidate must occupy that cell.

### 6.2 Hidden single

Let $U$ be a unit and $d$ a digit absent from that unit.

If

$$
\left|\{(r,c)\in U\mid d\in A_{r,c}\}\right|=1,
$$

then the digit must occupy the unique candidate position.

### 6.3 Locked candidates

If every possible position of a digit within a box lies in the
same row, the digit can be eliminated from the remaining cells
of that row.

The same principle applies to columns.

The corresponding deduction can also be made when candidates
within a row or column are confined to a single box.

### 6.4 Naked pair

Suppose two distinct cells $p$ and $q$ in the same unit satisfy

$$
A_p=A_q=\{a,b\}.
$$

These cells must contain the digits $a$ and $b$ in some order.

Both digits can therefore be eliminated from every other cell
in the unit.

### 6.5 Hidden pair

Suppose two digits $a$ and $b$ can appear only in the same two
cells within a unit.

Those cells must contain $a$ and $b$.

All other candidates can therefore be removed from the two cells.

### 6.6 X-Wing

Suppose a digit $d$ can appear in exactly the same two columns
across two distinct rows.

The digit must occupy opposite corners of the resulting rectangle.

It can therefore be eliminated from the remaining cells in those
two columns.

The same reasoning applies with rows and columns exchanged.

## 7. Difficulty classification

Puzzle difficulty is determined by applying the logical solver
and recording the deduction techniques used during the solving
process.

Before classification, the puzzle is checked for validity and
solution uniqueness.

### Classification criteria

| Difficulty | Criterion |
|:---|:---|
| Easy | Solved using naked singles alone |
| Medium | Uses hidden singles without advanced candidate eliminations |
| Hard | Uses advanced candidate eliminations without X-Wing |
| Extreme | Uses at least one successful X-Wing elimination |
| Unrated | The logical solver cannot complete the puzzle |

Only puzzles classified as Easy, Medium, Hard or Extreme are
eligible for campaign generation.

### Mathematical formulation

For a given Sudoku puzzle $B$, define the following quantities.

- $h(B)$ is the number of hidden single placements.
- $e(B)$ is the number of advanced candidate eliminations.
- $x(B)$ is the number of successful X-Wing applications.
- $s(B)$ indicates whether the logical solver completes the puzzle.

The difficulty classification function is defined by

$$
D(B)=
\begin{cases}
\text{Unrated}, & s(B)=0,\\
\text{Extreme}, & s(B)=1,\ x(B)>0,\\
\text{Hard}, & s(B)=1,\ x(B)=0,\ e(B)>0,\\
\text{Medium}, & s(B)=1,\ e(B)=0,\ h(B)>0,\\
\text{Easy}, & s(B)=1,\ e(B)=0,\ h(B)=0.
\end{cases}
$$

Every successful X-Wing application removes at least one candidate.
Consequently, $x(B)>0$ implies $e(B)>0$.

### Interpretation

The classification depends on the deduction techniques available
to the solver and the order in which those techniques are applied.

Different logical solvers may assign different difficulty ratings
to the same puzzle.

The number of initial clues guides puzzle generation but does not
independently determine the final difficulty category.

## 8. Hybrid puzzle generation

Generating a puzzle with a particular difficulty can require
multiple attempts.

The application uses a hybrid generation strategy to limit the
number of attempts required during gameplay.

### Generation pipeline

```mermaid
flowchart TD
    A[Request campaign level] --> B[Determine difficulty]
    B --> C[Generate puzzle]
    C --> D{Requested difficulty?}
    D -->|Yes| H[Return puzzle]
    D -->|No| E{Attempts remaining?}
    E -->|Yes| C
    E -->|No| F[Randomise campaign puzzle]
    F --> G{Acceptable puzzle?}
    G -->|Yes| H
    G -->|No| I{Randomisation attempts remaining?}
    I -->|Yes| F
    I -->|No| J[Load original campaign puzzle]
    J --> H
```

### Campaign database

The campaign database contains 20 validated puzzles.

| Difficulty | Number of puzzles |
|:---|---:|
| Easy | 5 |
| Medium | 5 |
| Hard | 5 |
| Extreme | 5 |
| **Total** | **20** |

Sudoku-preserving transformations allow the application to produce
variations of stored puzzles while retaining their solution
structure and uniqueness.

Transformed puzzles are evaluated against the requested difficulty.

## 9. Candidate optimisation

### 9.1 Candidate matrix

Candidates are represented using a three-dimensional logical array

$$
M\in\{0,1\}^{9\times9\times9}.
$$

The entry $M_{r,c,d}$ indicates whether digit $d$ remains a
candidate for cell $(r,c)$.

The number of remaining candidates is

$$
\lvert A_{r,c}\rvert=\sum_{d=1}^{9}M_{r,c,d}.
$$

### 9.2 Vectorised candidate construction

The candidate matrix is constructed using row, column and box
occupancy information.

MATLAB array operations allow constraints for multiple cells
and digits to be evaluated simultaneously.

This representation also supports vectorised MRV selection.

### 9.3 Incremental candidate updates

Placing a digit directly affects the selected cell and its peers.

Each Sudoku cell shares its row with eight cells, its column with
eight cells and its box with eight cells.

Two row peers and two column peers also belong to the same box.

Consequently, the number of distinct peers is

$$
8+8+8-2-2=20.
$$

After placing a digit, the logical solver removes all candidates
from the filled cell and eliminates the placed digit from its peers.

Previously established logical eliminations remain preserved.

## 10. Performance evaluation

### Experimental setup

The benchmark evaluates all 20 campaign levels using five
repetitions per level.

Each implementation is evaluated over 100 puzzle requests.

### Results

| Implementation | Mean generation time (s) |
|:---|---:|
| Original | 1.1628 |
| Vectorised | 0.3078 |
| Incremental updates | 0.3247 |

### Speedup

Let $T_0$ denote the original mean generation time and $T_1$
the final mean generation time.

The measured speedup is

$$
S=\frac{T_0}{T_1}\approx3.58.
$$

The relative reduction is

$$
R=\frac{T_0-T_1}{T_0}\times100\%
\approx72.08\%.
$$

### Discussion

Vectorised candidate construction and MRV selection produced a
substantial reduction in mean generation time.

The subsequent incremental candidate update implementation
preserved logical eliminations and avoided rebuilding the complete
candidate matrix after each logical placement.

Its measured overall mean was approximately 5.49% higher than the
vectorised implementation in this benchmark.

Further repeated measurements would be required to establish
whether this difference is consistent.

Detailed measurements are available in the
[performance directory](performance).

## Related Files

- [Solver](../src/solver)
- [Puzzle generator](../src/generator)
- [Difficulty evaluator](../src/difficulty)
- [Campaign management](../src/campaign)
- [Gameplay](../src/gameplay)
- [Graphical user interface](../src/ui)
- [Automated tests](../tests)
- [Project README](../README.md)