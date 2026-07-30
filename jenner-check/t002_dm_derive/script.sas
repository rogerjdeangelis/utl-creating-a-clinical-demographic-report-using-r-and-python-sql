/* Derived from utl-creating-a-clinical-demographic-report-using-r-and-python-sql.sas
   (lines 528-547 of the upstream script): the DM-derivation DATA step the author
   uses to build the "have" demographics dataset from a CDISC SDTM DM xport file
   (libname xpt xport "d:/xpt/c01sdm_Dm.xpt"). We can't ship their xport file or
   reach their local d:/xpt path, so this bundle substitutes a small mock DM-shaped
   dataset (usubjid/siteid/armcd/sex/race/age/rfstdtc/rfendtc/brthdtc/ageu -- the
   same columns the DATA step reads and drops) and keeps every line of the
   author's DATA step logic unmodified: armcd increment, studyid literal,
   subjid/usubjid reconstruction, the sex/race recodes, the age+15 shift, and the
   same drop list. */

data dm;
  length usubjid $20 siteid $4 armcd $8 sex $4 race $10 rfstdtc rfendtc brthdtc 8 ageu $8;
  informat usubjid $20. siteid $4. armcd $8. sex $4. race $10. age 8. ageu $8.;
  input usubjid $ siteid $ armcd $ sex $ race $ age ageu $;
  rfstdtc = .; rfendtc = .; brthdtc = .;
datalines;
STD-001-0001 001 A Wh White 51 YEARS
STD-001-0002 001 B Wh Black 48 YEARS
STD-001-0003 002 A Wh White 78 YEARS
STD-001-0004 002 B Other White 59 YEARS
STD-002-0005 003 A Wh Black 46 YEARS
STD-002-0006 003 B Wh White 52 YEARS
STD-002-0007 004 A Other Black 52 YEARS
STD-002-0008 004 B Wh Black 68 YEARS
STD-003-0009 005 A Wh Black 46 YEARS
STD-003-0010 005 B Wh Black 64 YEARS
;;
run;

options validvarname=upcase;
data have;
  set dm;
  armcd=armcd+1;
  studyid='ACHME123' ;
  subjid=substr(usubjid,3);
  usubjid=cats(siteid,'-',SUBJID);
  if sex='Wh' then sex='M';else sex='F';
  if race='Other' then race='Black';
  age=age+15;
  drop RFSTDTC       RFENDTC      SITEID     BRTHDTC AGEU;
run;

proc print data=have;
  title "Derived HAVE dataset (mock DM source)";
run;
