# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

fio-plot is a Python-based tool for generating charts and graphs from FIO (Flexible I/O Tester) storage benchmark data. The project consists of two main components:

1. **fio-plot**: Generates various chart types (2D bar charts, 3D bar charts, line graphs, histograms) from FIO JSON output and log files
2. **bench-fio**: Automates running multiple FIO benchmarks with different parameters (iodepth, numjobs, block size, etc.)

## Architecture

### Two Main Packages

**fio_plot/** - The charting/graphing tool
- Entry point: `fio_plot/__init__.py` (main() function)
- Core library: `fio_plot/fiolib/` contains all chart generation logic
- Key modules:
  - `argparsing.py`: Command-line argument parsing
  - `iniparsing.py`: INI configuration file parsing
  - `getdata.py`: Data routing and retrieval logic
  - `bar2d.py`, `bar3d.py`, `graph2d.py`, `barhistogram.py`, `tables.py`: Different chart types
  - `jsonparsing.py`, `jsonimport.py`: JSON data parsing
  - `dataimport.py`: Log file (CSV) data import
  - `shared_chart.py`: Common chart rendering functionality

**bench_fio/** - The benchmarking automation tool
- Entry point: `bench_fio/__init__.py` (main() function)
- Core library: `bench_fio/benchlib/` contains benchmark orchestration
- Key modules:
  - `argparsing.py`: Command-line argument parsing
  - `parseini.py`: INI configuration file parsing
  - `runfio.py`: Executes FIO benchmarks
  - `generatefio.py`: Generates FIO job files
  - `supporting.py`: Generates test parameter combinations
  - `display.py`: Progress bar and status display
  - `network.py`: FIO client/server support
  - `checks.py`: Validation and preflight checks

### Data Flow

1. **bench-fio workflow**: User specifies target → bench-fio generates FIO job files → runs FIO with varying parameters → outputs JSON + log files in structured directories
2. **fio-plot workflow**: User specifies input directory + chart type → fio-plot parses JSON/logs → processes data → generates PNG charts with embedded metadata

### File Naming Convention

Both tools rely on specific filename patterns for JSON and log files:
```
[rwmode]-iodepth-[iodepth]-numjobs-[numjobs]_[type].[job_id].log
```
Example: `randwrite-iodepth-8-numjobs-8_lat.1.log`

### Configuration Methods

Both tools support dual configuration:
1. Command-line arguments (traditional)
2. INI configuration files (alternative)

Users must choose one method - they cannot be mixed in a single invocation.

## Development Setup

This project uses `uv` for Python package and virtual environment management.

### Setting Up Development Environment

```bash
# Create a virtual environment with uv
uv venv

# Activate the virtual environment
source .venv/bin/activate  # Linux/macOS
# or
.venv\Scripts\activate     # Windows

# Install dependencies
uv pip install -r requirements.txt

# Install the package in editable mode for development
uv pip install -e .
```

### Installation Commands

```bash
# Install from source (production)
uv pip install .

# Install in development/editable mode
uv pip install -e .

# Install specific dependencies
uv pip install numpy matplotlib Pillow pyparsing pyan3 rich

# Sync dependencies from requirements.txt
uv pip sync requirements.txt
```

### Running Tests

```bash
# Ensure you're in the virtual environment first
source .venv/bin/activate

# Run all tests with pytest
uv run pytest tests/

# Run specific test file
uv run pytest tests/bench_fio_test.py

# Run with unittest
python3 -m unittest tests/bench_fio_test.py

# Run tests without activating venv
uv run python3 -m pytest tests/
```

### Running the Tools in Development

```bash
# After installing in editable mode with uv pip install -e .

# fio-plot with command-line args
fio-plot -i <input_dir> -T "Title" -s https://source.com -l -r randread

# fio-plot with INI config
fio-plot /path/to/config.ini

# bench-fio with command-line args
bench-fio --target /dev/sda --type device --mode randread --output results

# bench-fio with INI config
bench-fio /path/to/benchmark.ini

# Alternatively, run directly via uv without installing
uv run python3 -m fio_plot -i <input_dir> -T "Title" -l -r randread
uv run python3 -m bench_fio --target /dev/sda --type device --output results
```

### Building Distribution Package

```bash
# Build distribution with uv
uv build

# Or using setuptools
python3 setup.py sdist bdist_wheel
```

## Important Implementation Details

### Graph Type Routing

The `getdata.py` module contains a routing dictionary that maps graph types to their data retrieval and rendering functions. When adding new chart types, update this routing dictionary.

### Metadata in PNG Files

All generated PNG charts include metadata (tEXT chunks) containing the settings used to generate them. This is handled via Pillow and can be viewed with `identify -verbose filename.png`.

### FIO Client/Server Support

Both tools support FIO's client-server mechanism for distributed benchmarking:
- bench-fio: Use `--remote` flag with host list file
- fio-plot: Automatically renders by hostname, supports `--include-hosts` and `--exclude-hosts` filters

### Chart Types

- **2D Bar Chart (iodepth)**: `-l` flag - shows IOPs/latency across queue depths
- **2D Bar Chart (numjobs)**: `-N` flag - shows IOPs/latency across numjobs
- **2D Bar Chart (block size)**: `-B` flag - shows IOPs/latency across block sizes (requires `-b`, `-d`, `-n`)
- **2D Comparison Chart**: `-C` flag - compares multiple benchmark runs
- **3D Bar Chart (iodepth × numjobs)**: `-L` flag - plots iodepth and numjobs against IOPs or latency
- **3D Bar Chart (block size × iodepth)**: `-Z` flag - plots block size and iodepth against IOPs/latency/bandwidth (requires `-t`, `-b`, `-d`, `-n`)
- **Line Chart**: `-g` flag - time-series data from FIO log files
- **Histogram**: `-H` flag - latency distribution histogram

### SSD Preconditioning

bench-fio supports SSD preconditioning (`-p` flag) which overwrites the device twice before benchmarking to ensure realistic sustained performance testing.

### Steady State Feature

bench-fio supports FIO's steady state detection (`--ss` flag) which stops benchmarks automatically when performance stabilizes.

## Dependencies

- numpy: Numerical operations and data processing
- matplotlib (<=3.8): Chart generation
- Pillow: PNG metadata embedding
- pyparsing: Parsing support
- pyan3: Code analysis
- rich: Terminal formatting and progress bars

All dependencies are specified in `requirements.txt` and `setup.py`.

## Code Style Notes

- Both packages use similar structure: main entry point imports from lib directory
- Settings are handled via dictionaries that merge defaults with user-provided values
- Heavy use of list comprehensions for generating parameter combinations
- Progress display uses rich library for terminal UI in bench-fio
