# Sudoku

[![MATLAB Tests](https://github.com/GHN082125/Sudoku/actions/workflows/matlab.yml/badge.svg)](https://github.com/GHN082125/Sudoku/actions/workflows/matlab.yml)
![MATLAB](https://img.shields.io/badge/MATLAB-R2026b-orange)
![Campaign](https://img.shields.io/badge/Campaign-20%20Levels-blue)
![License](https://img.shields.io/badge/License-All%20Rights%20Reserved-lightgrey)

An interactive Sudoku game developed entirely in MATLAB, featuring
procedural puzzle generation, logical difficulty classification,
a progressive 20-level campaign and animated solution revelation.

<p align="center">
    <img src="docs/screenshots/gameplay.png"
         alt="Sudoku gameplay"
         width="450">
</p>

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Screenshots](#screenshots)
- [Getting Started](#getting-started)
- [How to Play](#how-to-play)
- [Algorithms](#algorithms)
- [Performance](#performance)
- [Project Structure](#project-structure)
- [Testing](#testing)
- [Known Limitations](#known-limitations)
- [Changelog](#changelog)
- [Technologies](#technologies)
- [Author](#author)
- [Copyright](#copyright)

## Overview

Sudoku is a desktop puzzle game that explores constraint satisfaction,
recursive backtracking, logical deduction, procedural generation and
graphical user interface development.

The application combines dynamically generated puzzles with a
validated campaign database to provide four difficulty categories.
Each puzzle has exactly one valid solution.

The project also includes automated unit tests, performance benchmarks
and code quality analysis.

## Features

- Interactive 9 × 9 Sudoku board
- Progressive campaign containing 20 levels
- Four difficulty categories
- Procedural puzzle generation
- Unique solution verification
- Logic-based difficulty classification
- Real-time input validation
- Automatic cell and digit highlighting
- Three-mistake limit per attempt
- Animated solution reveal following defeat
- Keyboard and mouse controls
- Responsive graphical user interface
- Campaign completion screen

## Screenshots

### Main menu and instructions

| Main menu | Instructions |
|:---:|:---:|
| ![Main menu](docs/screenshots/mainMenu.png) | ![Instructions](docs/screenshots/instructions.png) |

### Gameplay and input validation

| Gameplay | Incorrect entry |
|:---:|:---:|
| ![Gameplay](docs/screenshots/gameplay.png) | ![Incorrect entry](docs/screenshots/incorrectDigit.png) |

### Solution reveal and campaign completion

| Game over | Campaign completed |
|:---:|:---:|
| ![Game over](docs/screenshots/gameOver.png) | ![Campaign completed](docs/screenshots/campaignCompleted.png) |

### Level completion and responsive layout

![Level completed](docs/screenshots/levelCompleted.png)

## Getting Started

### Requirements

- MATLAB

No additional MATLAB toolboxes are required to play the game from
the source code.

### Installation

Clone the repository.

```bash
git clone https://github.com/GHN082125/Sudoku.git
```

Alternatively, download and extract the repository as a ZIP archive.

Open MATLAB and navigate to the project root directory.

Run the application.

```matlab
main
```

Select **Play** to begin the campaign.

## How to Play

Fill every empty cell with a digit from 1 to 9 while satisfying
the following constraints.

1. Each row contains every digit exactly once.
2. Each column contains every digit exactly once.
3. Each 3 × 3 box contains every digit exactly once.
4. Original clues cannot be modified.

### Campaign

The campaign consists of 20 sequential levels.

| Levels | Difficulty |
|:---:|:---|
| 1–5 | Easy |
| 6–10 | Medium |
| 11–15 | Hard |
| 16–20 | Extreme |

Complete the current puzzle to advance to the next level.

Completing all 20 levels finishes the campaign.

### Mistakes and retries

Each attempt permits up to three mistakes.

Incorrect entries are highlighted in red. After the third mistake,
the game reveals the complete solution through a short animation.

Select **Try Again** to attempt another puzzle at the same level.

The mistake counter resets at the beginning of each attempt.

Campaign progress is maintained only during the current game session.
Returning to the main menu or closing the application ends the campaign.

### Controls

| Input | Action |
|:---|:---|
| Mouse click | Select a cell or activate a button |
| Arrow keys | Move the selection |
| W, A, S, D | Move the selection |
| 1–9 | Enter a digit |
| Backspace, Delete or 0 | Clear the selected cell |
| Escape | Return to the main menu |

### Colour scheme

| Colour | Meaning |
|:---|:---|
| Navy | Original clue |
| Blue | Correct player entry |
| Red | Incorrect entry or corrected mistake during solution revelation |
| Italic green | Solution digit revealed in a previously empty cell |
| Light blue background | Related cells |
| Darker blue background | Selected cell |

## Algorithms

### Sudoku solving

The solving engine uses recursive backtracking combined with the
Minimum Remaining Values (MRV) heuristic.

At each recursive step, the solver selects an empty cell with the
fewest available candidates. This reduces the immediate branching
factor and helps detect contradictions early.

The search engine supports solution finding, randomised board
generation and solution counting.

### Puzzle generation

Puzzle generation begins with a completed Sudoku board constructed
through randomised backtracking.

Clues are removed incrementally while verifying that the puzzle
retains exactly one solution.

The resulting puzzle is evaluated by a logical solver to determine
its difficulty.

### Difficulty classification

The logical solver implements the following deduction techniques.

- Naked singles
- Hidden singles
- Locked candidates
- Naked pairs
- Hidden pairs
- X-Wing

Difficulty is determined according to the implemented logical
solving model.

### Hybrid generation

The application supports three puzzle sources.

1. Dynamically generated puzzles.
2. Randomised transformations of validated campaign puzzles.
3. Stored campaign puzzles used as a final fallback.

This approach limits repeated generation attempts while maintaining
the requested difficulty category.

### Candidate representation

Candidates are represented using a 9 × 9 × 9 logical array.

The first two dimensions identify the cell, and the third dimension
represents the possible digits.

Vectorised candidate construction and incremental candidate updates
reduce repeated constraint calculations.

Further mathematical and implementation details are available in
the [algorithm documentation](docs/algorithms.md).

## Performance

Puzzle generation was evaluated using a reproducible benchmark
covering all 20 campaign levels.

### Experimental methodology

| Parameter | Value |
|:---|:---|
| Campaign levels | 20 |
| Difficulty categories | 4 |
| Repetitions per level | 5 |
| Measurements per implementation | 100 |
| Total measurements | 300 |
| Random number generator | Mersenne Twister |
| Initial random seed | 82125 |

The generator is warmed up before collecting measurements.

Each implementation is evaluated using the same sequence of
campaign levels and random seeds. Only puzzle generation is timed.

The reported measurements include both fresh puzzle generation
and fallback operations.

### Mean generation time

| Difficulty | Original (s) | Vectorised (s) | Final (s) |
|:---|---:|---:|---:|
| Easy | 0.0748 | 0.0319 | 0.0310 |
| Medium | 0.3895 | 0.1435 | 0.1511 |
| Hard | 1.9383 | 0.4845 | 0.5002 |
| Extreme | 2.2485 | 0.5713 | 0.6164 |
| **Overall** | **1.1628** | **0.3078** | **0.3247** |

The final implementation achieved a **72.08% reduction** in mean
generation time compared with the original implementation,
corresponding to an overall speedup of approximately **3.58×**.

The vectorised implementation achieved the lowest overall mean
generation time in the recorded benchmark.

### Puzzle generation sources

The following distribution was observed in the final benchmark.

| Difficulty | Generated | Randomised | Campaign |
|:---|---:|---:|---:|
| Easy | 100% | 0% | 0% |
| Medium | 88% | 12% | 0% |
| Hard | 56% | 44% | 0% |
| Extreme | 0% | 100% | 0% |
| **Overall** | **61%** | **39%** | **0%** |

Fresh puzzle generation becomes less successful at higher difficulty
categories under the configured attempt limits.

The hybrid generation strategy provides a fallback through
Sudoku-preserving transformations of validated campaign puzzles.

These percentages describe the recorded benchmark and may vary
between generation runs.

### Benchmark results

![Sudoku generation performance](docs/performance/incrementalPerformance.png)

Performance depends on hardware, MATLAB version and puzzle generation
conditions.

The complete measurements, summaries and visualisations are available
in the [performance directory](docs/performance).

## Project Structure

```text
Sudoku/
├── benchmarks/          Performance benchmarking utilities
├── data/                Validated campaign puzzles
├── docs/                Technical documentation
│   ├── performance/     Benchmark results
│   └── screenshots/     Application screenshots
├── src/
│   ├── campaign/        Campaign management and level generation
│   ├── difficulty/      Logical solving and difficulty evaluation
│   ├── gameplay/        Game state and player interactions
│   ├── generator/       Puzzle and solution generation
│   ├── solver/          Constraint validation and backtracking
│   └── ui/              Graphical user interface
├── tests/               Automated tests and interface previews
├── main.m               Application entry point
├── runTests.m           Automated test runner
└── README.md
```

## Testing

### Continuous integration

The project uses GitHub Actions to automatically execute the
MATLAB test suite on pushes to the main branch and pull requests.

The automated workflow runs MATLAB R2026b in a clean Linux
environment.

The test suite covers individual components and complete campaign
gameplay sequences, including level progression, defeat, retries
and campaign completion.

The workflow configuration is available in
[matlab.yml](.github/workflows/matlab.yml).

### Running tests locally

The project uses the MATLAB unit testing framework.

Run the complete test suite from the project root.

```matlab
runTests
```

The automated tests cover the following areas.

- Board validation
- Candidate calculation
- Recursive solving
- Solution uniqueness
- Puzzle generation
- Logical deduction
- Difficulty classification
- Campaign integrity
- Gameplay state transitions
- Level progression
- Solution revelation
- Interface layout
- Candidate optimisation

### Code quality analysis

```matlab
addpath(fullfile(pwd, 'tests'));

checkCodeQuality
```

### Performance benchmarking

```matlab
addpath(genpath(fullfile(pwd, 'src')));
addpath(fullfile(pwd, 'benchmarks'));

measurements = benchmarkGeneration(5);

summary = summariseBenchmark(measurements);

plotBenchmark(measurements, summary);
```

## Known Limitations

- Campaign progress is maintained only during the current game session.
- Running the source code requires MATLAB.
- Difficulty classifications depend on the implemented logical solving
  techniques and their application order.
- Puzzle generation uses bounded attempts and may fall back to
  transformed campaign puzzles.
- Randomised transformations preserve the underlying mathematical
  structure of their source puzzles.
- Puzzle generation guarantees solution uniqueness but does not
  guarantee the minimum possible number of clues.
- Performance measurements depend on the execution environment.

## Changelog

See the [changelog](CHANGELOG.md) for version history and updates.

## Technologies

- MATLAB
- MATLAB Graphics
- MATLAB Unit Testing Framework
- Git
- GitHub

## Author

**Gia Huy Nguyen**

[GitHub](https://github.com/GHN082125)

## Copyright

Copyright © 2026 Gia Huy Nguyen. All rights reserved.

This project is publicly available for educational demonstration,
technical evaluation and portfolio purposes.

No permission is granted to reuse, modify, redistribute or incorporate
the source code into other projects without prior written permission
from the author, except as permitted by applicable law or GitHub's
Terms of Service.

You may download and run the application for personal evaluation.