#!/bin/bash

docker run --rm -p \
    8787:8787 \
    -v /home/benjamin.cretois/Code/DwCaViewer/:/home/rstudio/app \
    -v /home/benjamin.cretois/Downloads/:/home/benjamin.cretois/Downloads/ \
    -e PASSWORD=1234567890 \
    dwcviewer:latest

