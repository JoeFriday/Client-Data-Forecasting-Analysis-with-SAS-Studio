options validvarname=v7;
libname imm ".";

data imm.origin;
	infile datalines dsd truncover;
	input Country_of_Citizenship :$40. U :$10.;
datalines;
"India",220000
"China, People's Republic of",125000
"Korea, Republic of",24000
"France",21000
"Iran",15000
"Brazil",11000
"Nigeria",9000
"Total unique persons",642480
;
run;

/* Preparing Data_3 */
data imm.new_origin (keep=Y2019_new Country);
	set imm.origin (rename=(U=Y2019));

	if Country_of_Citizenship="Total unique persons" then
		delete;
	Country=scan(Country_of_Citizenship, 1, ",");
	Y2019_new=input(Y2019, 20.);
run;
/* Explore the top 5 origin countries for Canadian Immigrants */
proc print data=imm.origin (keep=U Country_of_Citizenship);
	where Country_of_Citizenship="Total unique persons";
run;

proc sort data=imm.new_origin out=imm.sorted_origin;
	by descending Y2019_new;
run;

data imm.sorted5;
	set imm.sorted_origin (obs=221);

	if missing(Country) or missing(Y2019_new) then
		delete;
	percent=Y2019_new/642480;
run;

proc format;
	picture perfmt 0-high='000.00%';
