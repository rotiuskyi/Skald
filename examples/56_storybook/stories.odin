package example_storybook

Story :: struct {
	group, name, note: string,
	view:              proc(s: State, ctx: Ctx) -> View,
	props:             proc(s: State, ctx: Ctx) -> View, // optional
}

stories := []Story{
	{"Layout", "col", "Stacks children vertically", col_story, stack_props},
	{"Layout", "row", "Stacks children horizontally", row_story, stack_props},
	{"Layout", "wrap_row", "A row that wraps at its width", wrap_row_story, wrap_row_props},
	{"Layout", "grid", "Aligned columns; zero width flexes", grid_story, spacing_props},
	{"Layout", "flex", "Shares the leftover space by weight", flex_story, spacing_props},
	{"Layout", "spacer / divider", "Fixed gap and separator line", divider_story, divider_props},
	{"Layout", "clip", "Cuts the child at a fixed rect", clip_story, box_props},
	{"Layout", "scroll", "Clipped viewport with a scrollbar", scroll_story, scroll_props},
	{"Layout", "split", "Two panes with a draggable divider", split_story, split_props},
	{"Layout", "responsive", "Picks a layout by the assigned width", responsive_story, width_props},

	{"Primitives", "text", "Static text", text_story, text_props},
	{"Primitives", "text_selectable", "Text to select and copy", text_selectable_story, nil},
	{"Primitives", "rich_text", "Styled runs in one paragraph", rich_text_story, nil},
	{"Primitives", "rich_text_links", "Spans that send a message", rich_text_links_story, nil},
	{"Primitives", "rect", "Filled rectangle", rect_story, rect_props},
	{"Primitives", "corners", "Independent corner radii", corners_story, box_props},
	{"Primitives", "opacity", "Fades a subtree; see Globals / Opacity", opacity_story, nil},
	{"Primitives", "image", "Scaled image, generated here in memory", image_story, image_props},
	{"Primitives", "canvas", "Custom drawing", canvas_story, canvas_props},

	{"Charts", "sparkline", "Compact line chart", sparkline_story, chart_props},
	{"Charts", "sparkline_multi", "Several traces on one scale", sparkline_multi_story, chart_props},
	{"Charts", "bar_chart", "Compact bars", bar_chart_story, chart_props},
	{"Charts", "gauge", "Value from 0 to 1 as an arc", gauge_story, gauge_props},

	{"Buttons", "button", "Push button", button_story, button_props},
	{"Buttons", "link", "Text that acts like a button", link_story, label_props},
	{"Buttons", "clickable", "Any view as a click target", clickable_story, nil},

	{"Input", "text_input", "Single-line input", text_input_story, text_input_props},
	{"Input", "text_input multiline", "Text area with undo and wrapping", text_area_story, text_area_props},
	{"Input", "search_field", "Enter submits, Escape clears", search_story, nil},
	{"Input", "chat_input", "Grows with the text; Enter submits", chat_story, nil},
	{"Input", "number_input", "Number with step buttons", number_story, number_props},

	{"Choice", "checkbox", "Boolean with a label", checkbox_story, label_props},
	{"Choice", "radio", "One of several, placed by hand", radio_story, nil},
	{"Choice", "radio_group", "One of several with arrow keys", radio_group_story, radio_group_props},
	{"Choice", "toggle", "Switch", toggle_story, label_props},
	{"Choice", "select", "Drop-down list", select_story, width_props},
	{"Choice", "combobox", "Drop-down with typing", combobox_story, combobox_props},
	{"Choice", "segmented", "One of a few, side by side", segmented_story, nil},

	{"Range", "slider", "Draggable value", slider_story, slider_props},
	{"Range", "progress", "Read-only progress", progress_story, progress_props},
	{"Range", "spinner", "Activity indicator", spinner_story, size_props},
	{"Range", "rating", "Stars", rating_story, size_props},

	{"Pickers", "date_picker", "Calendar popover", date_story, width_props},
	{"Pickers", "time_picker", "Time popover", time_story, time_props},
	{"Pickers", "color_picker", "HSV popover with hex input", color_story, width_props},
	{"Pickers", "emoji_picker", "Emoji popover with search", emoji_story, nil},

	{"Data", "virtual_list", "Builds only the visible rows", virtual_list_story, virtual_list_props},
	{"Data", "table", "Click to select, header to sort", table_story, table_props},
	{"Data", "tree", "Collapsible outline", tree_story, width_props},

	{"Navigation", "tabs", "Tab strip", tabs_story, nil},
	{"Navigation", "tabs closable", "Tabs with close buttons", tabs_closable_story, nil},
	{"Navigation", "breadcrumb", "Clickable trail", breadcrumb_story, nil},
	{"Navigation", "menu_bar", "Menus with accelerators", menu_bar_story, nil},
	{"Navigation", "command_palette", "Searchable list of commands", palette_story, nil},

	{"Containers", "list_frame", "Framed rows with dividers", list_frame_story, list_frame_props},
	{"Containers", "form_row", "Label next to a control", form_row_story, nil},
	{"Containers", "section_header", "Title of a section", section_header_story, label_props},
	{"Containers", "collapsible", "Section that folds", collapsible_story, label_props},
	{"Containers", "accordion", "One open section at a time", accordion_story, nil},
	{"Containers", "empty_state", "Placeholder with an action", empty_state_story, nil},

	{"Decorations", "badge", "Small status label", badge_story, tone_props},
	{"Decorations", "chip", "Removable tag", chip_story, tone_props},
	{"Decorations", "avatar", "Initials in a circle", avatar_story, size_props},
	{"Decorations", "kbd", "Key cap", kbd_story, nil},
	{"Decorations", "stepper", "Progress through steps", stepper_story, stepper_props},
	{"Decorations", "alert", "Inline callout", alert_story, tone_props},

	{"Floating", "tooltip", "Appears after a short hover", tooltip_story, label_props},
	{"Floating", "dialog", "Modal with its own content", dialog_story, width_props},
	{"Floating", "confirm_dialog", "Modal question", confirm_story, confirm_props},
	{"Floating", "alert_dialog", "Modal message", alert_dialog_story, nil},
	{"Floating", "toast", "Transient message", toast_story, toast_props},
	{"Floating", "overlay", "View floated next to an anchor", overlay_story, overlay_props},
	{"Floating", "menu", "Popover list", menu_story, width_props},
	{"Floating", "context_menu", "Opens on right click", context_menu_story, nil},

	{"Interaction", "right_click_zone", "Sends a message on right click", right_click_story, nil},
	{"Interaction", "drop_zone", "Takes files from the OS", drop_zone_story, nil},
	{"Interaction", "drag_source", "Drag within the window", drag_story, nil},

	{"Misc", "theme colors", "Palette of the current theme", colors_story, nil},
	{"Misc", "theme sizes", "Font, spacing and radius steps", sizes_story, nil},
	{"Misc", "Cyrillic", "Ukrainian text and input", cyrillic_story, nil},
}
