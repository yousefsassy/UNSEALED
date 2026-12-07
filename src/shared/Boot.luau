--!strict
-- Init/Start lifecycle shared by both bootstraps (Server.Main, Client.Main).
-- Order is explicit: a module may only require modules listed before it, so requires can't become circular.
-- Init: synchronous wiring, must not yield. Start: runs after every Init, each in its own thread.
-- Errors are not caught: a failing require/Init stops the boot and prints its traceback; "boot complete" never appears.

export type Module = {
	Init: (() -> ())?,
	Start: (() -> ())?,
}

return function(label: string, moduleScripts: { ModuleScript })
	local modules: { Module } = table.create(#moduleScripts)
	for i, moduleScript in moduleScripts do
		modules[i] = (require :: any)(moduleScript)
	end
	for _, module in modules do
		if module.Init then
			module.Init()
		end
	end
	for _, module in modules do
		if module.Start then
			task.spawn(module.Start)
		end
	end
	print(`[UNSEALED] {label} boot complete ({#modules} modules, place {game.PlaceId})`)
end
