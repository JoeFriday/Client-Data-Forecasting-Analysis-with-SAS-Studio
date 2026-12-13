options validvarname=v7;
libname imm ".";

data imm.crs;
	infile datalines dsd truncover;
	input Year month_year :date9. Immigration_program :$40. 'CRS_score_of_lowest_ranked_candi'n;
	format month_year date9.;
datalines;
2015,15JAN2015,No Program Specified,735
2016,10FEB2016,no program specified,453
2017,08MAR2017,Canadian Experience Class,423
2018,14MAR2018,canadian experience class,441
2019,09JAN2019,Provincial Nominee Program,750
2020,08JAN2020,No Program Specified,473
2020,24JUN2020,Canadian Experience Class,398
2021,10FEB2021,Provincial Nominee Program,813
2021,03MAR2021,Canadian Experience Class,75
;
run;

data imm.crs_new;
	set imm.crs;
	rename 'CRS_score_of_lowest_ranked_candi'n=crs_lowest;
	Immigration_program=propcase(Immigration_program);
run;

proc freq data=imm.crs_new (rename=(Immigration_program=Programs));
	tables Programs*Year / nocol nocum norow nopercent 
		plots=freqplot (twoway=stacked orient=horizontal);
run;
