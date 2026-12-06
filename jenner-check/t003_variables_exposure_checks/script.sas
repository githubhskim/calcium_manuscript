/* Mock final nhs2 person-period file with the columns the checks read */
data nhs2;
	do id=1 to 25;
		do interval=1 to 4;
			dt_CRC50=(id=3 and interval=2) or (id=9 and interval=4);
			dt_Colon50=(id=3 and interval=2);
			dt_Rectal50=(id=9 and interval=4);
			calccumq=1+mod(id,4);
			diet_calccumq=1+mod(id,3);
			supp_calccumt=1+mod(id+1,3);
			calc1cumq=1+mod(id+interval,3);
			total_fatq=1+mod(id,3);
			high_fat_comq=1+mod(id+2,3);
			low_fatq=1+mod(id+1,3);
			milk3cumq=1+mod(id*2,3);
			yog3cumq=1+mod(id+3,3);
			cheese3cumq=1+mod(id*5,3);
			bmi25=(mod(id,2)=0);
			calccum=600+mod(id*113+interval*17,800);
			output;
		end;
	end;
run;

/*** Check main exposure and case number ***/

proc freq data=nhs2;
	tables (dt_CRC50 dt_Colon50 dt_Rectal50) *interval;
run;

proc freq data=nhs2;
	table (calccumq diet_calccumq supp_calccumt calc1cumq total_fatq high_fat_comq low_fatq milk3cumq yog3cumq cheese3cumq)*dt_CRC50;
run;

proc means data=nhs2;
	where bmi25=0;
	class interval;
	var calccum;
run;

proc means data=nhs2;
	where bmi25=1;
	class interval;
	var calccum;
run;

/*** Count the unique ID number in the final dataset ***/
ods select nlevels;
proc freq data=nhs2 nlevels;
	tables id;
	title "Distinct ID in final nhs2 datafile";
run;

title;
