require("git"):setup { order = 0 }

require("session"):setup {
	sync_yanked = true,
}

require("folder-rules"):setup()
