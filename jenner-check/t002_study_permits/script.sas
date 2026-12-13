options validvarname=v7;
libname imm ".";
data imm.study;
	infile datalines dsd truncover;
	input Province_territory :$30. Year Secondary_or_less :$10. Post_Secondary :$10. Other_Studies :$10. Study_level_not_stated :$10. Total :$10.;
datalines;
Ontario,2017,12000,150000,9000,1000,172000
British Columbia,2017,9000,90000,6000,500,105500
Quebec,2017,3000,40000,2000,300,45300
Alberta,2017,1500,12000,1000,100,14600
Ontario,2018,13000,170000,9500,900,193400
British Columbia,2018,9500,100000,6500,450,116450
Quebec,2018,3300,46000,2200,250,51750
Alberta,2018,1700,14000,1100,120,16920
Ontario,2019,14000,190000,10000,800,214800
British Columbia,2019,10000,110000,7000,400,127400
Quebec,2019,3600,52000,2400,200,58200
Alberta,2019,1900,16000,1200,100,19200
;
run;

data imm.study_na;
	infile datalines dsd truncover;
	input Year C D Province___Territory_not_stated;
datalines;
2017,.,.,1200
2018,.,.,1500
2019,.,.,1800
;
run;

data imm.study_new;
	set imm.study;
	Secon_less=input(Secondary_or_less, 20.);
	Post=input(Post_Secondary, 20.);
	Others=input(Other_Studies, 20.);
	N_stated=input(Study_level_not_stated, 20.);
	Total_new=input(Total, 20.);
	keep Secon_less Post Others N_Stated Province_territory Year Total_new;
run;

proc sort data=imm.study_new out=imm.sorted_study;
	by Year;
run;

proc means data=imm.sorted_study sum;
	var Secon_less;
	class Year;
	output sum=out=imm.Second;
run;

proc means data=imm.sorted_study sum;
	var Post;
	class Year;
	output sum=out=imm.Post;
run;

proc means data=imm.sorted_study sum;
	var Others;
	class Year;
	output sum=out=imm.Others;
run;

proc means data=imm.sorted_study sum;
	var N_stated;
	class Year;
	output sum=out=imm.N_stated;
run;

data imm.combined_study;
	merge imm.Second imm.Post imm.Others imm.N_stated;
	by Year;

	if missing(Year) then
		delete;
	keep Year Secon_less Post Others N_Stated;
run;

/* Sum permits for all study levels by Year */
data imm.totalnew;
	set imm.sorted_study;
	by Year;

	if first.Year then
		Yeartotal=0;
	Yeartotal + Total_new;

	if last.Year;
	keep Year Yeartotal;
run;

/* Culculate the total permits PLUS province not stated */
proc sort data=imm.study_na out=imm.sorted_NA (drop=C D);
	by Year;
run;

data imm.study_total (rename=(Province___Territory_not_stated=Not_stated));
	merge imm.totalnew imm.sorted_NA imm.combined_study;
	by Year;

	if missing(Year) then
		delete;
run;

/* Calculate the ratio of Post Secondary in total permits by Year */
data imm.year_total;
	set imm.study_total;
	by Year;
	Y_total=Not_stated+Yeartotal;
	Post_rate=Post/Y_total;
	format Y_total Secon_less Post Others comma8.;
	keep Year Y_total Post_rate;
	format Post_rate Sec_rate Other_rate N_rate percent8.;
run;

/* Create a bar chart to present the trend of the total study permits since 2000 */
options orientation=landscape;

/* Set the graphics environment */

/* Define title and footnote */
title 'Total Study Permits and Post Secondary Ratio';
footnote '';

/* Generate plot */
proc sgplot data=imm.year_total (rename=(Y_total=Study_Permit_Numbers 
		Post_rate=Post_Secondary_Ratio)) noborder;
	vbar Year / response=Study_Permit_Numbers stat=sum clusterwidth=1 datalabel 
		dataskin=matte barwidth=0.6;
	vline Year / response=Post_Secondary_Ratio y2axis nostatlabel;
	xaxis display=all;
	yaxis display=all values=(100000 200000 300000 400000 500000 600000 700000);
	format Study_Permit_Numbers comma8.;
run;

/* Find out top 3 provinces with study level of Post Secondary since 2010 */
proc sort data=imm.sorted_study;
	by Year descending Post;
run;

data imm.top3_byYear;
	do i=1 by 1 until (last.Year);
		set imm.sorted_study (where=(Year in (2010, 2011, 2012, 2013, 2014, 2015, 
			2016, 2017, 2018, 2019)));
		by Year descending Post;

		if i<=3 then
			output;
		format Post comma20.;
		keep Province_territory Year Post;
	end;
run;
