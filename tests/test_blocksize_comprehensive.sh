#!/bin/bash
set -e

# Activate virtual environment
source .venv/bin/activate

TEST_DIR="tests/test_output"
DATA_DIR="tests/sample_data/benchmark-truenas-16k"

echo "========================================="
echo "Comprehensive Block Size Graphing Tests"
echo "========================================="
echo ""

# Test 1: randread with iodepth=1, numjobs=1
echo "Test 1: randread, iodepth=1, numjobs=1, block sizes 4k 16k 128k 1M"
python3 -m fio_plot -i "$DATA_DIR" -T "Randread Test (iod=1, nj=1)" \
    -B -r randread -d 1 -n 1 -b 4k 16k 128k 1M \
    -o "$TEST_DIR/test_randread_d1_n1.png" 2>&1 | grep -v "UserWarning" | grep "Saving"

# Test 2: randread with iodepth=16, numjobs=2
echo "Test 2: randread, iodepth=16, numjobs=2, auto-detect block sizes"
python3 -m fio_plot -i "$DATA_DIR" -T "Randread Test (iod=16, nj=2)" \
    -B -r randread -d 16 -n 2 \
    -o "$TEST_DIR/test_randread_d16_n2.png" 2>&1 | grep -v "UserWarning" | grep "Saving"

# Test 3: read mode with iodepth=1, numjobs=1
echo "Test 3: read, iodepth=1, numjobs=1"
python3 -m fio_plot -i "$DATA_DIR" -T "Read Test (iod=1, nj=1)" \
    -B -r read -d 1 -n 1 -b 4k 16k 128k 1M \
    -o "$TEST_DIR/test_read_d1_n1.png" 2>&1 | grep -v "UserWarning" | grep "Saving"

# Test 4: write mode with iodepth=2, numjobs=1
echo "Test 4: write, iodepth=2, numjobs=1"
python3 -m fio_plot -i "$DATA_DIR" -T "Write Test (iod=2, nj=1)" \
    -B -r write -d 2 -n 1 -b 4k 16k 128k 1M \
    -o "$TEST_DIR/test_write_d2_n1.png" 2>&1 | grep -v "UserWarning" | grep "Saving"

# Test 5: randread with different iodepth (8) and numjobs (4)
echo "Test 5: randread, iodepth=8, numjobs=4"
python3 -m fio_plot -i "$DATA_DIR" -T "Randread Test (iod=8, nj=4)" \
    -B -r randread -d 8 -n 4 -b 4k 16k 128k \
    -o "$TEST_DIR/test_randread_d8_n4.png" 2>&1 | grep -v "UserWarning" | grep "Saving"

# Test 6: randread with high iodepth and numjobs
echo "Test 6: randread, iodepth=32, numjobs=8"
python3 -m fio_plot -i "$DATA_DIR" -T "Randread Test (iod=32, nj=8)" \
    -B -r randread -d 32 -n 8 -b 4k 16k 128k 1M \
    -o "$TEST_DIR/test_randread_d32_n8.png" 2>&1 | grep -v "UserWarning" | grep "Saving"

echo ""
echo "========================================="
echo "All tests completed successfully!"
echo "========================================="
echo ""
ls -lh "$TEST_DIR"/*.png | tail -10
