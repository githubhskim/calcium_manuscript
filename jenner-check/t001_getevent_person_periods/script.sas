/* Mock cohort: a few women with questionnaire return dates (irt), a diagnosis month and a death month */
data nhs2mock;
	array irt{*} irt89 irt91 irt93 irt95 irt97 irt99 irt01 irt03 irt05 irt07 irt09 irt11 irt13;
	do id=1 to 8;
		do k=1 to dim(irt);
			irt{k}=1050+(24*k)+mod(id*k,20);
		end;
		birthday=700+id*10;
		colorectal=0; coloncancer=0; rectalcancer=0; prox=0; distal=0;
		dtdxcrc=.; dtdth=.;
		if id=2 then do; colorectal=1; coloncancer=1; prox=1; dtdxcrc=irt97+5; end;
		if id=5 then do; colorectal=1; rectalcancer=1; dtdxcrc=irt03+8; end;
		if id=7 then dtdth=irt01+3;
		output;
	end;
	drop k;
run;

data personperiod;
	set nhs2mock;
	array irt{*} irt89 irt91 irt93 irt95 irt97 irt99 irt01 irt03 irt05 irt07 irt09 irt11 irt13 cutoff;

	/* Correct questionnaire return date */
	do i=1 to dim(irt);
		if irt{i}< 1050+(24*i) or irt{i}>=1074+(24*i) then
			irt{i}=1050+(24*i);
	end;

	cutoff=1386;

	/* Get Event Macro **/
	/* create person-year and outcome of interest within each QQ cycle */
	/* writing my own macro named "getevent" w macro variable named "event"-> whatever I put for "event" will replace "&event." in the macro */
	%macro getevent(event); 	
	/*initialize Y (i.e.dt_&event.), T (t_&event.) for COX -> equivalent to defining Y, T for non-cases who are alive */
	dt_&event.=0;

	/*Y: e.g. event=ca->macro will generate dt_ca=0;*/
	t_&event.=irt{i+1}-irt{i};

	/*T: e.g. event=ca->macro will generate t_ca=irt{i+1}-irt{i};*/
	/*for cases in the current period (i) --> define Y, T*/
	if &event.=1 and irt{i}<dtdxcrc<=irt{i+1} then
		do;
			/*if cases in this cycle*/
			dt_&event.=1;

			/*Y=1*/
			t_&event.=dtdxcrc-irt{i};

			/*T=between date dignosis and prev. return month*/
		end;

	/*for death in the current period (i)->define T*/
	/*of note, death is not outcome and thus, keep Y=0 as it was initialized (i.e. need to define only T for death)*/
	if irt{i} le dtdth lt irt{i+1} then
		t_&event.=min(t_&event., dtdth-irt{i});

	/*if deaths in this cycle*/

	/*T=minimum of t_&event. vs time to death:
	i) if death w/o event: t_&event.= irt{i+1}-irt{i}
	ii) if death a/f event: t_&event.=dtdxca-irt{i}*/
	%mend;

	do i=1 to dim (irt)-1;
		interval=i;
		%getevent(colorectal);
		%getevent(coloncancer);
		%getevent(rectalcancer);
		%getevent(prox);
		%getevent(distal);
		output;
	end;
run;

proc means data=personperiod sum;
	var dt_colorectal dt_coloncancer dt_rectalcancer dt_prox dt_distal t_colorectal;
run;

proc print data=personperiod noobs;
	where id in (2,5,7) and interval<=8;
	var id interval dt_colorectal t_colorectal dt_prox dt_rectalcancer;
run;
