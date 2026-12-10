#!/bin/bash
# usage: ./run_all_corners.sh <tag> <sdc file>
TAG=$1
SDC=$2
OUT=sta_output/$TAG
mkdir -p $OUT
echo "corner,worst_setup,worst_hold,wns,tns" > $OUT/summary.csv
for c in tt_025C_1v80 ff_100C_1v65 ff_100C_1v95 ff_n40C_1v56 ff_n40C_1v65 ff_n40C_1v76 \
         ss_100C_1v40 ss_100C_1v60 ss_n40C_1v28 ss_n40C_1v35 ss_n40C_1v40 ss_n40C_1v44 ss_n40C_1v76; do
  echo "running $c ..."
  CORNER=$c SDC=$SDC sta -exit run_sta_corner.tcl > $OUT/$c.log 2>&1
  setup=$(grep -A1 -e '-- worst setup' $OUT/$c.log | tail -1 | awk '{print $3}')
  hold=$(grep -A1 -e '-- worst hold'  $OUT/$c.log | tail -1 | awk '{print $3}')
  wns=$(grep -A1 -e '-- wns' $OUT/$c.log | tail -1 | awk '{print $2}')
  tns=$(grep -A1 -e '-- tns' $OUT/$c.log | tail -1 | awk '{print $2}')
  echo "$c,$setup,$hold,$wns,$tns" >> $OUT/summary.csv
done
cat $OUT/summary.csv
