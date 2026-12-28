export MACOSX_DEPLOYMENT_TARGET := 14.0
LOOM_SITE ?= ../loom/site

.PHONY: check verify verify-real verify-protocol test build demos web-loom sync-loom-site all clean

check:
	sidra check
	sidra check --pkg zoetrope=./src src/web/loom_shuttle_web.sdr

verify:
	sidra verify --timeout 15000 --check-wired --allow-pub-unwired
	sidra verify --pkg zoetrope=./src --timeout 15000 --check-wired --allow-pub-unwired src/web/loom_shuttle_web.sdr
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

web-loom:
	mkdir -p dist/web
	sidra build --target js --no-dts --pkg zoetrope=./src \
		--export compositionWidth \
		--export compositionHeight \
		--export compositionFps \
		--export compositionDurationFrames \
		--export frameFromTimeMs \
		--export backingDim \
		--export renderFrame \
		src/web/loom_shuttle_web.sdr -o dist/web/loom-shuttle-weave.js
	cp web/zoetrope-canvas.js dist/web/zoetrope-canvas.js

sync-loom-site: web-loom
	mkdir -p $(LOOM_SITE)/assets
	cp dist/web/loom-shuttle-weave.js $(LOOM_SITE)/assets/loom-shuttle-weave.js
	cp dist/web/zoetrope-canvas.js $(LOOM_SITE)/assets/zoetrope-canvas.js

demos: build
	mkdir -p out
	./build/zoetrope demos --out-dir out

all: check verify test build web-loom

clean:
	rm -rf build dist out
