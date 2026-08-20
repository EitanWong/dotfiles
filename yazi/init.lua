require("git"):setup { order = 0 }

require("full-border"):setup()

require("starship"):setup()

require("session"):setup {
	sync_yanked = true,
}

require("folder-rules"):setup()

require("mactag"):setup {
	keys = {
		r = "Red",
		o = "Orange",
		y = "Yellow",
		g = "Green",
		b = "Blue",
		p = "Purple",
	},
	colors = {
		Red = "red",
		Orange = "yellow",
		Yellow = "yellow",
		Green = "green",
		Blue = "blue",
		Purple = "magenta",
	},
}
