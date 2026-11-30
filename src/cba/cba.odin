package cba
import "../lib"
import "core:fmt"
import "core:os"
import "core:strings"

foreign import kernel32 "system:Kernel32.lib"
foreign import user32 "system:User32.lib"

read_console_input :: proc(prompt: string, allocator := context.temp_allocator) -> (sb: strings.Builder) {
	fmt.print(prompt)
	sb = strings.builder_make_none(allocator = allocator)
	when ODIN_OS == .Windows {
		wbuffer: [2048]u16 = ---
		wlen: u32 = ---
		stdin0 := -10
		stdin := lib.GetStdHandle(u32(stdin0))
		fmt.printfln("stdin: %v", stdin)
		ok := bool(lib.ReadConsoleW(stdin, &wbuffer[0], len(wbuffer), &wlen, nil))
		fmt.assertf(ok, "Failed to read console input, err: %v", lib.GetLastError())
		wstr := wbuffer[:wlen]
		buffer: [4096]u8 = ---
		len := lib.WideCharToMultiByte(.CP_UTF8, {}, ([^]u16)(&wbuffer[0]), i32(wlen), (^u8)(&buffer[0]), len(buffer), nil, nil)
		assert(len > 0)
		fmt.sbprint(&sb, buffer[:len])
		fmt.printfln("buffer: '%v'")
	}
	return
}

main :: proc() {	
	when ODIN_OS == .Windows {
		lib.SetConsoleOutputCP(.CP_UTF8)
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
