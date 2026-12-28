extends SceneTree

# This runs only when explicitly selected with --script. F5 never polls Git.
const REPOSITORY := "michaelstoikopoulos/echoesofvaeloth"
const INTERVAL := 30
var last_played := ""
var last_status := ""

func _initialize() -> void:
	OS.set_environment("GIT_TERMINAL_PROMPT", "0")
	OS.set_environment("GCM_INTERACTIVE", "never")
	watch.call_deferred()

func git(args: Array) -> Variant:
	var output := []
	if OS.execute("git", args, output) != 0:
		return null
	return "".join(output).strip_edges()

func clean_main() -> bool:
	return (git(["branch", "--show-current"]) == "main"
		and git(["status", "--porcelain", "--untracked-files=normal"]) == "")

func status(message: String) -> void:
	if message != last_status:
		print(message)
		last_status = message

func sync_main() -> String:
	var origin = git(["config", "--get", "remote.origin.url"])
	if not origin or origin.to_lower().trim_suffix("/").trim_suffix(".git") not in [
		"https://github.com/" + REPOSITORY, "git@github.com:" + REPOSITORY]:
		status("Paused. Expected the EchoesOfVaeloth GitHub repository as origin.")
		return ""
	if not clean_main():
		status("Paused. Switch to main and save local changes separately before playing.")
		return ""
	if git(["fetch", "--quiet", "--no-tags", "origin", "refs/heads/main:refs/remotes/origin/main"]) == null:
		status("Fetch failed. Check connectivity and Git access. Retrying in 30 seconds.")
		return ""
	var target = git(["rev-parse", "--verify", "refs/remotes/origin/main^{commit}"])
	if not target or not clean_main():
		return ""
	if git(["rev-parse", "HEAD"]) != target:
		if git(["merge-base", "--is-ancestor", "HEAD", target]) == null:
			status("Paused. Your main has local commits. Resolve them in GitHub Desktop.")
			return ""
		if git(["merge", "--ff-only", "--no-overwrite-ignore", target]) == null:
			status("Paused. Git could not fast-forward safely. Check GitHub Desktop.")
			return ""
	if clean_main() and git(["rev-parse", "HEAD"]) == target:
		return target
	return ""

func watch() -> void:
	var exe := OS.get_executable_path()
	while true:
		var revision := sync_main()
		if revision.is_empty() or revision == last_played:
			if not revision.is_empty():
				status("Watching main every 30 seconds. Close this window to stop.")
			await create_timer(INTERVAL).timeout
			continue
		status("Importing " + revision.left(8))
		var project := ["--path", ProjectSettings.globalize_path("res://")]
		if OS.execute(exe, project + ["--headless", "--import"]) != 0:
			printerr("Import failed. Check the project in Godot.")
			quit(1)
			return
		if not clean_main() or git(["rev-parse", "HEAD"]) != revision:
			status("Checkout changed during import. Check GitHub Desktop.")
			await create_timer(INTERVAL).timeout
			continue
		status("Playing " + revision.left(8) + ". Close the game to resume checking.")
		last_played = revision
		# Wait for this game to exit before touching any more files.
		if OS.execute(exe, project) != 0:
			printerr("Game exited with an error. Check Godot output.")
			quit(1)
			return
