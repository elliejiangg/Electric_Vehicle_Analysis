SHELL := /bin/bash -l

FINAL_REPORT = ev_report.html
RMD_FILE = ev_report.Rmd
DATA = evs.csv
DATA_GLIMPSE = output/glimpse.csv


.PHONY: all clean

all:report/ev_report.html

output/glimpse.csv: scripts/01_glimpseofdata.R evs.csv
	Rscript scripts/01_glimpseofdata.R
  
output/vehicle_by_year.png: scripts/vehicle_by_year.R evs.csv
	Rscript scripts/vehicle_by_year.R

output/city_model.png: scripts/city_model.R evs.csv
	Rscript scripts/city_model.R
  
output/pop_vs_range.png: scripts/pop_vs_range.R evs.csv
	Rscript scripts/pop_vs_range.R
  
output/cluster.png: scripts/cluster.R evs.csv
	Rscript scripts/cluster.R

report/ev_report.html: report/ev_report.Rmd \
output/vehicle_by_year.png\
output/city_model.png\
output/pop_vs_range.png\
output/cluster.png
	Rscript -e "rmarkdown::render('report/ev_report.Rmd',output_file = 'ev_report.html', output_dir = 'report')"

clean:
	rm -rf output/*.rds output/*.png report/ev_report.html
