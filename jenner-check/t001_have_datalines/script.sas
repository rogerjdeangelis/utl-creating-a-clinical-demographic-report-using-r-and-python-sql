/* Derived from utl-creating-a-clinical-demographic-report-using-r-and-python-sql.sas
   (lines 31-73 of the upstream script): the AGE/SEX/RACE/ARM DATALINES block that
   is the demographic input to the author's clinical N/Pct report. The upstream
   script writes this to libname sd1 ("d:/sd1") and hands it to R (proc r / sqldf)
   and Python (proc python / pandasql) to build the demographics table; this bundle
   keeps the DATA step exactly as written and swaps the external libname for WORK,
   then adds a PROC FREQ / PROC MEANS pass in plain SAS so the run produces visible
   output matching the same demographic breakdown (gender, race, age by ARM) the
   author's R/Python code computes downstream. */

options validvarname=upcase;

data have;informat
AGE 8.
SEX $2.
RACE $40.
ARM $40.
;input
AGE SEX RACE ARM @@;
cards4;
51 M Black Placebo 48 M Black Active
78 F White Active  59 F White Placebo
46 M Black Active  52 M White Placebo
52 F White Placebo 68 M Black Placebo
46 M Black Active  64 F Black Active
47 F White Placebo 58 M White Active
76 M Black Active  64 M White Placebo
58 F White Placebo 53 F Black Placebo
54 M Black Active  44 F White Active
74 F White Placebo 47 M White Placebo
46 M Black Active  69 F White Active
77 F White Active  53 M Black Placebo
83 M White Placebo 58 M White Active
46 M Black Placebo 57 F Black Placebo
57 M White Active  79 F White Active
67 M White Placebo 70 M White Placebo
59 M White Active  75 F White Active
65 M Black Placebo 65 M Black Active
54 F White Active  73 M White Active
44 F Black Placebo 70 M White Placebo
51 M White Active  69 M Black Active
71 M White Active  52 F White Placebo
85 F White Placebo 43 M Black Active
55 M Black Active  59 M White Active
46 M Black Placebo 52 M White Active
58 F White Active  46 F White Placebo
62 M White Active  84 F Black Placebo
48 M Black Placebo 75 M White Placebo
55 M Black Active  74 M Black Active
60 M White Placebo 76 F White Placebo
;;;;
run;

/* Same demographic cells the author's R (sqldf) and Python (pandasql) blocks
   compute -- N by ARM, Gender N(Pct) by ARM, Race N(Pct) by ARM -- reproduced
   here in plain SAS PROCs against the identical input rows. */
proc freq data=have;
  tables arm*sex arm*race / nocol nopercent;
  title "Gender and Race by Treatment Arm";
run;

proc means data=have n mean std min max;
  class arm;
  var age;
  title "Age Summary by Treatment Arm";
run;
