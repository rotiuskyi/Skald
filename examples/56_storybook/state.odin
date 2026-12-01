package example_storybook

import "core:fmt"
import "core:math"
import "core:strings"
import "gui:skald"

// Every value a story shows or a prop edits lives in one of these tables,
// so a new story needs a key instead of a Msg variant and a callback.

Flag :: enum {
	Disabled, // global
	Wrap, Password, Clear_Button, Invalid, Free_Form, Filter, Grid, Vertical,
	Indeterminate, Horizontal, Danger, Hairline, Seconds, Bordered, Divided,
	Checkbox, Toggle, Collapsible, Dialog, Confirm, Alert, Toast, Palette, Menu,
}

Num :: enum {
	Font_Scale, Radius_Scale, Opacity, // global
	Width, Height, Radius, Spacing, Padding, Size, Thickness, Rows,
	Slider, Step, Split, Gauge, Number,
}

Pick :: enum {
	Theme, // global
	Align, Main_Align, Cross_Align, Overflow, Tone, Kind, Anchor, Fit, Placement,
	Radio, Radio_Group, Segmented, Rating, Tabs, Stepper, Accordion, Row, Tree,
}

Str :: enum {
	Filter, // sidebar
	Label, Text, Area, Search, Chat, Select, Combo, Emoji, Cyrillic, Dropped,
}

State :: struct {
	flags:         [Flag]bool,
	nums:          [Num]f32,
	picks:         [Pick]int,
	strs:          [Str]string, // owned
	date:          skald.Date,
	time:          skald.Time,
	color:         skald.Color,
	tree_open:     [4]bool,
	chips:         [len(CHIP_LABELS)]bool,
	closed_tabs:   [len(TAB_LABELS)]bool,
	selected:      int, // index into `stories`
	reveal:        int, // sidebar row to scroll to
	sort_desc:     bool,
	log:           [dynamic]string, // owned, oldest first
	log_count:     int,
}

Flag_Set  :: struct { key: Flag, value: bool, quiet: bool }
Num_Set   :: struct { key: Num, value: f32, quiet: bool }
Pick_Set  :: struct { key: Pick, value: int, quiet: bool }
Str_Set   :: struct { key: Str, value: string, quiet: bool }
Date_Set  :: distinct skald.Date
Time_Set  :: distinct skald.Time
Color_Set :: distinct skald.Color
Action    :: distinct string // shown in the log, changes nothing
Chip_Closed   :: distinct string
Tab_Closed    :: distinct int // index among the open tabs
Tabs_Restored :: struct {}
Tree_Toggled  :: distinct int // visible row
Tree_Selected :: distinct int // visible row
Row_Selected  :: distinct int // table row
Sorted        :: struct { descending: bool }
Story_Opened  :: distinct int
Story_Stepped :: distinct int
Reset         :: struct {}
Log_Cleared   :: struct {}

Msg :: union {
	Flag_Set, Num_Set, Pick_Set, Str_Set, Date_Set, Time_Set, Color_Set, Action,
	Chip_Closed, Tab_Closed, Tabs_Restored, Tree_Toggled, Tree_Selected,
	Row_Selected, Sorted,
	Story_Opened, Story_Stepped, Reset, Log_Cleared,
}

LOG_CAPACITY :: 100

DEFAULT_STRS := [Str]string{
	.Filter = "", .Label = "Click me", .Text = "Hello, Skald", .Search = "", .Chat = "",
	.Area     = "Several lines of text.\nEnter starts a new one.",
	.Select   = "Earth", .Combo = "Mars", .Emoji = "🦊", .Dropped = "",
	.Cyrillic = "Редагуй мене: їжак, ґанок, єнот",
}

set_str :: proc(s: ^State, key: Str, value: string) {
	// Clone first: `value` may alias the string being replaced.
	copy := strings.clone(value)
	delete(s.strs[key])
	s.strs[key] = copy
}

// Back to the defaults; the open story, the sidebar filter and the log stay.
reset :: proc(s: ^State) {
	s.flags = #partial {
		.Filter = true, .Checkbox = true, .Toggle = true, .Collapsible = true,
		.Grid = true, .Bordered = true, .Divided = true,
	}
	s.nums = {
		.Font_Scale = 1, .Radius_Scale = 1, .Opacity = 1,
		.Width = 260, .Height = 120, .Radius = 8, .Spacing = 8, .Padding = 12, .Size = 32,
		.Thickness = 2, .Rows = 1000, .Slider = 0.4, .Step = 0, .Split = 160, .Gauge = 0.7,
		.Number = 42,
	}
	s.picks = #partial {.Rating = 3, .Stepper = 1, .Tabs = 0, .Row = -1, .Tree = -1, .Anchor = 4}
	for value, key in DEFAULT_STRS {
		if key != .Filter { set_str(s, key, value) }
	}
	s.date  = {year = 2026, month = 4, day = 22}
	s.time  = {hour = 9, minute = 30}
	s.color = skald.rgb(0x4c6ef5)
	s.tree_open = {true, true, false, false}
	for &c in s.chips { c = true }
	s.closed_tabs = {}
	s.sort_desc = false
}

init :: proc() -> State {
	s: State
	reset(&s)
	return s
}

log_add :: proc(s: ^State, format: string, args: ..any) {
	s.log_count += 1
	if len(s.log) == LOG_CAPACITY {
		delete(s.log[0])
		ordered_remove(&s.log, 0)
	}
	append(&s.log, fmt.aprintf("#%d  %s", s.log_count, fmt.tprintf(format, ..args)))
}

open_story :: proc(s: ^State, index: int) {
	s.selected = index
	// Floating stories must not reopen on the way back.
	for key in ([]Flag{.Dialog, .Confirm, .Alert, .Toast, .Palette, .Menu}) { s.flags[key] = false }
}

// Index among all tabs of the n-th open one.
open_tab :: proc(s: State, n: int) -> int {
	left := n
	for closed, i in s.closed_tabs {
		if closed { continue }
		if left == 0 { return i }
		left -= 1
	}
	return -1
}

update :: proc(s: State, m: Msg) -> (State, skald.Command(Msg)) {
	out := s
	switch v in m {
	case Flag_Set:
		out.flags[v.key] = v.value
		if !v.quiet { log_add(&out, "%v: %v", v.key, v.value) }
	case Num_Set:
		out.nums[v.key] = v.value
		if !v.quiet { log_add(&out, "%v: %.2f", v.key, v.value) }
	case Pick_Set:
		out.picks[v.key] = v.value
		if !v.quiet { log_add(&out, "%v: %d", v.key, v.value) }
	case Str_Set:
		set_str(&out, v.key, v.value)
		if !v.quiet { log_add(&out, "%v: %q", v.key, v.value) }
	case Date_Set:
		out.date = skald.Date(v)
		log_add(&out, "Date: %04d-%02d-%02d", v.year, v.month, v.day)
	case Time_Set:
		out.time = skald.Time(v)
		log_add(&out, "Time: %02d:%02d:%02d", v.hour, v.minute, v.second)
	case Color_Set:
		out.color = skald.Color(v)
		log_add(&out, "Color: %s", hex(out.color))
	case Action:
		log_add(&out, "%s", string(v))
	case Chip_Closed:
		for label, i in CHIP_LABELS {
			if label == string(v) { out.chips[i] = false }
		}
		log_add(&out, "Chip closed: %s", string(v))
	case Tab_Closed:
		i := open_tab(out, int(v))
		if i < 0 { break }
		out.closed_tabs[i] = true
		if out.picks[.Tabs] > int(v) || open_tab(out, out.picks[.Tabs]) < 0 {
			out.picks[.Tabs] = max(out.picks[.Tabs] - 1, 0)
		}
		log_add(&out, "Tab closed: %s", TAB_LABELS[i])
	case Tabs_Restored:
		out.closed_tabs = {}
	case Tree_Toggled:
		id := tree_node_at(out, int(v))
		if id >= 0 { out.tree_open[id] = !out.tree_open[id] }
	// Selection is kept by item: rows move on folding and sorting.
	case Tree_Selected:
		ids := tree_visible(out)
		if int(v) < 0 || int(v) >= len(ids) { break }
		out.picks[.Tree] = ids[int(v)]
		log_add(&out, "Tree: %s", tree_nodes[ids[int(v)]].name)
	case Row_Selected:
		i := planet_at({desc = out.sort_desc}, int(v))
		out.picks[.Row] = i
		log_add(&out, "Table: %s", PLANETS[i])
	case Sorted:
		out.sort_desc = v.descending
		log_add(&out, "Sorted: %s", "descending" if v.descending else "ascending")
	case Story_Opened:
		open_story(&out, int(v))
	case Story_Stepped:
		for i := out.selected + int(v); i >= 0 && i < len(stories); i += int(v) {
			if !matches(out, i) { continue }
			open_story(&out, i)
			out.reveal = i
			break
		}
	case Reset:
		reset(&out)
	case Log_Cleared:
		for line in out.log { delete(line) }
		clear(&out.log)
		out.log_count = 0
	}
	return out, {}
}

// Callback makers. Widgets want a plain proc, so the key is a compile-time
// parameter. `set_*` is for stories, `prop_*` does not reach the log.

set_flag :: proc($K: Flag) -> proc(v: bool) -> Msg {
	return proc(v: bool) -> Msg { return Flag_Set{key = K, value = v} }
}
set_num :: proc($K: Num) -> proc(v: f32) -> Msg {
	return proc(v: f32) -> Msg { return Num_Set{key = K, value = v} }
}
set_pick :: proc($K: Pick) -> proc(v: int) -> Msg {
	return proc(v: int) -> Msg { return Pick_Set{key = K, value = v} }
}
set_text :: proc($K: Str) -> proc(v: string) -> Msg {
	return proc(v: string) -> Msg { return Str_Set{key = K, value = v} }
}
close :: proc($K: Flag) -> proc() -> Msg {
	return proc() -> Msg { return Flag_Set{key = K, value = false} }
}
prop_flag :: proc($K: Flag) -> proc(v: bool) -> Msg {
	return proc(v: bool) -> Msg { return Flag_Set{K, v, true} }
}
prop_num :: proc($K: Num) -> proc(v: f32) -> Msg {
	return proc(v: f32) -> Msg { return Num_Set{K, v, true} }
}
prop_pick :: proc($K: Pick) -> proc(v: int) -> Msg {
	return proc(v: int) -> Msg { return Pick_Set{K, v, true} }
}
prop_text :: proc($K: Str) -> proc(v: string) -> Msg {
	return proc(v: string) -> Msg { return Str_Set{K, v, true} }
}

hex :: proc(c: skald.Color) -> string {
	// Theme colors are linear.
	b :: proc(v: f32) -> int {
		srgb := v * 12.92 if v <= 0.0031308 else 1.055 * math.pow(v, 1 / 2.4) - 0.055
		return int(clamp(srgb, 0, 1) * 255 + 0.5)
	}
	return fmt.tprintf("#%02X%02X%02X", b(c.r), b(c.g), b(c.b))
}
