/* Mock stand-in for dmlocal.T1712_SELECTED_CASES (one row per patient and case type) */
%let threshold=11;
%let DMID=DM1;
data selected_cases;
  length patid $6 case_type $12 race $2;
  do i=1 to 30;
    patid=cats('P',put(i,z3.));
    case_type=ifc(i<=20,'CASE1','CASE2');
    race=ifc(mod(i,3)=0,'01','03');
    output;
  end;
  do i=1 to 4;
    patid=cats('Q',put(i,z3.));
    case_type='CASE3';
    race='05';
    output;
  end;
  drop i;
run;

PROC FORMAT;
  VALUE threshold
       .n="N/A"
	   .t="BT"
        0 < - &threshold="BT"
        other = [16.0];
RUN;

/* all cases */
proc sql;
create table &DMID._cnt_by_cases as
select count(*) format=threshold. as cnt, CASE_TYPE 
From

(select distinct PATID, CASE_TYPE from selected_cases) x
group by 2
;
quit;

proc tabulate data=&DMID._cnt_by_cases;
var cnt;
class case_type;
table  cnt*f=threshold. * case_type;
run;

/* all cases by race */
proc sql;
create table &DMID._cnt_by_cases_race as
select count(*) format=threshold. as cnt, RACE, CASE_TYPE
From
(select distinct PATID, RACE, CASE_TYPE from selected_cases) x
group by 2,3
;
quit;

proc tabulate data=&DMID._cnt_by_cases_race;
var cnt;
class race case_type;
table race, cnt*f=threshold. * case_type;
run;
