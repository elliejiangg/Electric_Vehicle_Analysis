from rocker/rstudio
run yes | unminimize
run apt update && apt install -y man-db && rm -rf /var/lib/apt/lists/*
# install libraryies
RUN R -e "install.packages(c( \
      'dplyr', \
      'ggplot2', \
      'scales', \
      'readr', \
      'tidyr', \
      'stringr', \
      'forcats', \
      'knitr' \
      'rmarkdown'\
    ), repos='https://cloud.r-project.org/')"
    
WORKDIR /project
