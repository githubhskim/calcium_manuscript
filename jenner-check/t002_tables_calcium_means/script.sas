/* Mock NHS II person-period file: quartile/tertile exposure groups and cumulative intake */
data nhs2;
	do id=1 to 40;
		ageyr=40+mod(id*7,20);
		bmicum=19+mod(id*3,14);
		calccum=500+mod(id*137,900);
		calccumq=1+floor(mod(id-1,40)/10);
		diet_calc3cum=400+mod(id*97,600);
		diet_calc3cumq=1+mod(id,3);
		supp_calc3cum=mod(id*53,400);
		supp_calc3cumt=1+mod(id,3);
		dcalc3cum=200+mod(id*61,500);
		dcalc3cumq=1+mod(id,3);
		nddcum=150+mod(id*41,300);
		nddcumq=1+mod(id,3);
		output;
	end;
run;

data nhs2all;
set nhs2;
run;

data nhs2lt50;
	set nhs2;
	where ageyr<50 ; 
run;

data nhs2lt55;
	set nhs2;
	where ageyr<55 ; 
run;


data nhs2ge50;
	set nhs2;
	where ageyr>=50 ;
run;

data nhs2normalbmi;
	set nhs2;
	where 0<bmicum<25 ;
run;

data nhs2overbmi;
	set nhs2;
	where bmicum>=25 ;
run;

/*Print*/
	proc means data=nhs2all n nmiss min max mean std median p5 p25 p75 p95;
		class calccumq;
		var calccum;
	run;

	proc means data=nhs2all n nmiss min max mean std median p5 p25 p75 p95;
		class diet_calc3cumq;
		var diet_calc3cum;
	run;

	proc means data=nhs2all n nmiss min max mean std median p5 p25 p75 p95;
		class supp_calc3cumt;
		var supp_calc3cum;
	run;

	proc means data=nhs2all n nmiss min max mean std median p5 p25 p75 p95;
		class dcalc3cumq;
		var dcalc3cum;
	run;

	proc means data=nhs2all n nmiss min max mean std median p5 p25 p75 p95;
		class nddcumq;
		var nddcum;
	run;

	proc means data=nhs2lt50 n nmiss min max mean std median p5 p25 p75 p95;
		class calccumq;
		var calccum;
	run;

	proc means data=nhs2lt55 n nmiss min max mean std median p5 p25 p75 p95;
		class calccumq;
		var calccum;
	run;

	proc means data=nhs2ge50 n nmiss min max mean std median p5 p25 p75 p95;
		class calccumq;
		var calccum;
	run;
