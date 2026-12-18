/* Mock stand-in for the code lists normally imported from code_reference.cpt */
libname infolder "%sysfunc(pathname(work))";
data infolder.part1_case_dx;
  length concept $20 codetype $10 code_clean $12;
  input concept $ codetype $ code_clean $;
  datalines;
CASE_ICD 09 25000
CASE_ICD 09 25002
CASE_ICD 10 E119
CASE_ICD 10 E1165
CASE_EXC 10 E101
;
run;
data infolder.part1_case_loinc;
  length concept $20 codetype $10 code $12;
  input concept $ codetype $ code $;
  datalines;
CASE_TEMP3 LOINC 21198-7
CASE_TEMP3 LOINC 2106-3
;
run;
data infolder.part2_comorb_dx;
  length concept $20 codetype $10 code_clean $12;
  input concept $ codetype $ code_clean $;
  datalines;
HTN 10 I10
HTN 10 I110
;
run;
data infolder.part2_comorb_px;
  length concept $20 codetype $10 code_clean $12;
  input concept $ codetype $ code_clean $;
  datalines;
CABG CPT 33510
;
run;
data infolder.part2_comorb_loinc;
  length concept $20 codetype $10 code $12;
  input concept $ codetype $ code $;
  datalines;
A1C LOINC 4548-4
A1C LOINC 17856-6
;
run;


/*****************************************************************************************************/
/**************************** PLEASE DO NOT EDIT CODE BELOW THIS LINE ********************************/
/*****************************************************************************************************/
%macro define_concepts;

 /*set code list to macro variables by concepts and code type*/
 %set_concepts(part1_case_dx, dxpx);
 %set_concepts(part1_case_loinc, lonic);
 %set_concepts(part2_comorb_dx, dxpx);
 %set_concepts(part2_comorb_px, dxpx);
 %set_concepts(part2_comorb_loinc, lonic);

%mend;

%macro set_concepts(inds, codetype);

 data codes;
  length code_w_str $20;
  set infolder.&inds;
  %if &codetype ne lonic %then %do; 
   code_w_str="'"||strip(code_clean)||"'"; 
  %end;
  %else %do;
   code_w_str="'"||strip(code)||"'"; 
  %end;
 run;

 proc sql noprint;
   create table concepts as select distinct concept, codetype from codes;
 quit;

 data _null_;
   set concepts end=end;
   count+1;
   call symputx('cncept'||put(count,4.-l),concept);
   call symputx('cdtype'||put(count,4.-l),codetype);
   if end then call symputx('n',count);
 run;

 %do i=1 %to &n;
  %let concept = &&cncept&i;
  %let codetype = &&cdtype&i;
  %global &concept._&codetype;
 
  proc sql noprint;
    select code_w_str into :&concept._&codetype. separated by ', '  from codes
    where concept = "&&cncept&i" and codetype="&&cdtype&i";
  quit;

 %end;
 %mend;
%define_concepts;



%put CASE_ICD_09=&CASE_ICD_09;
%put CASE_ICD_10=&CASE_ICD_10;
%put CASE_TEMP3_LOINC=&CASE_TEMP3_LOINC;
%put HTN_10=&HTN_10;
%put A1C_LOINC=&A1C_LOINC;
