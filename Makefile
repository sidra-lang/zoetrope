export MACOSX_DEPLOYMENT_TARGET := 14.0

.PHONY: check verify verify-real verify-protocol test build demos all clean

check:
	sidra check

verify:
	sidra verify --timeout 15000 --check-wired --allow-pub-unwired
	$(MAKE) verify-real
	$(MAKE) verify-protocol

verify-real:
	sidra verify --pkg zoetrope=./src --timeout 15000 --float-model real verify/timeline_real_verify.sdr

verify-protocol:
	sidra verify --pkg zoetrope=./src --timeout 30000 verify/timeline_protocol.sdr --protocol --induction

test:
	MACOSX_DEPLOYMENT_TARGET=14.0 sidra test

build:
	mkdir -p build
	MACOSX_DEPLOYMENT_TARGET=14.0 sidra build -O2 -o build/zoetrope

demos: build
	mkdir -p out
	./build/zoetrope demos --out-dir out

all: check verify test build

clean:
	rm -rf build dist out
