#!/bin/bash
set -e

# Activate virtual environment
source .venv/bin/activate

TEST_DIR="tests/test_output"
DATA_DIR="tests/sample_data/benchmark-truenas-16k"

echo "========================================="
echo "Comprehensive 3D Block Size Graphing Tests"
echo "========================================="
echo ""

# Test 1: randread with iops metric
echo "Test 1: 3D randread, iops metric, numjobs=1"
python3 -m fio_plot -i "$DATA_DIR" -T "3D: Block Size × IOdepth (randread, iops)" \
    -Z -r randread -n 1 -b 4k 16k 128k 1M -d 1 2 4 8 16 -t iops \
    -o "$TEST_DIR/test_3d_randread_iops.png" 2>&1 | grep -v "UserWarning" | grep "Saving"

# Test 2: randread with lat metric
echo "Test 2: 3D randread, lat metric, numjobs=1"
python3 -m fio_plot -i "$DATA_DIR" -T "3D: Block Size × IOdepth (randread, lat)" \
    -Z -r randread -n 1 -b 4k 16k 128k 1M -d 1 2 4 8 16 -t lat \
    -o "$TEST_DIR/test_3d_randread_lat.png" 2>&1 | grep -v "UserWarning" | grep "Saving"

# Test 3: randread with bw metric
echo "Test 3: 3D randread, bw metric, numjobs=1"
python3 -m fio_plot -i "$DATA_DIR" -T "3D: Block Size × IOdepth (randread, bw)" \
    -Z -r randread -n 1 -b 4k 16k 128k 1M -d 1 2 4 8 16 -t bw \
    -o "$TEST_DIR/test_3d_randread_bw.png" 2>&1 | grep -v "UserWarning" | grep "Saving"

# Test 4: read mode with iops
echo "Test 4: 3D read, iops metric, numjobs=1"
python3 -m fio_plot -i "$DATA_DIR" -T "3D: Block Size × IOdepth (read, iops)" \
    -Z -r read -n 1 -b 4k 16k 128k 1M -d 1 2 4 -t iops \
    -o "$TEST_DIR/test_3d_read_iops.png" 2>&1 | grep -v "UserWarning" | grep "Saving"

# Test 5: read mode with lat
echo "Test 5: 3D read, lat metric, numjobs=1"
python3 -m fio_plot -i "$DATA_DIR" -T "3D: Block Size × IOdepth (read, lat)" \
    -Z -r read -n 1 -b 4k 16k 128k 1M -d 1 2 4 -t lat \
    -o "$TEST_DIR/test_3d_read_lat.png" 2>&1 | grep -v "UserWarning" | grep "Saving"

# Test 6: write mode with iops
echo "Test 6: 3D write, iops metric, numjobs=1"
python3 -m fio_plot -i "$DATA_DIR" -T "3D: Block Size × IOdepth (write, iops)" \
    -Z -r write -n 1 -b 4k 16k 128k 1M -d 1 2 -t iops \
    -o "$TEST_DIR/test_3d_write_iops.png" 2>&1 | grep -v "UserWarning" | grep "Saving"

# Test 7: Auto-detect block sizes
echo "Test 7: 3D randread, auto-detect block sizes, iops"
python3 -m fio_plot -i "$DATA_DIR" -T "3D: Block Size × IOdepth (auto-detect)" \
    -Z -r randread -n 1 -d 1 2 4 8 -t iops \
    -o "$TEST_DIR/test_3d_randread_auto.png" 2>&1 | grep -v "UserWarning" | grep "Saving"

# Test 8: With maxdepth filter
echo "Test 8: 3D randread with maxdepth=8, iops"
python3 -m fio_plot -i "$DATA_DIR" -T "3D: Block Size × IOdepth (maxdepth=8)" \
    -Z -r randread -n 1 -b 4k 16k 128k 1M -d 1 2 4 8 16 32 -M 8 -t iops \
    -o "$TEST_DIR/test_3d_randread_maxdepth.png" 2>&1 | grep -v "UserWarning" | grep "Saving"

# Test 9: Different numjobs value
echo "Test 9: 3D randread with numjobs=2, iops"
python3 -m fio_plot -i "$DATA_DIR" -T "3D: Block Size × IOdepth (numjobs=2)" \
    -Z -r randread -n 2 -b 4k 16k 128k 1M -d 1 2 4 8 16 -t iops \
    -o "$TEST_DIR/test_3d_randread_nj2.png" 2>&1 | grep -v "UserWarning" | grep "Saving"

# Test 10: Subset of block sizes
echo "Test 10: 3D randread with subset of block sizes (4k 16k)"
python3 -m fio_plot -i "$DATA_DIR" -T "3D: Block Size × IOdepth (4k 16k only)" \
    -Z -r randread -n 1 -b 4k 16k -d 1 2 4 8 16 -t iops \
    -o "$TEST_DIR/test_3d_randread_subset.png" 2>&1 | grep -v "UserWarning" | grep "Saving"

echo ""
echo "========================================="
echo "All 3D tests completed successfully!"
echo "========================================="
echo ""
ls -lh "$TEST_DIR"/test_3d_*.png | tail -15
