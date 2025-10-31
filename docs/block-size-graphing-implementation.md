# Block Size Graphing Implementation Plan

## Overview
Add support for graphing FIO benchmark results as a function of block size, complementing the existing iodepth and numjobs graphing capabilities.

## Objectives
Enable visualization of storage performance across different block sizes to help users optimize storage configurations and understand block size impact on IOPs and latency.

## Current State Analysis

### Existing Graph Types
- **2D Bar Chart (iodepth)**: `-l` flag - IOPs/latency across queue depths
- **2D Bar Chart (numjobs)**: `-N` flag - IOPs/latency across job counts
- **3D Bar Chart**: `-L` flag - iodepth × numjobs vs. IOPs or latency
- **Comparison Chart**: `-C` flag - compares different benchmark runs
- **Line Chart**: `-g` flag - time-series from FIO log files
- **Histogram**: `-H` flag - latency distribution

### Block Size in Current Implementation
- **Already tracked**: Extracted from FIO JSON via `record["job options"]["bs"]`
- **Currently used for**:
  - Graph titles/subtitles: `bs=data["bs"][0]`
  - Directory structure: `device/4k/`, `device/8k/`
- **Not used for**: X-axis plotting or multi-block-size analysis

### Data Flow Architecture
```
bench-fio → FIO execution → JSON/log files in directory structure
    └─> output_dir/device/blocksize/rwmode-iodepth-X-numjobs-Y.json

fio-plot → parse directory → extract data → filter → graph
    └─> routing_dict[graphtype] → get_data() → chart_function()
```

## Implementation Plan

### Phase 1: Data Infrastructure (Foundation)
**Goal**: Establish block size as a first-class parameter in the graphing system

#### 1.1 Update Default Settings (`fio_plot/fiolib/defaultsettings.py`)
```python
# Add to get_default_settings():
settings["block_size"] = None  # Will hold list like ['4k', '8k', '16k']
```

#### 1.2 Add Command-Line Arguments (`fio_plot/fiolib/argparsing.py`)
```python
# Add new mutually exclusive graph type option:
exclusive_group.add_argument(
    "-B",
    "--bargraph2d-bs",
    action="store_true",
    help="Generates a 2D barchart of IOPs and latency for all block sizes "
         "given a particular iodepth and numjobs value.",
)

# Add block size parameter (similar to existing -d and -n):
ag.add_argument(
    "-b",
    "--block-size",
    nargs="+",
    help="The block size(s) to graph. You can specify multiple values separated "
         "by spaces (e.g., 4k 8k 16k 32k).",
    default=None,
    type=str,
)
```

**Note**: The existing `-b` short form is used for `--block-size` in bench-fio but not in fio-plot, so we can use it safely.

#### 1.3 Update Graph Type Detection (`fio_plot/fiolib/defaultsettings.py`)
```python
def get_graphtype(settings):
    graphtypes = ('bargraph3d', 'bargraph2d_qd', 'bargraph2d_nj',
                  'bargraph2d_bs', 'histogram', 'loggraph', 'compare_graph')
    # ... existing logic
```

#### 1.4 Add Routing Entry (`fio_plot/fiolib/getdata.py`)
```python
"bargraph2d_bs": {
    "function": bar2d.chart_2dbarchart_blocksize,
    "get_data": get_json_data,
    "iodepth_default": [1],
    "numjobs_default": [1],
    "query": "bs",
    "label": "Block Size",
},
```

#### 1.5 Update Data Extraction (`fio_plot/fiolib/shared_chart.py`)
- Create `get_record_set_bs()` function
- Handle block size iteration instead of iodepth/numjobs
- Implement block size sorting (natural sort: 4k < 8k < 16k < 1m)

### Phase 2: 2D Block Size Bar Chart
**Goal**: Implement `-B` flag for 2D bar charts with block size on X-axis

#### 2.1 New Charting Function (`fio_plot/fiolib/bar2d.py`)
```python
def chart_2dbarchart_blocksize(settings, dataset):
    """
    This function draws iops/latency bars for different block sizes
    with fixed iodepth and numjobs values.
    """
    # Implementation similar to chart_2dbarchart_jsonlogdata
    # but iterates over block sizes instead of iodepth/numjobs
```

#### 2.2 Block Size Parsing Utilities (`fio_plot/fiolib/supporting.py`)
```python
def parse_block_size(bs_string):
    """Convert block size string like '4k' to numeric value for sorting."""
    # Handle: k, K, m, M, g, G suffixes

def sort_block_sizes(bs_list):
    """Natural sort of block sizes: ['4k', '8k', '16k', '1m']"""
    # Use parse_block_size for comparison
```

#### 2.3 Data Filtering Updates
- Modify `get_record_set()` to support block size as query parameter
- Ensure dataset filtering works with `settings["query"] == "bs"`

### Phase 3: 3D Block Size Graph (Block Size × IOdepth)
**Goal**: Implement 3D visualization with block size and iodepth on X/Y axes

#### 3.1 Add Command-Line Argument
```python
exclusive_group.add_argument(
    "-Z",
    "--bargraph3d-bs",
    action="store_true",
    help="Generates a 3D chart with block size and iodepth on x/y axes "
         "and IOPs or latency on the z-axis (fixed numjobs).",
)
```

#### 3.2 Add Routing Entry
```python
"bargraph3d_bs": {
    "function": bar3d.plot_3d_blocksize,
    "get_data": get_json_data,
    "iodepth_default": [1, 2, 4, 8, 16, 32, 64],
    "numjobs_default": [1],
    "query": None,
    "label": None,
},
```

#### 3.3 New 3D Plotting Function (`fio_plot/fiolib/bar3d.py`)
```python
def plot_3d_blocksize(settings, dataset):
    """
    3D bar chart with block size on one axis and iodepth on the other.
    Z-axis shows IOPs or latency metric.
    Fixed numjobs value.
    """
```

#### 3.4 3D Data Extraction
- Create `get_record_set_3d_bs()` in `shared_chart.py`
- Iterate over block_sizes × iodepths matrix
- Fixed numjobs value from settings

### Phase 4: Support Infrastructure

#### 4.1 INI File Support (`fio_plot/fiolib/iniparsing.py`)
```ini
[graphtype]
graphtype = bargraph2d_bs

[settings]
block_size = 4k,8k,16k,32k
iodepth = 8
numjobs = 1
```

#### 4.2 Data Import Verification
- Verify `dataimport.py`: Block size already extracted from directory structure
- Verify `jsonimport.py`: Block size already in `job["job options"]["bs"]`
- No changes needed - infrastructure already supports it

#### 4.3 File Naming Convention
**Current**: `{rw}-iodepth-{depth}-numjobs-{jobs}_{type}.{id}.log`
**Block size encoded in**: Directory structure (`/device/4k/`, `/device/8k/`)

**Decision**: Keep existing convention - no changes needed
- bench-fio already creates block size directories
- fio-plot already reads from directory structure
- This is the correct separation of concerns

### Phase 5: Testing & Documentation

#### 5.1 Test Cases (`tests/test_blocksize.py`)
```python
class TestBlockSizeGraphing(unittest.TestCase):
    def test_parse_block_size(self):
        # Test: 4k < 8k < 16k < 1m

    def test_sort_block_sizes(self):
        # Test natural sorting

    def test_generate_2d_blocksize_chart(self):
        # Integration test with sample data

    def test_generate_3d_blocksize_chart(self):
        # Integration test for 3D
```

#### 5.2 Documentation Updates
- **README.md**: Add examples of new graph types with screenshots
- **CLAUDE.md**: Document new functionality and architecture
- **This file**: Keep as implementation reference

#### 5.3 Example Commands
```bash
# 2D block size chart (fixed iodepth=8, numjobs=1)
fio-plot -i benchmark_data/ -T "Performance by Block Size" \
    -B -r randread -d 8 -n 1 -b 4k 8k 16k 32k 64k

# 3D chart: block size × iodepth (fixed numjobs=1)
fio-plot -i benchmark_data/ -T "3D Performance Analysis" \
    -Z -r randread -n 1 -b 4k 8k 16k 32k -d 1 2 4 8 16 32 -t iops

# Using INI file
fio-plot /path/to/blocksize-config.ini
```

## Implementation Order

### Milestone 1: Foundation (Phase 1)
- [ ] Update `defaultsettings.py` - add block_size setting
- [ ] Update `argparsing.py` - add -B flag and -b parameter
- [ ] Update `getdata.py` - add routing for bargraph2d_bs
- [ ] Add block size sorting utilities to `supporting.py`
- [ ] Test: Verify command-line parsing works

### Milestone 2: 2D Graph (Phase 2)
- [ ] Create `get_record_set_bs()` in `shared_chart.py`
- [ ] Implement `chart_2dbarchart_blocksize()` in `bar2d.py`
- [ ] Test: Generate 2D block size charts from sample data
- [ ] Verify labels, legends, and formatting

### Milestone 3: 3D Graph (Phase 3)
- [ ] Add -Z flag to `argparsing.py`
- [ ] Add routing for bargraph3d_bs in `getdata.py`
- [ ] Create `get_record_set_3d_bs()` in `shared_chart.py`
- [ ] Implement `plot_3d_blocksize()` in `bar3d.py`
- [ ] Test: Generate 3D charts from sample data

### Milestone 4: Polish (Phase 4 & 5)
- [ ] Add INI file support for block size parameters
- [ ] Create comprehensive test suite
- [ ] Update all documentation
- [ ] Create example images for README
- [ ] Update CLAUDE.md

## Technical Considerations

### Block Size Sorting
Block sizes like "4k", "16k", "1m" need natural sorting:
```python
def parse_block_size(bs):
    """Convert '4k' -> 4096, '1m' -> 1048576"""
    multipliers = {'k': 1024, 'm': 1024**2, 'g': 1024**3}
    match = re.match(r'(\d+)([kmg]?)', bs.lower())
    value = int(match.group(1))
    suffix = match.group(2) if match.group(2) else ''
    return value * multipliers.get(suffix, 1)
```

### Data Structure Consistency
Block size data already flows through the entire pipeline:
1. FIO JSON: `job_options["bs"]` → string like "4k"
2. Parsing: `jsonparsing_support.py` → stored in `data["bs"]`
3. Graphing: Available in `data["bs"]` array

No structural changes needed - just new iteration logic.

### Backward Compatibility
- All existing graph types remain unchanged
- New flags (-B, -Z) are mutually exclusive with existing flags
- Existing test cases must pass unchanged
- No changes to file formats or naming conventions

### Error Handling
- Validate block size format (e.g., "4k", "16K", "1m")
- Handle missing block size data in JSON
- Clear error messages when block sizes don't match data
- Validate at least one block size specified for -B/-Z flags

## User Preferences (From Discussion)

1. ✅ **Start with 2D bar graphs** to confirm functionality
2. ✅ **Then complete 3D graphs** with block size × iodepth
3. ✅ **Users specify block sizes** during graph creation (not auto-detect)
4. ✅ **Works with existing benchmark data** - no bench-fio changes needed
5. ✅ **Unified conventions** - keep existing file naming (block size in directory structure)

## Future Enhancements (Out of Scope)

- Auto-detection of available block sizes from data
- Block size × numjobs 3D graph (lower priority)

## Success Criteria

- [ ] Can generate 2D bar chart with block sizes on X-axis
- [ ] Can generate 3D chart with block size × iodepth
- [ ] Command-line and INI file interfaces work correctly
- [ ] Block sizes sort naturally (4k < 8k < 16k < 1m)
- [ ] All existing tests pass unchanged
- [ ] New functionality has test coverage
- [ ] Documentation updated with examples
- [ ] Works with real benchmark data from bench-fio

## References

- Original request: "2D and 3D plots convey IOPS and latency as a function of queue depth and/or number of jobs. As I intend to run benchmarking at various block sizes, this is critical in visualizing and optimizing storage performance."
- Existing code patterns: `bar2d.py` (for 2D implementation), `bar3d.py` (for 3D implementation)
- Data flow: `getdata.py` → `shared_chart.py` → `bar2d.py`/`bar3d.py`
