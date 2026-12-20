BUILD ?= build
.PHONY: all configure run clean
all: configure
	cmake --build $(BUILD) --parallel
configure:
	cmake -S . -B $(BUILD) -DCMAKE_BUILD_TYPE=Release
run: all
	./$(BUILD)/joynexa-home
clean:
	rm -rf $(BUILD)
