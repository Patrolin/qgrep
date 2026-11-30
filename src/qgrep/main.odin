package main
import "core:fmt"
import "core:os"
import os_old "core:os/old"
import "core:strings"
import "core:sys/windows"

read_console_input :: proc(prompt: string, allocator := context.temp_allocator) -> (sb: strings.Builder) {
	fmt.print(prompt)
	sb = strings.builder_make_none(allocator = allocator)
	when ODIN_OS == .Windows {
		wbuffer: [256]u16 = ---
		wlen: u32 = ---
		stdin_handle := windows.HANDLE(uintptr(0x64))
		fmt.printfln("stdin: %v", os_old.stdin)
		fmt.printfln("stdin2: %v", stdin_handle)
		ok := bool(windows.ReadConsoleW(stdin_handle, &wbuffer[0], len(wbuffer), &wlen, nil))
		fmt.assertf(ok, "Failed to read console input, err: %v", windows.GetLastError())
		wstr := wbuffer[:wlen]
		buffer: [512]u8 = ---
		len := windows.WideCharToMultiByte(
			windows.CP_UTF8,
			windows.WC_ERR_INVALID_CHARS,
			cstring16(&wbuffer[0]),
			i32(wlen),
			(^u8)(&buffer[0]),
			len(buffer),
			nil,
			nil,
		)
		assert(len > 0)
		fmt.sbprint(&sb, buffer[:len])
		fmt.printfln("buffer: '%v'", strings.to_string(sb))
	}
	return
}

main :: proc() {
	when ODIN_OS == .Windows {
		windows.SetConsoleOutputCP(windows.CODEPAGE(windows.CP_UTF8))
	}
	args := os.args
	for {
		query_sb := read_console_input("qgrep: ")
		query := strings.to_string(query_sb)
		fmt.printfln("query_string: '%v'", query)
		strings.builder_destroy(&query_sb)
		break
	}
}
