#!/bin/sh -ve

# This 'make's all the targets advertised by the Makefile via "make help".
# It should return a zero exit code.
# It takes about 10 minutes on tron.

make clean
make gnat_rm.html
make clean
make gnat_rm.pdf
make clean
make gnat_rm.txt
make clean
make gnat_rm.info
make clean
make gnat_rm.texinfo
make clean
make gnat_rm.all
make clean
make gnat_ugn.html
make clean
make gnat_ugn.pdf
make clean
make gnat_ugn.txt
make clean
make gnat_ugn.info
make clean
make gnat_ugn.texinfo
make clean
make gnat_ugn.all
make clean
make gnat_ugx.html
make clean
make gnat_ugx.pdf
make clean
make gnat_ugx.txt
make clean
make gnat_ugx.info
make clean
make gnat_ugx.texinfo
make clean
make gnat_ugx.all
make clean
make all
make clean
make html-all
make clean
make pdf-all
make clean
make txt-all
make clean
make info-all
make clean
make texinfo-all
