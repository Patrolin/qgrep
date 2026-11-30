SRC :: "src/qgrep"
DEST :: "qgrep.exe"

run:
  odin run $$SRC -out:$$DEST-debug $$ARGS
build:
  odin build $$SRC -out:$$DEST -o:speed
