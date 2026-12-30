ReactDP | Fig. 4a,b and Table S3 | propargyl self-reaction at 2000 K

propargyl_radical_fig4_a-b.csv gives mean populations of three- to seven-membered rings over four independent trajectories at 200,000 common time points from 0.00005 to 10 ns. Column names 3 to 7 indicate ring size. Each mean is an equally weighted arithmetic mean. The file contains unsmoothed values. In Fig. 4b, 0.015 to 0.060 ns corresponds to 15 to 60 ps.

ring_counts_50fs.csv gives the unsmoothed five- and six-membered ring counts for runs 1 to 4. Columns runX_N5 and runX_N6 give integer counts at each integration step listed in the first column. Each MD step is 0.1 fs. Multiply step by 0.0001 to obtain ps. Samples 500 steps apart are separated by 50 fs. Counts were selected at shared steps, without averaging over time bins or interpolation.

Run "python check_onsets.py" with Python 3.8 or later. Only the standard library is needed. The program checks all 200,000 mean five- and six-membered ring counts against the individual trajectories. It then reproduces onsets_2ps.csv and prints the mean and sample standard deviation of the paired differences. For each trajectory and ring size, onset is the start of the first sequence with at least one such ring at all 41 consecutive samples spanning 2 ps. This is a population criterion. It does not require an individual ring to survive for 2 ps. Pair the two times within each trajectory before averaging the four differences. All calculations use unrounded times.

For the Fig. 4b curves, run test_80ps_v2() in MATLAB in this directory. The plotting script uses a 0.8 ps robust local regression window by default. For unsmoothed data, run test_80ps_v2([], [0.015 0.060], 0). The displayed time window and plot smoothing do not enter the calculation of onset times.
